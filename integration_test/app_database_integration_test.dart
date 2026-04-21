import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:wallet_bill_tracker/database/app_database.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('AppDatabase Integration', () {
    late AppDatabase db;
    late File dbFile;

    setUp(() async {
      // Get a temporary directory for the test database
      final dbFolder = await getApplicationDocumentsDirectory();
      dbFile = File(p.join(dbFolder.path, 'integration_test_db.sqlite'));
      
      // Ensure we start with a clean state
      if (await dbFile.exists()) {
        await dbFile.delete();
      }
      
      db = AppDatabase.forTesting(
        NativeDatabase(dbFile, setup: (database) {
          database.execute('PRAGMA foreign_keys = ON');
        }),
      );
    });

    tearDown(() async {
      await db.close();
      if (await dbFile.exists()) {
        await dbFile.delete();
      }
    });

    testWidgets('verify persistence across database instances', (tester) async {
      // 1. Arrange: Insert a record into the first instance
      final expenseDate = DateTime(2024, 4, 20);
      await db.into(db.expenses).insert(
            ExpensesCompanion.insert(
              storeName: const Value('Integration Store'),
              totalAmount: const Value(99.99),
              purchaseDate: Value(expenseDate),
              currency: const Value('USD'),
            ),
          );

      // 2. Act: Close the current database and create a new instance pointing to the same file
      await db.close();
      
      final db2 = AppDatabase.forTesting(
        NativeDatabase(dbFile, setup: (database) {
          database.execute('PRAGMA foreign_keys = ON');
        }),
      );

      // 3. Assert: Retrieve and verify data from the second instance
      final expenses = await db2.select(db2.expenses).get();
      
      expect(expenses, hasLength(1));
      expect(expenses.first.storeName, equals('Integration Store'));
      expect(expenses.first.totalAmount, equals(99.99));
      expect(expenses.first.currency, equals('USD'));
      
      await db2.close();
    });

    testWidgets('verify foreign key cascade deletion in persistent file', (tester) async {
      // 1. Arrange: Insert parent and child
      final id = await db.into(db.expenses).insert(
            ExpensesCompanion.insert(
              storeName: const Value('Parent'),
            ),
          );
      
      await db.into(db.expenseItems).insert(
            ExpenseItemsCompanion.insert(
              expenseId: id,
              name: const Value('Child'),
            ),
          );

      // 2. Act: Delete parent
      await (db.delete(db.expenses)..where((t) => t.id.equals(id))).go();

      // 3. Assert: Child should be gone
      final items = await db.select(db.expenseItems).get();
      expect(items, isEmpty);
    });
  });
}
