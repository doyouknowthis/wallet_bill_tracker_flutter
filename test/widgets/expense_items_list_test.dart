import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/database/app_database.dart';
import 'package:wallet_bill_tracker/features/expenses/widgets/expense_items_list.dart';
import 'package:wallet_bill_tracker/providers/expense_provider.dart';

import '../helpers/test_helpers.dart';

void main() {
  const expenseId = 1;

  group('ExpenseItemsList', () {
    testWidgets('shows No items recorded when list is empty', (tester) async {
      // Arrange
      await pumpWrapped(
        tester,
        const ExpenseItemsList(expenseId: expenseId, currency: 'PEN'),
        overrides: [
          expenseItemsProvider(expenseId)
              .overrideWith((_) => Stream.value([])),
        ],
      );

      // Assert
      expect(find.text('No items recorded'), findsOneWidget);
    });

    testWidgets('renders one row per item when data is available',
        (tester) async {
      // Arrange
      final items = [
        ExpenseItem(
            id: 1, expenseId: expenseId, code: null, name: 'Coffee', price: 5.0),
        ExpenseItem(
            id: 2, expenseId: expenseId, code: null, name: 'Cake', price: 8.0),
      ];

      // Act
      await pumpWrapped(
        tester,
        const ExpenseItemsList(expenseId: expenseId, currency: 'PEN'),
        overrides: [
          expenseItemsProvider(expenseId)
              .overrideWith((_) => Stream.value(items)),
        ],
      );

      // Assert
      expect(find.text('Coffee'), findsOneWidget);
      expect(find.text('Cake'), findsOneWidget);
    });

    testWidgets('renders price with currency for each item', (tester) async {
      // Arrange
      final items = [
        ExpenseItem(
            id: 1,
            expenseId: expenseId,
            code: null,
            name: 'Bread',
            price: 3.75),
      ];

      // Act
      await pumpWrapped(
        tester,
        const ExpenseItemsList(expenseId: expenseId, currency: 'USD'),
        overrides: [
          expenseItemsProvider(expenseId)
              .overrideWith((_) => Stream.value(items)),
        ],
      );

      // Assert
      expect(find.textContaining('USD 3.75'), findsOneWidget);
    });

    testWidgets('shows loading indicator before data arrives', (tester) async {
      // Arrange — stream that never emits keeps provider in AsyncLoading state
      final streamController = StreamController<List<ExpenseItem>>();
      addTearDown(streamController.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            expenseItemsProvider(expenseId)
                .overrideWith((_) => streamController.stream),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: ExpenseItemsList(expenseId: expenseId, currency: 'PEN'),
            ),
          ),
        ),
      );
      // Single pump — stream hasn't emitted, so provider is still loading
      await tester.pump();

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
