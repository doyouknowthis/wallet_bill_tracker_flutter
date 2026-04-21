import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/features/chat/widgets/chat_input_bar.dart';

import '../helpers/test_helpers.dart';

void main() {
  late TextEditingController controller;
  late FocusNode focusNode;

  setUp(() {
    controller = TextEditingController();
    focusNode = FocusNode();
  });

  tearDown(() {
    controller.dispose();
    focusNode.dispose();
  });

  Widget buildBar({bool isLoading = false, VoidCallback? onSend}) {
    return ChatInputBar(
      controller: controller,
      focusNode: focusNode,
      isLoading: isLoading,
      onSend: onSend ?? () {},
    );
  }

  group('ChatInputBar', () {
    group('hint text', () {
      testWidgets('renders the expense description placeholder', (tester) async {
        // Arrange & Act
        await pumpWrapped(tester, buildBar());

        // Assert
        final field = tester.widget<TextField>(find.byType(TextField));
        expect(field.decoration?.hintText, equals('Describe your expense...'));
      });
    });

    group('enabled / disabled state', () {
      testWidgets('send button is enabled when not loading', (tester) async {
        // Arrange & Act
        await pumpWrapped(tester, buildBar(isLoading: false));

        // Assert
        final button = tester.widget<IconButton>(find.byType(IconButton));
        expect(button.onPressed, isNotNull);
      });

      testWidgets('send button is disabled when isLoading is true', (tester) async {
        // Arrange & Act
        await pumpWrapped(tester, buildBar(isLoading: true));

        // Assert
        final button = tester.widget<IconButton>(find.byType(IconButton));
        expect(button.onPressed, isNull);
      });

      testWidgets('text field is disabled when isLoading is true', (tester) async {
        // Arrange & Act
        await pumpWrapped(tester, buildBar(isLoading: true));

        // Assert
        final field = tester.widget<TextField>(find.byType(TextField));
        expect(field.enabled, isFalse);
      });

      testWidgets('text field is enabled when not loading', (tester) async {
        // Arrange & Act
        await pumpWrapped(tester, buildBar(isLoading: false));

        // Assert
        final field = tester.widget<TextField>(find.byType(TextField));
        expect(field.enabled, isNot(false));
      });
    });

    group('callbacks', () {
      testWidgets('tapping send button calls onSend', (tester) async {
        // Arrange
        var wasCalled = false;
        await pumpWrapped(tester, buildBar(onSend: () => wasCalled = true));

        // Act
        await tester.tap(find.byType(IconButton));
        await tester.pump();

        // Assert
        expect(wasCalled, isTrue);
      });

      testWidgets('text field has send keyboard action configured', (tester) async {
        // Arrange & Act
        await pumpWrapped(tester, buildBar());

        // Assert — verifies the onSubmitted → onSend wiring is intended
        final field = tester.widget<TextField>(find.byType(TextField));
        expect(field.textInputAction, equals(TextInputAction.send));
      });
    });
  });
}
