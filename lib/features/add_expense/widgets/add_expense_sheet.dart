import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ConsumerWidget, WidgetRef;
import 'package:image_picker/image_picker.dart';

import '../../chat/widgets/chat_expense_screen.dart';
import '../controllers/add_expense_controller.dart';
import 'add_expense_action_card.dart';

class AddExpenseSheet extends ConsumerWidget {
  const AddExpenseSheet({super.key});

  bool _isWebDesktop(BuildContext context) {
    if (!kIsWeb) return false;
    final width = MediaQuery.of(context).size.width;
    return width >= 600;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isWebDesktop = _isWebDesktop(context);
    final isLoading = ref.watch(addExpenseControllerProvider);

    return Container(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 32),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: isLoading ? 0.3 : 1.0,
              child: IgnorePointer(
                ignoring: isLoading,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Header(onClose: () => Navigator.pop(context)),
                    const SizedBox(height: 24),
                    if (!isWebDesktop) ...[
                      AddExpenseActionCard(
                        icon: Icons.camera_alt_rounded,
                        title: 'Scan Receipt',
                        subtitle: 'Use camera to extract data via AI',
                        onTap: () => ref
                            .read(addExpenseControllerProvider.notifier)
                            .pickImage(context, ImageSource.camera),
                      ),
                      const SizedBox(height: 12),
                    ],
                    AddExpenseActionCard(
                      icon: Icons.photo_library_rounded,
                      title: 'Upload Receipt',
                      subtitle: 'Choose from your device gallery',
                      onTap: () => ref
                          .read(addExpenseControllerProvider.notifier)
                          .pickImage(context, ImageSource.gallery),
                    ),
                    const SizedBox(height: 12),
                    AddExpenseActionCard(
                      icon: Icons.keyboard_rounded,
                      title: 'Manual Entry',
                      subtitle: 'Tell the AI about your expense',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ChatExpenseScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (isLoading) const _LoadingIndicator(),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onClose;
  const _Header({required this.onClose});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Add Expense',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        IconButton(
          onPressed: onClose,
          icon: const Icon(Icons.close_rounded),
          style: IconButton.styleFrom(
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        )
      ],
    );
  }
}

class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(
          'Analyzing Receipt...',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.primary,
          ),
        )
      ],
    );
  }
}
