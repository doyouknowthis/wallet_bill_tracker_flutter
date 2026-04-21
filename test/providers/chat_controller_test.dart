import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/models/ai_expense.dart';
import 'package:wallet_bill_tracker/models/chat_message.dart';
import 'package:wallet_bill_tracker/providers/chat_provider.dart';
import 'package:wallet_bill_tracker/services/ai_service.dart';

// ---------- fakes ----------
class FakeAiService extends Fake implements BaseAiService {
  ChatResult? nextResult;
  Exception? nextError;

  @override
  Future<ChatResult> chatExtractExpense(List<ChatMessage> history) async {
    if (nextError != null) throw nextError!;
    return nextResult!;
  }

  @override
  void dispose() {}
}

// ---------- helpers ----------
ProviderContainer buildContainer({required FakeAiService fakeAiService}) {
  return ProviderContainer(
    overrides: [
      aiServiceProvider.overrideWithValue(fakeAiService),
    ],
  );
}

void main() {
  late FakeAiService fakeAiService;
  late ProviderContainer container;

  setUp(() {
    fakeAiService = FakeAiService();
    container = buildContainer(fakeAiService: fakeAiService);
  });

  tearDown(() => container.dispose());

  ChatController controller() => container.read(chatControllerProvider.notifier);
  ChatState state() => container.read(chatControllerProvider);

  group('ChatController', () {
    group('initial state', () {
      test('has empty messages, is not loading, no expense and no error', () {
        // Arrange & Act — state is read immediately after build
        final initial = state();

        // Assert
        expect(initial.messages, isEmpty);
        expect(initial.isLoading, isFalse);
        expect(initial.extractedExpense, isNull);
        expect(initial.error, isNull);
      });
    });

    group('sendMessage', () {
      test('does nothing when message is blank', () async {
        // Arrange
        final before = state();

        // Act
        await controller().sendMessage('   ');

        // Assert
        expect(state().messages, equals(before.messages));
      });

      test('appends user message and assistant reply on success', () async {
        // Arrange
        fakeAiService.nextResult = ChatResult(reply: 'Got it!', expense: null);

        // Act
        await controller().sendMessage('I bought coffee');

        // Assert
        final msgs = state().messages;
        expect(msgs, hasLength(2));
        expect(msgs.first.role, equals('user'));
        expect(msgs.first.text, equals('I bought coffee'));
        expect(msgs.last.role, equals('assistant'));
        expect(msgs.last.text, equals('Got it!'));
      });

      test('sets isLoading to false after successful response', () async {
        // Arrange
        fakeAiService.nextResult = ChatResult(reply: 'Done', expense: null);

        // Act
        await controller().sendMessage('coffee');

        // Assert
        expect(state().isLoading, isFalse);
      });

      test('stores extracted expense when AI returns one', () async {
        // Arrange
        final expense = AiExpense(storeName: 'Cafe', totalAmount: 5.0);
        fakeAiService.nextResult = ChatResult(reply: 'Logged!', expense: expense);

        // Act
        await controller().sendMessage('I had coffee at Cafe for 5 soles');

        // Assert
        expect(state().extractedExpense?.storeName, equals('Cafe'));
        expect(state().extractedExpense?.totalAmount, equals(5.0));
      });

      test('sets error and resets isLoading when AI throws', () async {
        // Arrange
        fakeAiService.nextError = Exception('API error');

        // Act
        await controller().sendMessage('hello');

        // Assert
        expect(state().isLoading, isFalse);
        expect(state().error, contains('API error'));
      });

      test('clears previous error on new send attempt', () async {
        // Arrange — first send fails
        fakeAiService.nextError = Exception('bad');
        await controller().sendMessage('first');
        expect(state().error, isNotNull);

        // Act — second send succeeds
        fakeAiService.nextError = null;
        fakeAiService.nextResult = ChatResult(reply: 'ok', expense: null);
        await controller().sendMessage('second');

        // Assert
        expect(state().error, isNull);
      });
    });

    group('reset', () {
      test('reverts state back to initial ChatState', () async {
        // Arrange — put the controller into a non-initial state
        fakeAiService.nextResult = ChatResult(
          reply: 'Sure!',
          expense: AiExpense(storeName: 'Shop'),
        );
        await controller().sendMessage('bought something');
        expect(state().messages, isNotEmpty);

        // Act
        controller().reset();

        // Assert
        final s = state();
        expect(s.messages, isEmpty);
        expect(s.isLoading, isFalse);
        expect(s.extractedExpense, isNull);
        expect(s.error, isNull);
      });
    });
  });
}
