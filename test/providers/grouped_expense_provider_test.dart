import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/database/app_database.dart';
import 'package:wallet_bill_tracker/providers/database_provider.dart';
import 'package:wallet_bill_tracker/providers/expense_provider.dart';
import 'package:wallet_bill_tracker/providers/grouped_expense_provider.dart';

/// Builds a [ProviderContainer] backed by an in-memory Drift database.
ProviderContainer buildContainer() {
  // Suppress Drift's debug warning about multiple DB instances — expected in
  // tests where setUp creates a fresh database per test case.
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final db = AppDatabase.forTesting(
    NativeDatabase.memory(
      setup: (db) => db.execute('PRAGMA foreign_keys = ON'),
    ),
  );
  return ProviderContainer(
    overrides: [databaseProvider.overrideWithValue(db)],
  );
}

/// Inserts an [Expense] directly via the database using the [ExpenseService].
Future<void> insertExpense(
  ProviderContainer container, {
  String? storeName,
  double totalAmount = 10.0,
  DateTime? purchaseDate,
  DateTime? createdAt,
}) async {
  final db = container.read(databaseProvider);
  await db.into(db.expenses).insert(
        ExpensesCompanion.insert(
          storeName: drift.Value(storeName),
          totalAmount: drift.Value(totalAmount),
          discount: const drift.Value(0.0),
          paymentMethod: const drift.Value(null),
          purchaseDate: drift.Value(purchaseDate),
          createdAt: drift.Value(createdAt),
          currency: const drift.Value('PEN'),
        ),
      );
}

void main() {
  late ProviderContainer container;

  setUp(() => container = buildContainer());
  tearDown(() => container.dispose());

  group('groupedExpensesProvider', () {
    test('returns an empty map when there are no expenses', () async {
      // Arrange — no expenses inserted

      // Act
      await container.read(expenseListProvider.future);
      final grouped = container.read(groupedExpensesProvider);

      // Assert
      expect(grouped.value, isEmpty);
    });

    test('groups expenses with the same purchase date under one key', () async {
      // Arrange
      final day = DateTime(2024, 5, 10);
      await insertExpense(container, storeName: 'Shop A', purchaseDate: DateTime(2024, 5, 10, 9, 0));
      await insertExpense(container, storeName: 'Shop B', purchaseDate: DateTime(2024, 5, 10, 15, 0));

      // Act
      await container.read(expenseListProvider.future);
      final grouped = container.read(groupedExpensesProvider);

      // Assert
      final map = grouped.value!;
      expect(map, hasLength(1));
      expect(map[day], hasLength(2));
    });

    test('creates separate keys for expenses on different dates', () async {
      // Arrange
      await insertExpense(container, purchaseDate: DateTime(2024, 5, 10));
      await insertExpense(container, purchaseDate: DateTime(2024, 5, 11));

      // Act
      await container.read(expenseListProvider.future);
      final grouped = container.read(groupedExpensesProvider);

      // Assert
      expect(grouped.value!, hasLength(2));
    });

    test('keys are sorted newest-first', () async {
      // Arrange
      await insertExpense(container, purchaseDate: DateTime(2024, 5, 1));
      await insertExpense(container, purchaseDate: DateTime(2024, 5, 3));
      await insertExpense(container, purchaseDate: DateTime(2024, 5, 2));

      // Act
      await container.read(expenseListProvider.future);
      final grouped = container.read(groupedExpensesProvider);

      // Assert
      final keys = grouped.value!.keys.toList();
      expect(keys[0], equals(DateTime(2024, 5, 3)));
      expect(keys[1], equals(DateTime(2024, 5, 2)));
      expect(keys[2], equals(DateTime(2024, 5, 1)));
    });

    test('expenses within a day are sorted newest-first by purchaseDate', () async {
      // Arrange — same calendar day, different hours
      await insertExpense(container, storeName: 'Morning', purchaseDate: DateTime(2024, 5, 10, 8, 0));
      await insertExpense(container, storeName: 'Evening', purchaseDate: DateTime(2024, 5, 10, 18, 0));

      // Act
      await container.read(expenseListProvider.future);
      final grouped = container.read(groupedExpensesProvider);

      // Assert
      final day = DateTime(2024, 5, 10);
      final items = grouped.value![day]!;
      expect(items.first.storeName, equals('Evening'));
      expect(items.last.storeName, equals('Morning'));
    });

    test('falls back to createdAt when purchaseDate is null', () async {
      // Arrange
      await insertExpense(
        container,
        storeName: 'No Date Shop',
        purchaseDate: null,
        createdAt: DateTime(2024, 6, 20),
      );

      // Act
      await container.read(expenseListProvider.future);
      final grouped = container.read(groupedExpensesProvider);

      // Assert — should be grouped under 2024-06-20
      final key = DateTime(2024, 6, 20);
      expect(grouped.value!.containsKey(key), isTrue);
    });
  });
}
