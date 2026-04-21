import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ai_expense.dart';
import '../models/chat_message.dart';
import '../services/ai_service.dart';
import '../providers/expense_provider.dart';
import '../features/shared/widgets/payment_dialog.dart';

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final AiExpense? extractedExpense;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.extractedExpense,
    this.error,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    AiExpense? extractedExpense,
    bool clearExpense = false,
    String? error,
    bool clearError = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      extractedExpense: clearExpense ? null : (extractedExpense ?? this.extractedExpense),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ChatController extends AutoDisposeNotifier<ChatState> {
  late BaseAiService _aiService;

  @override
  ChatState build() {
    _aiService = ref.watch(aiServiceProvider);
    return const ChatState();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessage(role: 'user', text: text.trim());

    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
      clearError: true,
    );

    try {
      final result = await _aiService.chatExtractExpense(state.messages);

      final assistantMsg = ChatMessage(role: 'assistant', text: result.reply);

      state = state.copyWith(
        messages: [...state.messages, assistantMsg],
        isLoading: false,
        extractedExpense: result.expense,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> saveExpense(BuildContext context) async {
    final expense = state.extractedExpense;
    if (expense == null) return;

    String? paymentMethod = expense.paymentMethod;
    if ((paymentMethod == null || paymentMethod.isEmpty) && context.mounted) {
      paymentMethod = await showMandatoryPaymentDialog(context);
    }
    
    if (paymentMethod == null || paymentMethod.isEmpty) {
      return;
    }

    await ref.read(expenseServiceProvider).addExpense(
          storeName: expense.storeName,
          totalAmount: expense.totalAmount,
          discount: expense.discount,
          paymentMethod: paymentMethod,
          purchaseDate: expense.purchaseDate,
          currency: expense.currency,
          items: expense.items
                  ?.map((i) => ExpenseItemPayload(
                        code: i.code,
                        name: i.name,
                        price: i.price,
                      ))
                  .toList() ??
              [],
        );

    if (context.mounted) {
      reset();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Expense logged from ${expense.storeName ?? "chat"}!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }

  void reset() {
    state = const ChatState();
  }
}

final chatControllerProvider = AutoDisposeNotifierProvider<ChatController, ChatState>(ChatController.new);
