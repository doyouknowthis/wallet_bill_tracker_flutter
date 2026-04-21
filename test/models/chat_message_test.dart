import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/models/chat_message.dart';

void main() {
  group('ChatMessage', () {
    group('isUser getter', () {
      test('returns true when role is user', () {
        // Arrange
        final message = ChatMessage(role: 'user', text: 'hello');

        // Act & Assert
        expect(message.isUser, isTrue);
      });

      test('returns false when role is assistant', () {
        // Arrange
        final message = ChatMessage(role: 'assistant', text: 'hello');

        // Act & Assert
        expect(message.isUser, isFalse);
      });

      test('returns false for any other role value', () {
        // Arrange
        final message = ChatMessage(role: 'system', text: 'hello');

        // Act & Assert
        expect(message.isUser, isFalse);
      });
    });

    group('timestamp', () {
      test('defaults to approximately now when not provided', () {
        // Arrange
        final before = DateTime.now();

        // Act
        final message = ChatMessage(role: 'user', text: 'hello');
        final after = DateTime.now();

        // Assert
        expect(
          message.timestamp.isAfter(before.subtract(const Duration(seconds: 1))),
          isTrue,
        );
        expect(message.timestamp.isBefore(after.add(const Duration(seconds: 1))), isTrue);
      });

      test('uses provided timestamp value', () {
        // Arrange
        final fixedTime = DateTime(2024, 6, 15, 10, 30);

        // Act
        final message = ChatMessage(role: 'user', text: 'hello', timestamp: fixedTime);

        // Assert
        expect(message.timestamp, equals(fixedTime));
      });
    });

    group('constructor', () {
      test('stores role and text correctly', () {
        // Arrange & Act
        final message = ChatMessage(role: 'assistant', text: 'How can I help?');

        // Assert
        expect(message.role, equals('assistant'));
        expect(message.text, equals('How can I help?'));
      });
    });
  });
}
