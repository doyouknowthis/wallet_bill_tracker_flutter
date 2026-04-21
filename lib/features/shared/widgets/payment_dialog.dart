import 'package:flutter/material.dart';

Future<String?> showMandatoryPaymentDialog(BuildContext context) async {
  final controller = TextEditingController();
  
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
                children: [
                  const Text('Please enter the payment method used (e.g., card digits or name).'),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    onChanged: (val) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Payment Method',
                      hintText: 'e.g. 1234',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                FilledButton(
                  onPressed: controller.text.trim().isEmpty 
                    ? null 
                    : () => Navigator.pop(context, controller.text.trim()),
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}
