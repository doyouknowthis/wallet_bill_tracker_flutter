import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../database/app_database.dart';
import 'database_provider.dart';

final expenseListProvider = StreamProvider<List<Expense>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.expenses)
        ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)]))
      .watch();
});

final expenseItemsProvider = StreamProvider.family<List<ExpenseItem>, int>((ref, expenseId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.expenseItems)..where((t) => t.expenseId.equals(expenseId))).watch();
});

final expenseServiceProvider = Provider((ref) {
  final db = ref.watch(databaseProvider);
  return ExpenseService(db);
});

class ExpenseService {
  final AppDatabase db;
  ExpenseService(this.db);

  Future<void> addExpense({
    required String? storeName,
    required double totalAmount,
    required double discount,
    required String? paymentMethod,
    required DateTime? purchaseDate,
    required String currency,
    required List<ExpenseItemPayload> items,
  }) async {
    await db.transaction(() async {
      final expenseId = await db.into(db.expenses).insert(
            ExpensesCompanion.insert(
              storeName: Value(storeName),
              totalAmount: Value(totalAmount),
              discount: Value(discount),
              paymentMethod: Value(paymentMethod),
              purchaseDate: Value(purchaseDate),
              createdAt: Value(DateTime.now()),
              currency: Value(currency),
            ),
          );

      for (var item in items) {
        await db.into(db.expenseItems).insert(
              ExpenseItemsCompanion.insert(
                expenseId: expenseId,
                code: Value(item.code),
                name: Value(item.name),
                price: Value(item.price),
                label: Value(item.label),
              ),
            );
      }
    });
  }

  Future<void> updateExpense({
    required int id,
    required String? storeName,
    required double totalAmount,
    required double discount,
    required String? paymentMethod,
    required DateTime? purchaseDate,
    required String currency,
    required List<ExpenseItemPayload> items,
  }) async {
    await db.transaction(() async {
      await (db.update(db.expenses)..where((t) => t.id.equals(id))).write(
        ExpensesCompanion(
          storeName: Value(storeName),
          totalAmount: Value(totalAmount),
          discount: Value(discount),
          paymentMethod: Value(paymentMethod),
          purchaseDate: Value(purchaseDate),
          currency: Value(currency),
        ),
      );

      // Delete existing items for the expense and insert the new/updated ones
      await (db.delete(db.expenseItems)..where((t) => t.expenseId.equals(id))).go();

      for (var item in items) {
        await db.into(db.expenseItems).insert(
              ExpenseItemsCompanion.insert(
                expenseId: id,
                code: Value(item.code),
                name: Value(item.name),
                price: Value(item.price),
                label: Value(item.label),
              ),
            );
      }
    });
  }

  Future<void> deleteExpense(int id) async {
    await (db.delete(db.expenses)..where((t) => t.id.equals(id))).go();
  }
}

class ExpenseItemPayload {
  final String? code;
  final String? name;
  final double? price;
  final String? label;
  ExpenseItemPayload({this.code, this.name, this.price, this.label});
}
