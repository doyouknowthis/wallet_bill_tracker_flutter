import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/features/expenses/widgets/expense_empty_state.dart';

import '../helpers/test_helpers.dart';

void main() {
  group('ExpenseEmptyState', () {
    testWidgets('renders No expenses yet headline', (tester) async {
      // Arrange & Act
      await pumpWrapped(tester, const ExpenseEmptyState());

      // Assert
      expect(find.text('No expenses yet'), findsOneWidget);
    });

    testWidgets('renders wallet icon', (tester) async {
      // Arrange & Act
      await pumpWrapped(tester, const ExpenseEmptyState());

      // Assert
      expect(find.byIcon(Icons.account_balance_wallet_rounded), findsOneWidget);
    });

    testWidgets('renders add-expense helper subtitle', (tester) async {
      // Arrange & Act
      await pumpWrapped(tester, const ExpenseEmptyState());

      // Assert
      expect(find.textContaining('Tap + to add'), findsOneWidget);
    });
  });
}
