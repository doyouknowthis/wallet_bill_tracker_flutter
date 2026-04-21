import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/database/app_database.dart';
import 'package:wallet_bill_tracker/features/expenses/widgets/expense_empty_state.dart';
import 'package:wallet_bill_tracker/features/expenses/widgets/expense_group_header.dart';
import 'package:wallet_bill_tracker/main.dart';
import 'package:wallet_bill_tracker/providers/database_provider.dart';

import '../helpers/test_helpers.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = buildInMemoryDatabase());
  tearDown(() async => db.close());

  /// Pumps the full [HomePage] against an in-memory database.
  Future<void> pumpHomePage(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Inserts a minimal expense row directly into the in-memory DB.
  Future<void> insertExpense({
    String storeName = 'Test Store',
    double totalAmount = 10.0,
    DateTime? purchaseDate,
    DateTime? createdAt,
  }) async {
    await db.into(db.expenses).insert(
          ExpensesCompanion.insert(
            storeName: drift.Value(storeName),
            totalAmount: drift.Value(totalAmount),
            discount: const drift.Value(0.0),
            paymentMethod: const drift.Value(null),
            purchaseDate: drift.Value(purchaseDate),
            createdAt: drift.Value(createdAt ?? DateTime(2024, 4, 10)),
            currency: const drift.Value('PEN'),
          ),
        );
  }

  group('HomePage integration', () {
    testWidgets('shows ExpenseEmptyState when the database is empty',
        (tester) async {
      // Arrange — no expenses inserted

      // Act
      await pumpHomePage(tester);

      // Assert
      expect(find.byType(ExpenseEmptyState), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets(
        'shows ExpenseGroupHeader and expense card when an expense exists',
        (tester) async {
      // Arrange
      await insertExpense(
        storeName: 'Supermercado Wong',
        purchaseDate: DateTime(2024, 4, 10),
      );

      // Act
      await pumpHomePage(tester);

      // Assert
      expect(find.byType(ExpenseGroupHeader), findsOneWidget);
      expect(find.text('Supermercado Wong'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets(
        'Load More button appears when date groups exceed the day limit',
        (tester) async {
      // Arrange — 8 expenses on 8 different days; default dayLimit = 7
      for (int i = 0; i < 8; i++) {
        await insertExpense(
          storeName: 'Store $i',
          purchaseDate: DateTime(2024, 4, i + 1),
        );
      }

      // Act
      await pumpHomePage(tester);

      // Assert — button might be off-screen
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await tester.pumpAndSettle();

      expect(find.text('Load More'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets('Load More button is absent when all groups fit within the limit',
        (tester) async {
      // Arrange — 3 expenses on 3 different days; well within dayLimit = 7
      for (int i = 0; i < 3; i++) {
        await insertExpense(
          storeName: 'Shop $i',
          purchaseDate: DateTime(2024, 4, i + 1),
        );
      }

      // Act
      await pumpHomePage(tester);

      // Assert
      expect(find.text('Load More'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets('tapping Load More reveals all expense groups', (tester) async {
      // Arrange — 8 expenses on distinct days, only 7 visible initially
      for (int i = 0; i < 8; i++) {
        await insertExpense(
          storeName: 'Store $i',
          purchaseDate: DateTime(2024, 4, i + 1),
        );
      }
      await pumpHomePage(tester);

      // Scroll to button
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.text('Load More'), findsOneWidget); // sanity

      // Act
      await tester.tap(find.text('Load More'));
      await tester.pumpAndSettle();

      // Assert — dayLimit incremented to 14; button is gone
      expect(find.text('Load More'), findsNothing);

      // Verify we can scroll to the last expense group (Store 0, which was added first but is chronologically oldest so it's at the bottom)
      await tester.scrollUntilVisible(
        find.text('Store 0'),
        500.0,
        scrollable: find.byType(Scrollable),
      );
      expect(find.text('Store 0'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
    });
  });
}
