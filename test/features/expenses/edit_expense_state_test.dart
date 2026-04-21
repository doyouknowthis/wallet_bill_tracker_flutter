import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/features/expenses/controllers/edit_expense_controller.dart';

void main() {
  group('EditExpenseState', () {
    group('default constructor', () {
      test('initializes with null purchaseDate, not saving, and 0 items', () {
        // Arrange & Act
        final state = EditExpenseState();

        // Assert
        expect(state.purchaseDate, isNull);
        expect(state.isSaving, isFalse);
        expect(state.itemsCount, equals(0));
      });
    });

    group('copyWith', () {
      test('keeps existing values when no arguments are passed', () {
        // Arrange
        final date = DateTime(2024, 3, 15);
        final original = EditExpenseState(
          purchaseDate: date,
          isSaving: true,
          itemsCount: 3,
        );

        // Act
        final copy = original.copyWith();

        // Assert
        expect(copy.purchaseDate, equals(date));
        expect(copy.isSaving, isTrue);
        expect(copy.itemsCount, equals(3));
      });

      test('overrides only the isSaving field when provided', () {
        // Arrange
        final date = DateTime(2024, 3, 15);
        final original = EditExpenseState(
          purchaseDate: date,
          isSaving: false,
          itemsCount: 2,
        );

        // Act
        final copy = original.copyWith(isSaving: true);

        // Assert
        expect(copy.isSaving, isTrue);
        expect(copy.purchaseDate, equals(date)); // untouched
        expect(copy.itemsCount, equals(2));      // untouched
      });

      test('overrides only the purchaseDate field when provided', () {
        // Arrange
        final newDate = DateTime(2025, 1, 1);
        final original = EditExpenseState(isSaving: true, itemsCount: 5);

        // Act
        final copy = original.copyWith(purchaseDate: newDate);

        // Assert
        expect(copy.purchaseDate, equals(newDate));
        expect(copy.isSaving, isTrue);   // untouched
        expect(copy.itemsCount, equals(5)); // untouched
      });

      test('overrides only the itemsCount field when provided', () {
        // Arrange
        final original = EditExpenseState(itemsCount: 1);

        // Act
        final copy = original.copyWith(itemsCount: 4);

        // Assert
        expect(copy.itemsCount, equals(4));
        expect(copy.isSaving, isFalse); // untouched
      });

      test('all three fields can be overridden simultaneously', () {
        // Arrange
        final original = EditExpenseState(isSaving: false, itemsCount: 0);
        final newDate = DateTime(2024, 12, 31);

        // Act
        final copy = original.copyWith(
          purchaseDate: newDate,
          isSaving: true,
          itemsCount: 10,
        );

        // Assert
        expect(copy.purchaseDate, equals(newDate));
        expect(copy.isSaving, isTrue);
        expect(copy.itemsCount, equals(10));
      });
    });
  });
}
