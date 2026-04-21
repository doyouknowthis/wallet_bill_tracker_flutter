import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/database/app_database.dart';
import 'package:wallet_bill_tracker/providers/expense_provider.dart';

/// Returns an in-memory [AppDatabase] that uses an ephemeral SQLite instance.
AppDatabase buildInMemoryDatabase() {
  return AppDatabase.forTesting(
    NativeDatabase.memory(
      setup: (db) => db.execute('PRAGMA foreign_keys = ON'),
    ),
  );
}

void main() {
  // Suppress Drift's debug warning about multiple DB instances — expected in tests
  // where setUp creates a fresh database per test case.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late ExpenseService service;

  setUp(() {
    db = buildInMemoryDatabase();
    service = ExpenseService(db);
  });

  tearDown(() async => db.close());

  // ── helpers ──────────────────────────────────────────────────────────────

  Future<int> insertBasicExpense({
    String? storeName = 'Test Store',
    double totalAmount = 10.0,
    String paymentMethod = '****1234',
  }) async {
    await service.addExpense(
      storeName: storeName,
      totalAmount: totalAmount,
      discount: 0.0,
      paymentMethod: paymentMethod,
      purchaseDate: DateTime(2024, 1, 15),
      currency: 'PEN',
      items: [ExpenseItemPayload(name: 'Item A', price: 10.0)],
    );
    final expenses = await db.select(db.expenses).get();
    return expenses.last.id;
  }

  // ── tests ─────────────────────────────────────────────────────────────────

  group('ExpenseService', () {
    group('addExpense', () {
      test('inserts a new expense row with correct fields', () async {
        // Arrange & Act
        await service.addExpense(
          storeName: 'Cafe Lima',
          totalAmount: 25.50,
          discount: 1.50,
          paymentMethod: '****5678',
          purchaseDate: DateTime(2024, 3, 10),
          currency: 'PEN',
          items: [],
        );

        // Assert
        final expenses = await db.select(db.expenses).get();
        expect(expenses, hasLength(1));
        final e = expenses.first;
        expect(e.storeName, equals('Cafe Lima'));
        expect(e.totalAmount, equals(25.50));
        expect(e.discount, equals(1.50));
        expect(e.paymentMethod, equals('****5678'));
        expect(e.currency, equals('PEN'));
      });

      test('inserts all child expense items', () async {
        // Arrange
        final items = [
          ExpenseItemPayload(name: 'Coffee', price: 8.0),
          ExpenseItemPayload(name: 'Cake', price: 12.0),
        ];

        // Act
        await service.addExpense(
          storeName: 'Cafe',
          totalAmount: 20.0,
          discount: 0.0,
          paymentMethod: '****1111',
          purchaseDate: DateTime(2024, 3, 10),
          currency: 'PEN',
          items: items,
        );

        // Assert
        final allItems = await db.select(db.expenseItems).get();
        expect(allItems, hasLength(2));
        final names = allItems.map((i) => i.name).toList();
        expect(names, containsAll(['Coffee', 'Cake']));
      });

      test('inserts expense with no items when items list is empty', () async {
        // Arrange & Act
        await service.addExpense(
          storeName: 'Shop',
          totalAmount: 5.0,
          discount: 0.0,
          paymentMethod: '****0000',
          purchaseDate: DateTime(2024, 1, 1),
          currency: 'PEN',
          items: [],
        );

        // Assert
        final items = await db.select(db.expenseItems).get();
        expect(items, isEmpty);
      });
    });

    group('updateExpense', () {
      test('updates the expense row fields', () async {
        // Arrange
        final id = await insertBasicExpense(storeName: 'Old Name', totalAmount: 5.0);

        // Act
        await service.updateExpense(
          id: id,
          storeName: 'New Name',
          totalAmount: 99.0,
          discount: 5.0,
          paymentMethod: '****9999',
          purchaseDate: DateTime(2024, 6, 1),
          currency: 'USD',
          items: [],
        );

        // Assert
        final expenses = await db.select(db.expenses).get();
        final updated = expenses.firstWhere((e) => e.id == id);
        expect(updated.storeName, equals('New Name'));
        expect(updated.totalAmount, equals(99.0));
        expect(updated.discount, equals(5.0));
        expect(updated.currency, equals('USD'));
      });

      test('replaces existing items with the new list', () async {
        // Arrange
        final id = await insertBasicExpense();
        // Original item count should be 1

        // Act
        await service.updateExpense(
          id: id,
          storeName: 'Store',
          totalAmount: 20.0,
          discount: 0.0,
          paymentMethod: '****1234',
          purchaseDate: DateTime(2024, 1, 15),
          currency: 'PEN',
          items: [
            ExpenseItemPayload(name: 'New Item 1', price: 10.0),
            ExpenseItemPayload(name: 'New Item 2', price: 10.0),
          ],
        );

        // Assert
        final items = await (db.select(db.expenseItems)
              ..where((t) => t.expenseId.equals(id)))
            .get();
        expect(items, hasLength(2));
        final names = items.map((i) => i.name).toList();
        expect(names, containsAll(['New Item 1', 'New Item 2']));
      });
    });

    group('deleteExpense', () {
      test('removes the expense row', () async {
        // Arrange
        final id = await insertBasicExpense();

        // Act
        await service.deleteExpense(id);

        // Assert
        final expenses = await db.select(db.expenses).get();
        expect(expenses.any((e) => e.id == id), isFalse);
      });

      test('cascade-deletes child items when expense is deleted', () async {
        // Arrange
        final id = await insertBasicExpense();
        final beforeItems = await (db.select(db.expenseItems)
              ..where((t) => t.expenseId.equals(id)))
            .get();
        expect(beforeItems, hasLength(1)); // sanity check

        // Act
        await service.deleteExpense(id);

        // Assert
        final afterItems = await (db.select(db.expenseItems)
              ..where((t) => t.expenseId.equals(id)))
            .get();
        expect(afterItems, isEmpty);
      });

      test('does nothing when expense id does not exist', () async {
        // Arrange
        await insertBasicExpense();

        // Act — delete a non-existent id
        await service.deleteExpense(9999);

        // Assert — original expense is unaffected
        final expenses = await db.select(db.expenses).get();
        expect(expenses, hasLength(1));
      });
    });
  });
}
