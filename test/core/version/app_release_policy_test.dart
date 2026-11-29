import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/version/app_release_policy.dart';

void main() {
  test('decodes required and recommended release decisions', () {
    final policy = AppReleasePolicy.fromJson({
      'minimum_supported_version': '1.4.0',
      'latest_version': '1.6.0',
      'update_required': true,
      'update_available': true,
      'update_url': 'https://store.example/app',
      'maintenance_enabled': false,
    });

    expect(policy.updateRequired, isTrue);
    expect(policy.updateAvailable, isTrue);
    expect(policy.updateUrl, 'https://store.example/app');
  });

  test(
    'policy lookup failures fail open and settle the startup gate',
    () async {
      final controller = AppReleasePolicyController(
        loadPolicy: () async => throw StateError('offline'),
      );

      await controller.check();

      expect(controller.isLoading, isFalse);
      expect(controller.policy, isNull);
      controller.dispose();
    },
  );
}
