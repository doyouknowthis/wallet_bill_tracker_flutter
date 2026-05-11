import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../database/app_database.dart';

import '../controllers/edit_expense_controller.dart';

class EditExpenseSheet extends ConsumerStatefulWidget {
  final Expense expense;
  final List<ExpenseItem> items;

  const EditExpenseSheet({
    super.key,
    required this.expense,
    required this.items,
  });

  @override
  ConsumerState<EditExpenseSheet> createState() => _EditExpenseSheetState();
}

class _EditExpenseSheetState extends ConsumerState<EditExpenseSheet> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final params = EditExpenseParams(expense: widget.expense, items: widget.items);
    final state = ref.watch(editExpenseControllerProvider(params));
    final controller = ref.read(editExpenseControllerProvider(params).notifier);
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: bottomInset > 0 ? bottomInset + 16 : 32,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Edit Expense',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    ),
                  )
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    TextFormField(
                      controller: controller.storeNameController,
                      decoration: const InputDecoration(
                        labelText: 'Store Name',
                        prefixIcon: Icon(Icons.storefront_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: controller.totalAmountController,
                            readOnly: true,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              labelText: 'Total Amount',
                              prefixIcon: const Icon(Icons.attach_money_rounded),
                              filled: true,
                              fillColor: theme.colorScheme.surfaceContainerHighest.withAlpha(100),
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) return 'Required';
                              if (double.tryParse(val) == null) return 'Invalid amount';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: state.purchaseDate ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now().add(const Duration(days: 1)),
                              );
                              if (picked != null) {
                                controller.setPurchaseDate(picked);
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Purchase Date',
                                prefixIcon: Icon(Icons.calendar_today_rounded),
                              ),
                              child: Text(
                                state.purchaseDate != null
                                    ? DateFormat.yMMMd().format(state.purchaseDate!)
                                    : 'Select Date',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownMenu<String>(
                      controller: controller.paymentMethodController,
                      expandedInsets: EdgeInsets.zero,
                      label: const Text('Payment Method'),
                      hintText: 'Select or type...',
                      requestFocusOnTap: true,
                      enableFilter: true,
                      leadingIcon: const Icon(Icons.credit_card_rounded),
                      dropdownMenuEntries: const [
                        DropdownMenuEntry(value: '7355', label: '7355'),
                        DropdownMenuEntry(value: '0102', label: '0102'),
                        DropdownMenuEntry(value: '1033', label: '1033'),
                      ],
                      onSelected: (String? value) {
                        if (value != null) {
                          controller.paymentMethodController.text = value;
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Items',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ...controller.editingItems.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextFormField(
                                  controller: item.nameCtl,
                                  decoration: InputDecoration(labelText: 'Item ${index + 1} Name'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 1,
                                child: TextFormField(
                                  controller: item.priceCtl,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: const InputDecoration(labelText: 'Price'),
                                ),
                              ),
                              if (controller.editingItems.length > 1)
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                  onPressed: () => controller.removeItem(index),
                                )
                              else
                                const SizedBox(width: 48),
                            ],
                          ),
                          TextFormField(
                            controller: item.labelCtl,
                            decoration: const InputDecoration(
                              labelText: 'Label (Optional)',
                              prefixIcon: Icon(Icons.label_outline_rounded),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      );
                    }),
                    TextButton.icon(
                      onPressed: () => controller.addItem(),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add Item'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: state.isSaving ? null : () => controller.save(context, _formKey),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: state.isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text(
                        'Save Changes',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
