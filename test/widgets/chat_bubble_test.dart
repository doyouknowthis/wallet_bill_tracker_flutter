import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/features/chat/widgets/chat_bubble.dart';
import 'package:wallet_bill_tracker/models/chat_message.dart';

import '../helpers/test_helpers.dart';

void main() {
  group('ChatBubble', () {
    group('alignment', () {
      testWidgets('user bubble aligns to the right', (tester) async {
        // Arrange
        final msg = ChatMessage(role: 'user', text: 'Hello!');

        // Act
        await pumpWrapped(tester, ChatBubble(message: msg));

        // Assert
        final align = tester.widget<Align>(find.byType(Align));
        expect(align.alignment, equals(Alignment.centerRight));
      });

      testWidgets('assistant bubble aligns to the left', (tester) async {
        // Arrange
        final msg = ChatMessage(role: 'assistant', text: 'Hi there!');

        // Act
        await pumpWrapped(tester, ChatBubble(message: msg));

        // Assert
        final align = tester.widget<Align>(find.byType(Align));
        expect(align.alignment, equals(Alignment.centerLeft));
      });
    });

    group('content', () {
      testWidgets('renders the message text', (tester) async {
        // Arrange
        final msg = ChatMessage(role: 'user', text: 'Check this receipt');

        // Act
        await pumpWrapped(tester, ChatBubble(message: msg));

        // Assert
        expect(find.text('Check this receipt'), findsOneWidget);
      });

      testWidgets('assistant bubble shows AI avatar icon', (tester) async {
        // Arrange
        final msg = ChatMessage(role: 'assistant', text: 'Got it!');

        // Act
        await pumpWrapped(tester, ChatBubble(message: msg));

        // Assert
        expect(find.byIcon(Icons.smart_toy_rounded), findsOneWidget);
      });

      testWidgets('user bubble does not show AI avatar icon', (tester) async {
        // Arrange
        final msg = ChatMessage(role: 'user', text: 'Hello');

        // Act
        await pumpWrapped(tester, ChatBubble(message: msg));

        // Assert
        expect(find.byIcon(Icons.smart_toy_rounded), findsNothing);
      });
    });
  });
}
