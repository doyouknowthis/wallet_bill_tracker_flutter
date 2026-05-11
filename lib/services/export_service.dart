import 'dart:convert' show utf8;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:csv/csv.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

import '../database/app_database.dart';
import '../providers/database_provider.dart';

final exportServiceProvider = Provider<ExportService>((ref) {
  final db = ref.watch(databaseProvider);
  return ExportService(db);
});

class ExportService {
  final AppDatabase _db;

  ExportService(this._db);

  /// Exports the given [expenses] to a CSV file and shares it.
  /// 
  /// Note: The exported date field uses the actual `purchaseDate` of each
  /// expense. If a user manually set an older date but it appears under
  /// the current group header, the actual `purchaseDate` will be used in the CSV.
  ///
  /// Filename Account Logic:
  /// - 7355 -> BBVA
  /// - 0102 -> BCP
  /// - 1033 -> Salary
  ///
  /// Wallet does not support import 'labels', a workaround is to use 'payee' and a `automatic rule`.
  Future<void> exportExpensesToCsv(List<Expense> expenses, DateTime groupDate) async {
    List<List<dynamic>> rows = [];

    // Header row
    rows.add([
      'category',
      'currency',
      'amount',
      'type',
      'date',
      'labels',
      'payee',
      'note'
    ]);

    final dateFormatter = DateFormat('dd/MM/yyyy');

    for (final expense in expenses) {
      // Fetch items for this expense
      final items = await (_db.select(_db.expenseItems)
            ..where((t) => t.expenseId.equals(expense.id)))
          .get();

      final expenseDate = expense.purchaseDate ?? expense.createdAt ?? DateTime.now();
      final formattedDate = dateFormatter.format(expenseDate);
      final currency = expense.currency;

      for (final item in items) {
        final amountValue = item.price ?? 0.0;
        final formattedAmount = '-${amountValue.toStringAsFixed(2)}';

        rows.add([
          'Others', // category
          currency, // currency
          formattedAmount, // amount
          'Expenses', // type
          formattedDate, // date
          '', // labels
          item.label ?? '', // payee (workaround for Wallet labels)
          item.name ?? '', // note
        ]);
      }
    }

    String csvData = csv.encode(rows);

    final dateStr = DateFormat('yyyy_MM_dd').format(groupDate);
    
    // Determine account name for filename from the first expense
    String accountPart = '';
    if (expenses.isNotEmpty) {
      final firstPaymentMethod = expenses.first.paymentMethod;
      if (firstPaymentMethod == '7355') {
        accountPart = 'BBVA_';
      } else if (firstPaymentMethod == '0102') {
        accountPart = 'BCP_';
      } else if (firstPaymentMethod == '1033') {
        accountPart = 'Salary_';
      }
    }

    final fileName = 'Expenses_$accountPart$dateStr.csv';
    
    // Use XFile.fromData for cross-platform support (Web/Mobile/Desktop)
    // This avoids using dart:io and path_provider which fail on Web.
    final xFile = XFile.fromData(
      utf8.encode(csvData),
      name: fileName,
      mimeType: 'text/csv',
    );

    await SharePlus.instance.share(
      ShareParams(
        files: [xFile],
        subject: 'Exported expenses for $dateStr',
        fileNameOverrides: [fileName],
      )
    );
  }
}
