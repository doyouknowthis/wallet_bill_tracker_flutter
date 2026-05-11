import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get storeName => text().nullable()();
  RealColumn get totalAmount => real().withDefault(const Constant(0.0))();
  RealColumn get discount => real().withDefault(const Constant(0.0))();
  TextColumn get paymentMethod => text().nullable()();
  DateTimeColumn get purchaseDate => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  TextColumn get currency => text().withDefault(const Constant('PEN'))();
}

class ExpenseItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get expenseId => integer().references(Expenses, #id, onDelete: KeyAction.cascade)();
  TextColumn get code => text().nullable()();
  TextColumn get name => text().nullable()();
  RealColumn get price => real().nullable()();
  TextColumn get label => text().nullable()();
}

@DriftDatabase(tables: [Expenses, ExpenseItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Named constructor for unit tests — accepts any [QueryExecutor],
  /// e.g. [NativeDatabase.memory()].
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 3) {
        // --- MIGRATION DOCUMENTATION ---
        // v1 -> v2: Renamed 'creditCardUsed' to 'paymentMethod', added 'currency' to both tables
        // v2 -> v3: Removed 'currency' from ExpenseItems (items inherit currency from parent Expense)
        
        // --- RESET TO CLEAN START ---
        for (final table in allTables) {
          await m.deleteTable(table.entityName);
        }
        await m.createAll();
      } else if (from == 3) {
        // v3 -> v4: Added 'label' to ExpenseItems
        await m.addColumn(expenseItems, expenseItems.label);
      }
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'wallet_bill_tracker',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }
}
