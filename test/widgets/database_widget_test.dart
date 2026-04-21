import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/database/app_database.dart';
import 'package:wallet_bill_tracker/providers/database_provider.dart';
import 'package:wallet_bill_tracker/providers/expense_provider.dart';

import '../helpers/test_helpers.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = buildInMemoryDatabase();
  });

  tearDown(() async {
    await db.close();
  });

  group('Database Widget Integration', () {
    testWidgets('UI reacts to database stream updates', (tester) async {
      // Arrange: A simple widget that shows the count of expenses
      final widget = Consumer(
        builder: (context, ref, child) {
          final expenses = ref.watch(expenseListProvider);
          return expenses.when(
            data: (list) => Text('Count: ${list.length}'),
            loading: () => const CircularProgressIndicator(),
            error: (err, stack) => Text('Error: $err'),
          );
        },
      );

      await pumpWrapped(
        tester,
        widget,
        overrides: [
          databaseProvider.overrideWithValue(db),
        ],
      );

      // Verify initially empty
      expect(find.text('Count: 0'), findsOneWidget);

      // Act: Insert an expense directly into DB
      await db.into(db.expenses).insert(
            ExpensesCompanion.insert(
              storeName: const Value('Test Store'),
            ),
          );
      
      // Allow the stream to emit and the widget to rebuild
      await tester.pumpAndSettle();

      // Assert: UI updated automatically
      expect(find.text('Count: 1'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets('UI handles database error state', (tester) async {
      // Arrange: A widget that watches the provider
      final widget = Consumer(
        builder: (context, ref, child) {
          final expenses = ref.watch(expenseListProvider);
          return expenses.when(
            data: (list) => Text('Count: ${list.length}'),
            loading: () => const CircularProgressIndicator(),
            error: (err, stack) => Text('Error: $err'),
          );
        },
      );

      // Override the provider to throw an error
      await pumpWrapped(
        tester,
        widget,
        overrides: [
          expenseListProvider.overrideWith((ref) => Stream.error('DB Failed')),
        ],
      );

      // Assert
      expect(find.text('Error: DB Failed'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
    });
  });
}
