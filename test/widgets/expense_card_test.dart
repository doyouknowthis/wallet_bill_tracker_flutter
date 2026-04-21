import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/database/app_database.dart';
import 'package:wallet_bill_tracker/features/expenses/widgets/expense_card.dart';
import 'package:wallet_bill_tracker/providers/database_provider.dart';

import '../helpers/test_helpers.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = buildInMemoryDatabase());
  tearDown(() async => db.close());

  List<Override> dbOverrides() => [databaseProvider.overrideWithValue(db)];

  group('ExpenseCard', () {
    group('content rendering', () {
      testWidgets('renders store name', (tester) async {
        // Arrange
        final expense = makeExpense(storeName: 'Corner Bakery');

        // Act
        await pumpWrapped(
          tester,
          ExpenseCard(expense: expense),
          overrides: dbOverrides(),
        );

        // Assert
        expect(find.text('Corner Bakery'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 50));
      });

      testWidgets('renders amount with currency', (tester) async {
        // Arrange
        final expense = makeExpense(totalAmount: 42.50, currency: 'USD');

        // Act
        await pumpWrapped(
          tester,
          ExpenseCard(expense: expense),
          overrides: dbOverrides(),
        );

        // Assert
        expect(find.textContaining('42.50'), findsOneWidget);
        expect(find.textContaining('USD'), findsAtLeastNWidgets(1));

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 50));
      });

      testWidgets('renders payment method masked to last 4 digits',
          (tester) async {
        // Arrange
        final expense = makeExpense(paymentMethod: '****5678');

        // Act
        await pumpWrapped(
          tester,
          ExpenseCard(expense: expense),
          overrides: dbOverrides(),
        );

        // Assert — masked display: ***5678
        expect(find.textContaining('5678'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 50));
      });

      testWidgets('shows discount text when discount is greater than zero',
          (tester) async {
        // Arrange
        final expense = makeExpense(discount: 5.0, currency: 'PEN');

        // Act
        await pumpWrapped(
          tester,
          ExpenseCard(expense: expense),
          overrides: dbOverrides(),
        );

        // Assert
        expect(find.textContaining('-PEN'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 50));
      });

      testWidgets('hides discount text when discount is zero', (tester) async {
        // Arrange
        final expense = makeExpense(discount: 0.0, currency: 'PEN');

        // Act
        await pumpWrapped(
          tester,
          ExpenseCard(expense: expense),
          overrides: dbOverrides(),
        );

        // Assert
        expect(find.textContaining('-PEN'), findsNothing);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 50));
      });
    });

    group('expansion', () {
      testWidgets('tapping header expands to show items section',
          (tester) async {
        // Arrange
        final expense = makeExpense(storeName: 'Test Shop');
        await pumpWrapped(
          tester,
          ExpenseCard(expense: expense),
          overrides: dbOverrides(),
        );

        // Act — tap the store name to trigger the InkWell's onTap
        await tester.tap(find.text('Test Shop'));
        await tester.pumpAndSettle();

        // Assert — AnimatedCrossFade should be in showSecond state
        final crossFade =
            tester.widget<AnimatedCrossFade>(find.byType(AnimatedCrossFade));
        expect(crossFade.crossFadeState, CrossFadeState.showSecond);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 50));
      });

      testWidgets('tapping header again collapses the items section',
          (tester) async {
        // Arrange
        final expense = makeExpense(storeName: 'Test Shop');
        await pumpWrapped(
          tester,
          ExpenseCard(expense: expense),
          overrides: dbOverrides(),
        );

        // Act — expand then collapse
        await tester.tap(find.text('Test Shop'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Test Shop'));
        await tester.pumpAndSettle();

        // Assert — AnimatedCrossFade should be in showFirst state
        final crossFade =
            tester.widget<AnimatedCrossFade>(find.byType(AnimatedCrossFade));
        expect(crossFade.crossFadeState, CrossFadeState.showFirst);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 50));
      });
    });

    group('popup menu', () {
      testWidgets('shows Edit and Delete options in popup menu', (tester) async {
        // Arrange
        final expense = makeExpense();
        await pumpWrapped(
          tester,
          ExpenseCard(expense: expense),
          overrides: dbOverrides(),
        );

        // Act
        await tester.tap(find.byIcon(Icons.more_vert_rounded));
        await tester.pumpAndSettle();

        // Assert
        expect(find.text('Edit'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 50));
      });
    });
  });
}
