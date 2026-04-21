import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/models/ai_expense.dart';

void main() {
  group('AiExpense', () {
    group('default values', () {
      test('totalAmount defaults to 0.0', () {
        // Arrange & Act
        final expense = AiExpense();

        // Assert
        expect(expense.totalAmount, equals(0.0));
      });

      test('discount defaults to 0.0', () {
        // Arrange & Act
        final expense = AiExpense();

        // Assert
        expect(expense.discount, equals(0.0));
      });

      test('currency defaults to PEN', () {
        // Arrange & Act
        final expense = AiExpense();

        // Assert
        expect(expense.currency, equals('PEN'));
      });

      test('optional fields default to null', () {
        // Arrange & Act
        final expense = AiExpense();

        // Assert
        expect(expense.storeName, isNull);
        expect(expense.paymentMethod, isNull);
        expect(expense.purchaseDate, isNull);
        expect(expense.items, isNull);
      });
    });

    group('construction with values', () {
      test('stores all provided fields correctly', () {
        // Arrange
        final date = DateTime(2024, 3, 20);
        final items = [AiExpenseItem(code: '001', name: 'Apple', price: 1.5)];

        // Act
        final expense = AiExpense(
          storeName: 'SuperMarket',
          totalAmount: 15.50,
          discount: 2.0,
          paymentMethod: '****1234',
          purchaseDate: date,
          currency: 'USD',
          items: items,
        );

        // Assert
        expect(expense.storeName, equals('SuperMarket'));
        expect(expense.totalAmount, equals(15.50));
        expect(expense.discount, equals(2.0));
        expect(expense.paymentMethod, equals('****1234'));
        expect(expense.purchaseDate, equals(date));
        expect(expense.currency, equals('USD'));
        expect(expense.items, equals(items));
      });
    });
  });

  group('AiExpenseItem', () {
    test('stores code, name, and price when provided', () {
      // Arrange & Act
      final item = AiExpenseItem(code: 'A01', name: 'Bread', price: 3.75);

      // Assert
      expect(item.code, equals('A01'));
      expect(item.name, equals('Bread'));
      expect(item.price, equals(3.75));
    });

    test('all fields default to null when not provided', () {
      // Arrange & Act
      final item = AiExpenseItem();

      // Assert
      expect(item.code, isNull);
      expect(item.name, isNull);
      expect(item.price, isNull);
    });
  });
}
