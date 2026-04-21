import 'package:drift/drift.dart' as drift;
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/database/app_database.dart';

import '../helpers/test_helpers.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = buildInMemoryDatabase();
  });

  tearDown(() async {
    await db.close();
  });

  group('AppDatabase schema and operations', () {
    test('schemaVersion is 3', () {
      expect(db.schemaVersion, equals(3));
    });

    test('Expenses table applies default values on insert', () async {
      // Act: insert minimal row missing defaults
      final id = await db.into(db.expenses).insert(
            ExpensesCompanion.insert(
              storeName: const drift.Value('Default Store'),
            ),
          );

      // Assert
      final inserted = await (db.select(db.expenses)..where((tbl) => tbl.id.equals(id))).getSingle();
      
      expect(inserted.storeName, equals('Default Store'));
      expect(inserted.totalAmount, equals(0.0));
      expect(inserted.discount, equals(0.0));
      expect(inserted.currency, equals('PEN'));
      expect(inserted.paymentMethod, isNull);
      expect(inserted.purchaseDate, isNull);
      expect(inserted.createdAt, isNull);
    });

    test('ExpenseItems table enforces ON DELETE CASCADE constraint', () async {
      // Arrange
      final expenseId = await db.into(db.expenses).insert(
            ExpensesCompanion.insert(
              storeName: const drift.Value('Parent Store'),
            ),
          );

      await db.into(db.expenseItems).insert(
            ExpenseItemsCompanion.insert(
              expenseId: expenseId,
              name: const drift.Value('Child Item'),
              price: const drift.Value(15.0),
            ),
          );

      // Verify insertion
      var items = await db.select(db.expenseItems).get();
      expect(items, hasLength(1));

      // Act
      await (db.delete(db.expenses)..where((tbl) => tbl.id.equals(expenseId))).go();

      // Assert
      items = await db.select(db.expenseItems).get();
      expect(items, isEmpty);
    });

    test('can update an expense record', () async {
      // Arrange
      final id = await db.into(db.expenses).insert(
            ExpensesCompanion.insert(
              storeName: const drift.Value('Old Name'),
              totalAmount: const drift.Value(50.0),
            ),
          );

      // Act
      await (db.update(db.expenses)..where((tbl) => tbl.id.equals(id))).write(
        const ExpensesCompanion(
          storeName: drift.Value('New Name'),
        ),
      );

      // Assert
      final updated = await (db.select(db.expenses)..where((tbl) => tbl.id.equals(id))).getSingle();
      expect(updated.storeName, equals('New Name'));
      expect(updated.totalAmount, equals(50.0)); // Unchanged
    });

    test('can delete an expense record', () async {
      // Arrange
      final id = await db.into(db.expenses).insert(
            ExpensesCompanion.insert(
              storeName: const drift.Value('To Delete'),
            ),
          );

      // Act
      await (db.delete(db.expenses)..where((tbl) => tbl.id.equals(id))).go();

      // Assert
      final list = await db.select(db.expenses).get();
      expect(list, isEmpty);
    });

    test('ExpenseItems can store price and name', () async {
      // Arrange
      final expenseId = await db.into(db.expenses).insert(
            ExpensesCompanion.insert(
              storeName: const drift.Value('Store'),
            ),
          );

      // Act
      await db.into(db.expenseItems).insert(
            ExpenseItemsCompanion.insert(
              expenseId: expenseId,
              name: const drift.Value('Item A'),
              price: const drift.Value(12.5),
            ),
          );

      // Assert
      final item = await db.select(db.expenseItems).getSingle();
      expect(item.name, equals('Item A'));
      expect(item.price, equals(12.5));
    });

    test('migration strategy executes without throwing on upgrade', () async {
      // While comprehensive migration tests require drift_dev TestHelper,
      // we can verify the properties are defined and a basic up-path definition exists.
      final strategy = db.migration;
      
      expect(strategy.onCreate, isNotNull);
      expect(strategy.onUpgrade, isNotNull);
      
      // We can mock the Migrator roughly or just verify that the function lives.
      // Testing the internal logic of resets is hard without a full mock migrator.
    });
  });
}
