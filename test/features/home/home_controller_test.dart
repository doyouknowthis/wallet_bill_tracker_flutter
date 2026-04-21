import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_bill_tracker/features/home/controllers/home_controller.dart';
import 'package:wallet_bill_tracker/providers/day_limit_provider.dart';

void main() {
  group('HomeController', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() => container.dispose());

    group('loadMore', () {
      test('increments dayLimitProvider by 7', () {
        // Arrange
        final initialLimit = container.read(dayLimitProvider);
        expect(initialLimit, equals(7)); // sanity

        // Act
        container.read(homeControllerProvider.notifier).loadMore();

        // Assert
        expect(container.read(dayLimitProvider), equals(14));
      });

      test('calling loadMore twice increments by 14 total', () {
        // Arrange — start at 7

        // Act
        container.read(homeControllerProvider.notifier).loadMore();
        container.read(homeControllerProvider.notifier).loadMore();

        // Assert
        expect(container.read(dayLimitProvider), equals(21));
      });
    });
  });
}
