import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../services/ai_service.dart';
import '../../../providers/expense_provider.dart';
import '../../shared/widgets/payment_dialog.dart';

class AddExpenseController extends AutoDisposeNotifier<bool> {
  @override
  bool build() => false;

  Future<void> pickImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 50,
      maxWidth: 1080,
    );

    if (pickedFile == null) return;

    state = true;

    try {
      final aiService = ref.read(aiServiceProvider);
      final expense = await aiService.extractExpenseFromImage(pickedFile);

      if (expense == null) {
        state = false;
        return;
      }

      DateTime purchaseDate = expense.purchaseDate ?? DateTime.now();

      // If no date was extracted, prompt once.
      if (expense.purchaseDate == null && context.mounted) {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime.now().add(const Duration(days: 1)),
          helpText: 'Select purchase date',
        );
        if (picked != null) purchaseDate = picked;
      }

      String? paymentMethod = expense.paymentMethod;
      if ((paymentMethod == null || paymentMethod.isEmpty) && context.mounted) {
        paymentMethod = await showMandatoryPaymentDialog(context);
      }
      
      if (paymentMethod == null || paymentMethod.isEmpty) {
        state = false;
        return;
      }

      await ref.read(expenseServiceProvider).addExpense(
            storeName: expense.storeName,
            totalAmount: expense.totalAmount,
            discount: expense.discount,
            paymentMethod: paymentMethod,
            purchaseDate: purchaseDate,
            currency: expense.currency,
            items: expense.items
                    ?.map((item) => ExpenseItemPayload(
                          code: item.code,
                          name: item.name,
                          price: item.price,
                        ))
                    .toList() ??
                [],
          );

      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Expense logged from ${expense.storeName ?? "Receipt"}!"),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Extraction failed. Check .env API Key.'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      state = false;
    }
  }
}

final addExpenseControllerProvider =
    NotifierProvider.autoDispose<AddExpenseController, bool>(AddExpenseController.new);
