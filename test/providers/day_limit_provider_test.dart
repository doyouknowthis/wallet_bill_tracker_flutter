import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/providers/day_limit_provider.dart';

void main() {
  group('dayLimitProvider', () {
    test('initial value is 7', () {
      // Arrange
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Act
      final value = container.read(dayLimitProvider);

      // Assert
      expect(value, equals(7));
    });

    test('updating via notifier changes value to new amount', () {
      // Arrange
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Act
      container.read(dayLimitProvider.notifier).update((state) => state + 7);

      // Assert
      expect(container.read(dayLimitProvider), equals(14));
    });

    test('multiple increments accumulate correctly', () {
      // Arrange
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Act
      container.read(dayLimitProvider.notifier).update((state) => state + 7);
      container.read(dayLimitProvider.notifier).update((state) => state + 7);

      // Assert
      expect(container.read(dayLimitProvider), equals(21));
    });
  });
}
