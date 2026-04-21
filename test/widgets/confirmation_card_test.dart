import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/features/chat/widgets/confirmation_card.dart';
import 'package:wallet_bill_tracker/models/ai_expense.dart';

import '../helpers/test_helpers.dart';

void main() {
  group('ConfirmationCard', () {
    group('expense summary', () {
      testWidgets('renders store name and amount', (tester) async {
        // Arrange
        final expense = AiExpense(
          storeName: 'Lima Market',
          totalAmount: 35.50,
          currency: 'PEN',
        );

        // Act
        await pumpWrapped(
          tester,
          ConfirmationCard(expense: expense, onSave: () {}),
        );

        // Assert
        expect(find.textContaining('Lima Market'), findsOneWidget);
        expect(find.textContaining('35.50'), findsOneWidget);
        expect(find.textContaining('PEN'), findsOneWidget);
      });

      testWidgets('renders Unknown when storeName is null', (tester) async {
        // Arrange
        final expense = AiExpense(totalAmount: 10.0);

        // Act
        await pumpWrapped(
          tester,
          ConfirmationCard(expense: expense, onSave: () {}),
        );

        // Assert
        expect(find.textContaining('Unknown'), findsOneWidget);
      });
    });

    group('payment method', () {
      testWidgets('shows payment method row when set', (tester) async {
        // Arrange
        final expense = AiExpense(
          storeName: 'Shop',
          totalAmount: 5.0,
          paymentMethod: '****1234',
        );

        // Act
        await pumpWrapped(
          tester,
          ConfirmationCard(expense: expense, onSave: () {}),
        );

        // Assert
        expect(find.textContaining('Card:'), findsOneWidget);
        expect(find.textContaining('****1234'), findsOneWidget);
      });

      testWidgets('hides payment method row when null', (tester) async {
        // Arrange
        final expense = AiExpense(storeName: 'Shop', totalAmount: 5.0);

        // Act
        await pumpWrapped(
          tester,
          ConfirmationCard(expense: expense, onSave: () {}),
        );

        // Assert
        expect(find.textContaining('Card:'), findsNothing);
      });
    });

    group('items', () {
      testWidgets('shows item count when items are present', (tester) async {
        // Arrange
        final expense = AiExpense(
          storeName: 'Shop',
          totalAmount: 20.0,
          items: [
            AiExpenseItem(name: 'Coffee', price: 8.0),
            AiExpenseItem(name: 'Cake', price: 12.0),
          ],
        );

        // Act
        await pumpWrapped(
          tester,
          ConfirmationCard(expense: expense, onSave: () {}),
        );

        // Assert
        expect(find.textContaining('2 item(s)'), findsOneWidget);
      });

      testWidgets('does not show items row when items list is null', (tester) async {
        // Arrange
        final expense = AiExpense(storeName: 'Shop', totalAmount: 5.0);

        // Act
        await pumpWrapped(
          tester,
          ConfirmationCard(expense: expense, onSave: () {}),
        );

        // Assert
        expect(find.textContaining('item(s)'), findsNothing);
      });
    });

    group('save action', () {
      testWidgets('tapping Save Expense button calls onSave callback', (tester) async {
        // Arrange
        var wasCalled = false;
        final expense = AiExpense(storeName: 'Shop', totalAmount: 10.0);

        // Act
        await pumpWrapped(
          tester,
          ConfirmationCard(expense: expense, onSave: () => wasCalled = true),
        );
        await tester.tap(find.text('Save Expense'));
        await tester.pump();

        // Assert
        expect(wasCalled, isTrue);
      });
    });
  });
}
