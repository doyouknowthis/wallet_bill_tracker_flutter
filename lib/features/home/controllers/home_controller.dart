import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/day_limit_provider.dart';
import '../../add_expense/widgets/add_expense_sheet.dart';

class HomeController extends Notifier<void> {
  @override
  void build() {}

  void loadMore() {
    ref.read(dayLimitProvider.notifier).update((state) => state + 7);
  }

  void openAddExpenseSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddExpenseSheet(),
    );
  }
}

final homeControllerProvider =
    NotifierProvider<HomeController, void>(HomeController.new);
