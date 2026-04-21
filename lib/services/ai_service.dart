import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:googleai_dart/googleai_dart.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ai_expense.dart';
import '../models/chat_message.dart';

/// Define the interface for AI expense extraction services.
abstract class BaseAiService {
  Future<ChatResult> chatExtractExpense(List<ChatMessage> history);
  Future<AiExpense?> extractExpenseFromImage(XFile imageFile);
  void dispose();
}

/// Result object for conversational AI extraction.
class ChatResult {
  final String reply;
  final AiExpense? expense;
  ChatResult({required this.reply, this.expense});
}

/// The default provider for AI services using Gemini.
final aiServiceProvider = Provider<BaseAiService>((ref) {
  final service = GeminiAiService();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Gemini-based implementation of AI expense extraction.
class GeminiAiService implements BaseAiService {
  GoogleAIClient? _chatClient;

  GoogleAIClient _getOrCreateClient() {
    if (_chatClient != null) return _chatClient!;
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty || apiKey == 'YOUR_API_KEY_HERE') {
      throw Exception('Gemini API Key is not configured. Please add it to your .env file.');
    }
    _chatClient = GoogleAIClient.withApiKey(apiKey);
    return _chatClient!;
  }

  @override
  void dispose() {
    _chatClient?.close();
    _chatClient = null;
  }

  static const _chatSystemPrompt = '''
You are a friendly expense-tracking assistant. The user will describe a purchase they made.
Your job is to extract the following fields through conversation:
- storeName (where they bought it)
- totalAmount (how much they paid in total)
- currency (ISO 4217 code, default to 'PEN' if not found)
- discount (any discount applied, default 0.0)
- paymentMethod (any card used or mention of a card number. e.g. ***1234)
- purchaseDate (when they bought it, in YYYY-MM-DD format)
- items (list of items, each with optional code, name, and price)

Rules:
1. Be conversational and brief. Ask one or two follow-up questions at a time for any missing critical fields (storeName, totalAmount, and at least one item).
2. purchaseDate, discount, currency and paymentMethod are optional — only ask if the user hasn't mentioned them after providing the core info.
3. When you have enough information to create the expense, output the structured data wrapped exactly in <EXPENSE_JSON>...</EXPENSE_JSON> tags containing valid JSON, followed by a brief confirmation message.
4. The JSON inside the tags must match this schema: {"storeName": "...", "totalAmount": 0.0, "currency": "PEN", "discount": 0.0, "paymentMethod": null, "purchaseDate": null, "items": [{"code": null, "name": "...", "price": 0.0}]}
5. If the user says something unrelated, gently redirect them.
6. Respond in English.
''';

  @override
  Future<ChatResult> chatExtractExpense(List<ChatMessage> history) async {
    final client = _getOrCreateClient();

    final contents = <Content>[
      Content(
        role: 'user',
        parts: [Part.text(_chatSystemPrompt)],
      ),
      Content(
        role: 'model',
        parts: [Part.text("Hi! Tell me about an expense you'd like to log, and I'll help you record it.")],
      ),
      ...history.map((msg) => Content(
            role: msg.isUser ? 'user' : 'model',
            parts: [Part.text(msg.text)],
          )),
    ];

    final response = await client.models.generateContent(
      model: 'gemini-2.5-flash-lite',
      request: GenerateContentRequest(
        serviceTier: ServiceTier.flex,
        contents: contents,
      ),
    );

    final text = response.text ?? '';
    AiExpense? expense;
    final jsonMatch = RegExp(r'<EXPENSE_JSON>(.*?)</EXPENSE_JSON>', dotAll: true).firstMatch(text);
    
    if (jsonMatch != null) {
      try {
        final jsonStr = jsonMatch.group(1)!.trim();
        final data = jsonDecode(jsonStr) as Map<String, dynamic>;

        final items = <AiExpenseItem>[];
        if (data['items'] != null) {
          for (var item in data['items']) {
            items.add(AiExpenseItem(
              code: item['code']?.toString(),
              name: item['name']?.toString(),
              price: (item['price'] as num?)?.toDouble(),
            ));
          }
        }

        expense = AiExpense(
          storeName: data['storeName']?.toString(),
          totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
          discount: (data['discount'] as num?)?.toDouble() ?? 0.0,
          paymentMethod: data['paymentMethod']?.toString(),
          purchaseDate: data['purchaseDate'] != null
              ? DateTime.tryParse(data['purchaseDate'].toString())
              : null,
          currency: data['currency']?.toString() ?? 'PEN',
          items: items,
        );
      } catch (e) {
        debugPrint('Failed to parse expense JSON from chat: $e');
      }
    }

    final cleanReply = text
        .replaceAll(RegExp(r'<EXPENSE_JSON>.*?</EXPENSE_JSON>', dotAll: true), '')
        .trim();

    return ChatResult(reply: cleanReply, expense: expense);
  }

  @override
  Future<AiExpense?> extractExpenseFromImage(XFile imageFile) async {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty || apiKey == 'YOUR_API_KEY_HERE') {
      throw Exception('Gemini API Key is not configured. Please add it to your .env file.');
    }

    final client = GoogleAIClient.withApiKey(apiKey);

    const prompt = '''
      Extract from Spanish receipt image → return ONLY JSON:
      {
      storeName: string|null,
      totalAmount: number=0.0,
      currency: string='PEN',
      discount: number=0.0,
      paymentMethod: string|null,
      purchaseDate: string|null,
      items: [{code: string, name: string, price: number}]
      }
      Rules:
      * paymentMethod: match /(\\d{4}\\*{4}\\d{4})|(\\*{4}\\d{4})/ else null
      * purchaseDate: YYYY-MM-DD
      * items.price:
        * never use unit price if total exists
        * use rightmost price in row
        * else "MONTO" column if present
    ''';

    try {
      String jsonResponse = '';
      
      if (kIsWeb) {
        final bytes = await imageFile.readAsBytes();
        final response = await client.models.generateContent(
          model: 'gemini-2.5-flash-lite',
          request: GenerateContentRequest(
            serviceTier: ServiceTier.flex,
            contents: [
              Content(
                parts: [
                  Part.text(prompt),
                  Part.bytes(bytes, 'image/jpeg'),
                ],
              ),
            ],
          ),
        );
        jsonResponse = response.text ?? '';
      } else {
        final inputImage = InputImage.fromFilePath(imageFile.path);
        final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
        final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
        final String extractedText = recognizedText.text;
        textRecognizer.close();

        final response = await client.models.generateContent(
          model: 'gemini-2.5-flash-lite',
          request: GenerateContentRequest(
            serviceTier: ServiceTier.flex,
            contents: [
              Content(
                parts: [
                  Part.text("$prompt\n\nHere is the raw OCR text extracted from the receipt:\n$extractedText"),
                ],
              ),
            ],
          ),
        );
        jsonResponse = response.text ?? '';
      }

      jsonResponse = jsonResponse.replaceAll('```json', '').replaceAll('```', '').trim();
      final Map<String, dynamic> data = jsonDecode(jsonResponse);
      
      final String receiptCurrency = data['currency']?.toString() ?? 'PEN';
      final List<AiExpenseItem> expenseItems = [];
      if (data['items'] != null) {
        for (var item in data['items']) {
          expenseItems.add(AiExpenseItem(
            code: item['code']?.toString(),
            name: item['name']?.toString(),
            price: (item['price'] as num?)?.toDouble(),
          ));
        }
      }

      return AiExpense(
        storeName: data['storeName']?.toString(),
        totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
        discount: (data['discount'] as num?)?.toDouble() ?? 0.0,
        paymentMethod: data['paymentMethod']?.toString(),
        purchaseDate: data['purchaseDate'] != null ? DateTime.tryParse(data['purchaseDate']) : null,
        currency: receiptCurrency,
        items: expenseItems,
      );
    } catch (e) {
      debugPrint("Error extracting expense: $e");
      rethrow;
    } finally {
      client.close();
    }
  }
}
