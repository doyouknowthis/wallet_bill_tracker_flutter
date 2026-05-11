import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../database/app_database.dart';
import '../../../providers/expense_provider.dart';

class ItemEditData {
  final TextEditingController nameCtl;
  final TextEditingController priceCtl;
  final TextEditingController labelCtl;

  ItemEditData({
    required this.nameCtl,
    required this.priceCtl,
    required this.labelCtl,
  });

  void dispose() {
    nameCtl.dispose();
    priceCtl.dispose();
    labelCtl.dispose();
  }
}

class EditExpenseState {
  final DateTime? purchaseDate;
  final bool isSaving;
  final int itemsCount; // Used to trigger list rebuilds

  EditExpenseState({
    this.purchaseDate,
    this.isSaving = false,
    this.itemsCount = 0,
  });

  EditExpenseState copyWith({
    DateTime? purchaseDate,
    bool? isSaving,
    int? itemsCount,
  }) {
    return EditExpenseState(
      purchaseDate: purchaseDate ?? this.purchaseDate,
      isSaving: isSaving ?? this.isSaving,
      itemsCount: itemsCount ?? this.itemsCount,
    );
  }
}

class EditExpenseParams {
  final Expense expense;
  final List<ExpenseItem> items;

  EditExpenseParams({required this.expense, required this.items});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EditExpenseParams &&
          runtimeType == other.runtimeType &&
          expense.id == other.expense.id;

  @override
  int get hashCode => expense.id.hashCode;
}

class EditExpenseController
    extends AutoDisposeFamilyNotifier<EditExpenseState, EditExpenseParams> {
  late TextEditingController storeNameController;
  late TextEditingController totalAmountController;
  late TextEditingController discountController;
  late TextEditingController paymentMethodController;
  final List<ItemEditData> editingItems = [];

  @override
  EditExpenseState build(EditExpenseParams arg) {
    storeNameController = TextEditingController(text: arg.expense.storeName ?? '');
    totalAmountController =
        TextEditingController(text: arg.expense.totalAmount.toString());
    discountController = TextEditingController(text: arg.expense.discount.toString());
    paymentMethodController =
        TextEditingController(text: arg.expense.paymentMethod ?? '');

    for (var item in arg.items) {
      final nameCtl = TextEditingController(text: item.name ?? '');
      final priceCtl = TextEditingController(text: item.price?.toString() ?? '0.0');
      final labelCtl = TextEditingController(text: item.label ?? '');
      priceCtl.addListener(_calculateTotal);
      editingItems.add(ItemEditData(
        nameCtl: nameCtl,
        priceCtl: priceCtl,
        labelCtl: labelCtl,
      ));
    }

    ref.onDispose(() {
      storeNameController.dispose();
      totalAmountController.dispose();
      discountController.dispose();
      paymentMethodController.dispose();
      for (var item in editingItems) {
        item.dispose();
      }
    });

    return EditExpenseState(
      purchaseDate: arg.expense.purchaseDate ?? arg.expense.createdAt,
      itemsCount: editingItems.length,
    );
  }

  void _calculateTotal() {
    double sum = 0.0;
    for (var item in editingItems) {
      sum += double.tryParse(item.priceCtl.text.trim()) ?? 0.0;
    }
    totalAmountController.text = sum.toStringAsFixed(2);
  }

  void setPurchaseDate(DateTime date) {
    state = state.copyWith(purchaseDate: date);
  }

  void addItem() {
    final nameCtl = TextEditingController();
    final priceCtl = TextEditingController(text: '0.0');
    final labelCtl = TextEditingController();
    priceCtl.addListener(_calculateTotal);
    editingItems.add(ItemEditData(
      nameCtl: nameCtl,
      priceCtl: priceCtl,
      labelCtl: labelCtl,
    ));
    state = state.copyWith(itemsCount: editingItems.length);
  }

  void removeItem(int index) {
    editingItems.removeAt(index).dispose();
    _calculateTotal();
    state = state.copyWith(itemsCount: editingItems.length);
  }

  Future<void> save(BuildContext context, GlobalKey<FormState> formKey) async {
    if (!formKey.currentState!.validate()) return;

    if (editingItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one expense item is required.')),
      );
      return;
    }

    state = state.copyWith(isSaving: true);

    try {
      final totalAmount = double.tryParse(totalAmountController.text.trim()) ?? 0.0;
      final discount = double.tryParse(discountController.text.trim()) ?? 0.0;
      final storeName =
          storeNameController.text.trim().isEmpty ? null : storeNameController.text.trim();
      final paymentMethod = paymentMethodController.text.trim().isEmpty
          ? null
          : paymentMethodController.text.trim();

      final itemPayloads = editingItems.map((e) {
        final price = double.tryParse(e.priceCtl.text.trim()) ?? 0.0;
        final name = e.nameCtl.text.trim();
        final label = e.labelCtl.text.trim();
        return ExpenseItemPayload(
          name: name,
          price: price,
          label: label.isEmpty ? null : label,
        );
      }).toList();

      await ref.read(expenseServiceProvider).updateExpense(
            id: arg.expense.id,
            storeName: storeName,
            totalAmount: totalAmount,
            discount: discount,
            paymentMethod: paymentMethod,
            purchaseDate: state.purchaseDate,
            currency: arg.expense.currency,
            items: itemPayloads,
          );

      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Expense updated successfully!')),
        );
      }
    } finally {
      state = state.copyWith(isSaving: false);
    }
  }
}

final editExpenseControllerProvider = NotifierProvider.autoDispose
    .family<EditExpenseController, EditExpenseState, EditExpenseParams>(
        EditExpenseController.new);
