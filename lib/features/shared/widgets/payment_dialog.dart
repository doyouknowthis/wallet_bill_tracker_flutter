import 'package:flutter/material.dart';

Future<String?> showMandatoryPaymentDialog(BuildContext context) async {
  final controller = TextEditingController();
  const options = ['7355', '0102', '1033'];
  
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Payment Method Required'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Please select or enter the payment method used.'),
                  const SizedBox(height: 20),
                  DropdownMenu<String>(
                    controller: controller,
                    width: MediaQuery.of(context).size.width * 0.7, // Adjust width to fit dialog
                    label: const Text('Payment Method'),
                    hintText: 'Select or type...',
                    requestFocusOnTap: true,
                    enableFilter: true,
                    onSelected: (String? value) {
                      setState(() {
                        if (value != null) {
                          controller.text = value;
                        }
                      });
                    },
                    dropdownMenuEntries: options.map((option) {
                      return DropdownMenuEntry<String>(
                        value: option,
                        label: option,
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, _) {
                    return FilledButton(
                      onPressed: value.text.trim().isEmpty 
                        ? null 
                        : () => Navigator.pop(context, value.text.trim()),
                      child: const Text('Submit'),
                    );
                  }
                ),
              ],
            );
          },
        ),
      );
    },
  );
}
