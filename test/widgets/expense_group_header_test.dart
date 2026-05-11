import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/features/expenses/widgets/expense_group_header.dart';

import '../helpers/test_helpers.dart';

void main() {
  group('ExpenseGroupHeader', () {
    group('date label', () {
      testWidgets("renders Today for today's date", (tester) async {
        // Arrange
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);

        // Act
        await pumpWrapped(tester, ExpenseGroupHeader(date: today, expenses: const []));

        // Assert
        expect(find.text('Today'), findsOneWidget);
      });

      testWidgets("renders Yesterday for yesterday's date", (tester) async {
        // Arrange
        final yesterday = DateTime.now().subtract(const Duration(days: 1));
        final normalized =
            DateTime(yesterday.year, yesterday.month, yesterday.day);

        // Act
        await pumpWrapped(tester, ExpenseGroupHeader(date: normalized, expenses: const []));

        // Assert
        expect(find.text('Yesterday'), findsOneWidget);
      });

      testWidgets('renders formatted date for older dates', (tester) async {
        // Arrange
        final oldDate = DateTime(2024, 4, 10);

        // Act
        await pumpWrapped(tester, ExpenseGroupHeader(date: oldDate, expenses: const []));

        // Assert — intl DateFormat.yMMMd() in US English locale
        expect(find.text('Apr 10, 2024'), findsOneWidget);
      });
    });

    group('export action', () {
      testWidgets('tapping download icon shows coming-soon snackbar',
          (tester) async {
        // Arrange — needs a Scaffold so SnackBar can be displayed
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ExpenseGroupHeader(date: DateTime(2024, 4, 10), expenses: const []),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Act
        await tester.tap(find.byIcon(Icons.download_rounded));
        await tester.pump(); // let SnackBar start animating

        expect(find.textContaining('No expenses to export'), findsOneWidget);
      });
    });
  });
}
