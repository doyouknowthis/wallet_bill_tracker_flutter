import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../database/app_database.dart';
import '../../../services/export_service.dart';

class ExpenseGroupHeader extends ConsumerWidget {
  final DateTime date;
  final List<Expense> expenses;

  const ExpenseGroupHeader({
    super.key,
    required this.date,
    required this.expenses,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withAlpha(150),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.calendar_today_rounded,
            size: 16,
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(width: 8),
          Text(
            _formatDate(date),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.download_rounded),
            iconSize: 20,
            tooltip: 'Export CSV',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            color: theme.colorScheme.secondary,
            onPressed: () async {
              ScaffoldMessenger.of(context).clearSnackBars();
              
              if (expenses.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('No expenses to export for this date.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }

              try {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Preparing CSV export...'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                
                final exportService = ref.read(exportServiceProvider);
                await exportService.exportExpensesToCsv(expenses, date);
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Export failed: $e'),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime groupDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (groupDate.isAtSameMomentAs(today)) {
      return 'Today';
    } else if (groupDate.isAtSameMomentAs(yesterday)) {
        return 'Yesterday';
    } else {
        return DateFormat.yMMMd().format(groupDate);
    }
  }
}
