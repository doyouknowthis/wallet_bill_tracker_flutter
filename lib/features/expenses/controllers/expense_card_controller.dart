import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../database/app_database.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/expense_provider.dart';
import '../widgets/edit_expense_sheet.dart';

class ExpenseCardController extends Notifier<void> {
  @override
  void build() {}

  void deleteExpense(int id) {
    ref.read(expenseServiceProvider).deleteExpense(id);
  }

  Future<void> openEditSheet(BuildContext context, Expense expense) async {
    final db = ref.read(databaseProvider);
    final items = await (db.select(db.expenseItems)
          ..where((t) => t.expenseId.equals(expense.id)))
        .get();

    if (context.mounted) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => EditExpenseSheet(
          expense: expense,
          items: items,
        ),
      );
    }
  }
}

final expenseCardControllerProvider =
    NotifierProvider<ExpenseCardController, void>(ExpenseCardController.new);
