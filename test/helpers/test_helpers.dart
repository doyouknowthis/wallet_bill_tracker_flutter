import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/database/app_database.dart';

/// Returns an in-memory [AppDatabase] with SQLite foreign-key enforcement.
/// Also suppresses Drift's multiple-instance warning, which is expected
/// when each test case creates and disposes its own database.
AppDatabase buildInMemoryDatabase() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase.forTesting(
    NativeDatabase.memory(
      setup: (db) => db.execute('PRAGMA foreign_keys = ON'),
    ),
  );
}

/// Pumps [widget] wrapped in [ProviderScope] → [MaterialApp] → [Scaffold].
///
/// Pass [overrides] to inject fakes, in-memory databases, or stub states.
/// Calls [pumpAndSettle] after building so async providers can resolve.
Future<void> pumpWrapped(
  WidgetTester tester,
  Widget widget, {
  List<Override> overrides = const [],
  bool settle = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(home: Scaffold(body: widget)),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

/// Builds a minimal [Expense] data object for use in widget tests.
Expense makeExpense({
  int id = 1,
  String? storeName = 'Test Shop',
  double totalAmount = 25.0,
  double discount = 0.0,
  String? paymentMethod,
  DateTime? purchaseDate,
  DateTime? createdAt,
  String currency = 'PEN',
}) {
  return Expense(
    id: id,
    storeName: storeName,
    totalAmount: totalAmount,
    discount: discount,
    paymentMethod: paymentMethod,
    purchaseDate: purchaseDate,
    createdAt: createdAt ?? DateTime(2024, 1, 15),
    currency: currency,
  );
}
