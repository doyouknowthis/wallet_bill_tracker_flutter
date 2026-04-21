import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/features/add_expense/controllers/add_expense_controller.dart';
import 'package:wallet_bill_tracker/features/add_expense/widgets/add_expense_sheet.dart';

import '../helpers/test_helpers.dart';

// ── fake notifiers ────────────────────────────────────────────────────────────

class _IdleController extends AddExpenseController {
  @override
  bool build() => false;
}

class _LoadingController extends AddExpenseController {
  @override
  bool build() => true;
}

// ── tests ─────────────────────────────────────────────────────────────────────

void main() {
  group('AddExpenseSheet', () {
    group('idle state (isLoading = false)', () {
      testWidgets('renders Add Expense title', (tester) async {
        // Arrange & Act
        await pumpWrapped(
          tester,
          const AddExpenseSheet(),
          overrides: [
            addExpenseControllerProvider.overrideWith(_IdleController.new),
          ],
        );

        // Assert
        expect(find.text('Add Expense'), findsOneWidget);
      });

      testWidgets('renders Scan Receipt Upload Receipt and Manual Entry cards',
          (tester) async {
        // Arrange & Act
        await pumpWrapped(
          tester,
          const AddExpenseSheet(),
          overrides: [
            addExpenseControllerProvider.overrideWith(_IdleController.new),
          ],
        );

        // Assert
        expect(find.text('Scan Receipt'), findsOneWidget);
        expect(find.text('Upload Receipt'), findsOneWidget);
        expect(find.text('Manual Entry'), findsOneWidget);
      });

      testWidgets('renders close button', (tester) async {
        // Arrange & Act
        await pumpWrapped(
          tester,
          const AddExpenseSheet(),
          overrides: [
            addExpenseControllerProvider.overrideWith(_IdleController.new),
          ],
        );

        // Assert
        expect(find.byIcon(Icons.close_rounded), findsOneWidget);
      });

      testWidgets('does not show loading indicator when idle', (tester) async {
        // Arrange & Act
        await pumpWrapped(
          tester,
          const AddExpenseSheet(),
          overrides: [
            addExpenseControllerProvider.overrideWith(_IdleController.new),
          ],
        );

        // Assert
        expect(find.byType(CircularProgressIndicator), findsNothing);
      });
    });

    group('loading state (isLoading = true)', () {
      testWidgets('shows CircularProgressIndicator when analyzing receipt',
          (tester) async {
        // Arrange & Act
        await pumpWrapped(
          tester,
          const AddExpenseSheet(),
          overrides: [
            addExpenseControllerProvider.overrideWith(_LoadingController.new),
          ],
          settle: false,
        );

        // Assert
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      });

      testWidgets('shows Analyzing Receipt text when loading', (tester) async {
        // Arrange & Act
        await pumpWrapped(
          tester,
          const AddExpenseSheet(),
          overrides: [
            addExpenseControllerProvider.overrideWith(_LoadingController.new),
          ],
          settle: false,
        );

        // Assert
        expect(find.text('Analyzing Receipt...'), findsOneWidget);
      });
    });
  });
}
