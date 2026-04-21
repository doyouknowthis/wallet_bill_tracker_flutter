import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/features/chat/widgets/chat_empty_state.dart';

import '../helpers/test_helpers.dart';

void main() {
  group('ChatEmptyState', () {
    testWidgets('renders Describe your expense title', (tester) async {
      // Arrange & Act
      await pumpWrapped(tester, const ChatEmptyState());

      // Assert
      expect(find.text('Describe your expense'), findsOneWidget);
    });

    testWidgets('renders hint example sentence with Plaza Vea', (tester) async {
      // Arrange & Act
      await pumpWrapped(tester, const ChatEmptyState());

      // Assert
      expect(find.textContaining('Plaza Vea'), findsOneWidget);
    });

    testWidgets('renders chat bubble outline icon', (tester) async {
      // Arrange & Act
      await pumpWrapped(tester, const ChatEmptyState());

      // Assert
      expect(find.byIcon(Icons.chat_bubble_outline_rounded), findsOneWidget);
    });
  });
}
