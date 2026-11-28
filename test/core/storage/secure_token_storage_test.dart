import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/storage/secure_token_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Map<String, String> values;

  setUp(() {
    values = {};
    messenger.setMockMethodCallHandler(channel, (call) async {
      final arguments = call.arguments as Map;
      final key = arguments['key'] as String?;
      switch (call.method) {
        case 'read':
          return values[key];
        case 'write':
          values[key!] = arguments['value'] as String;
          return null;
        case 'delete':
          values.remove(key);
          return null;
        default:
          throw MissingPluginException('Unexpected storage operation');
      }
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('writes, reads, and removes only the access token', () async {
    final storage = SecureTokenStorage();

    await storage.writeToken('issued-access-token');
    expect(values, {SecureTokenStorage.accessTokenKey: 'issued-access-token'});
    expect(await storage.readToken(), 'issued-access-token');

    await storage.deleteToken();
    expect(await storage.readToken(), isNull);
    expect(values, isEmpty);
  });

  test('rejects empty token values', () {
    final storage = SecureTokenStorage();

    expect(() => storage.writeToken('  '), throwsArgumentError);
    expect(values, isEmpty);
  });
}
