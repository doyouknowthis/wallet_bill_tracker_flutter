import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/features/chat/widgets/typing_indicator.dart';


void main() {
  group('TypingIndicator', () {
    testWidgets('renders AI avatar and three animated dots', (tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: TypingIndicator()),
        ),
      );
      // Use pump() instead of pumpAndSettle() — animation runs indefinitely
      await tester.pump();

      // Assert — one avatar icon, three Opacity wrappers (one per dot)
      expect(find.byIcon(Icons.smart_toy_rounded), findsOneWidget);
      expect(find.byType(Opacity), findsNWidgets(3));
    });

    testWidgets('disposes animation controller without errors', (tester) async {
      // Arrange
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: TypingIndicator()),
        ),
      );
      await tester.pump();

      // Act — replacing the widget tree triggers dispose()
      await tester.pumpWidget(const SizedBox.shrink());

      // Assert — no exception means AnimationController was disposed correctly
    });
  });
}
