import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/chat_provider.dart';
import 'chat_bubble.dart';
import 'chat_empty_state.dart';
import 'chat_input_bar.dart';
import 'typing_indicator.dart';
import 'confirmation_card.dart';

class ChatExpenseScreen extends ConsumerStatefulWidget {
  const ChatExpenseScreen({super.key});

  @override
  ConsumerState<ChatExpenseScreen> createState() => _ChatExpenseScreenState();
}

class _ChatExpenseScreenState extends ConsumerState<ChatExpenseScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatControllerProvider);
    final controller = ref.read(chatControllerProvider.notifier);

    ref.listen(chatControllerProvider, (prev, next) {
      if (prev?.messages.length != next.messages.length || prev?.isLoading != next.isLoading) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manual Entry'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            ref.read(chatControllerProvider.notifier).reset();
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: chatState.messages.isEmpty
                ? const ChatEmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: chatState.messages.length + (chatState.isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == chatState.messages.length) {
                        return const TypingIndicator();
                      }
                      return ChatBubble(message: chatState.messages[index]);
                    },
                  ),
          ),
          if (chatState.error != null) _ErrorBanner(error: chatState.error!),
          if (chatState.extractedExpense != null)
            ConfirmationCard(
              expense: chatState.extractedExpense!,
              onSave: () => controller.saveExpense(context),
            ),
          ChatInputBar(
            controller: _controller,
            focusNode: _focusNode,
            isLoading: chatState.isLoading,
            onSend: () {
              final text = _controller.text;
              if (text.trim().isEmpty) return;
              _controller.clear();
              controller.sendMessage(text);
              _scrollToBottom();
            },
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String error;
  const _ErrorBanner({required this.error});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: theme.colorScheme.errorContainer,
      child: Text(
        'Error: $error',
        style: TextStyle(color: theme.colorScheme.onErrorContainer, fontSize: 13),
      ),
    );
  }
}
