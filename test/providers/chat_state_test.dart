import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/models/ai_expense.dart';
import 'package:wallet_bill_tracker/models/chat_message.dart';
import 'package:wallet_bill_tracker/providers/chat_provider.dart';

void main() {
  group('ChatState', () {
    group('default constructor', () {
      test('initializes with empty messages, not loading, no expense, no error', () {
        // Arrange & Act
        const state = ChatState();

        // Assert
        expect(state.messages, isEmpty);
        expect(state.isLoading, isFalse);
        expect(state.extractedExpense, isNull);
        expect(state.error, isNull);
      });
    });

    group('copyWith', () {
      test('keeps all existing values when no arguments are passed', () {
        // Arrange
        final msg = ChatMessage(role: 'user', text: 'hi');
        final expense = AiExpense(storeName: 'Shop');
        final original = ChatState(
          messages: [msg],
          isLoading: true,
          extractedExpense: expense,
          error: 'oops',
        );

        // Act
        final copy = original.copyWith();

        // Assert
        expect(copy.messages, equals([msg]));
        expect(copy.isLoading, isTrue);
        expect(copy.extractedExpense, equals(expense));
        expect(copy.error, equals('oops'));
      });

      test('overrides only the fields that are passed', () {
        // Arrange
        const original = ChatState(isLoading: true, error: 'fail');

        // Act
        final copy = original.copyWith(isLoading: false);

        // Assert
        expect(copy.isLoading, isFalse);
        expect(copy.error, equals('fail')); // untouched
      });

      test('clearExpense sets extractedExpense to null regardless of new value', () {
        // Arrange
        final expense = AiExpense(storeName: 'Old Shop');
        final original = ChatState(extractedExpense: expense);

        // Act
        final copy = original.copyWith(clearExpense: true);

        // Assert
        expect(copy.extractedExpense, isNull);
      });

      test('clearError sets error to null regardless of existing error', () {
        // Arrange
        final original = ChatState(error: 'something went wrong');

        // Act
        final copy = original.copyWith(clearError: true);

        // Assert
        expect(copy.error, isNull);
      });

      test('a new extractedExpense overrides the old one when clearExpense is false', () {
        // Arrange
        final oldExpense = AiExpense(storeName: 'Old');
        final newExpense = AiExpense(storeName: 'New');
        final original = ChatState(extractedExpense: oldExpense);

        // Act
        final copy = original.copyWith(extractedExpense: newExpense);

        // Assert
        expect(copy.extractedExpense?.storeName, equals('New'));
      });
    });
  });
}
