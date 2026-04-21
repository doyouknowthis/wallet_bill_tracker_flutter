import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import 'expense_provider.dart';

/// Provider that transforms the raw list of expenses into a map grouped by date.
/// The keys are [DateTime] representing the start of the day.
/// The values are lists of [Expense] matching that date.
final groupedExpensesProvider = Provider<AsyncValue<Map<DateTime, List<Expense>>>>((ref) {
  final rawExpensesAsync = ref.watch(expenseListProvider);
  
  return rawExpensesAsync.whenData((expenses) {
    if (expenses.isEmpty) {
      return {};
    }

    // Grouping by date (normalized to midnight)
    final Map<DateTime, List<Expense>> grouped = {};
    for (final expense in expenses) {
      final date = expense.purchaseDate ?? expense.createdAt ?? DateTime.now();
      final normalizedDate = DateTime(date.year, date.month, date.day);
      grouped.putIfAbsent(normalizedDate, () => []).add(expense);
    }

    // Sort the keys (dates) descending
    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    // Build the final ordered map
    final Map<DateTime, List<Expense>> sortedGroupedMap = {};
    for (final key in sortedKeys) {
      // Sort expenses within the day by their actual timestamp descending
      grouped[key]!.sort((a, b) {
        final dateA = a.purchaseDate ?? a.createdAt ?? DateTime.now();
        final dateB = b.purchaseDate ?? b.createdAt ?? DateTime.now();
        return dateB.compareTo(dateA);
      });
      sortedGroupedMap[key] = grouped[key]!;
    }

    return sortedGroupedMap;
  });
});
