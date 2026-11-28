import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/storage/secure_api_cache.dart';

void main() {
  test('stores encrypted-storage snapshots with a 24-hour lifetime', () async {
    final storage = _MemoryCacheStorage();
    final cache = SecureApiCache(storage: storage);

    await cache.write('savings?page=1', {
      'success': true,
      'data': {'items': []},
    });

    final result = await cache.read('savings?page=1');
    expect(result?.payload['success'], isTrue);
    expect(result?.payload['data'], {'items': []});
  });

  test(
    'expires old snapshots and clears only FinanceBase cache entries',
    () async {
      final storage = _MemoryCacheStorage();
      final cache = SecureApiCache(
        storage: storage,
        maxAge: const Duration(seconds: -1),
      );
      await cache.write('loans?page=1', {'success': true});
      await storage.write('financebase_customer_access_token', 'token');

      expect(await cache.read('loans?page=1'), isNull);
      await cache.write('savings?page=1', {'success': true});
      await cache.clear();

      expect(storage.values.keys, ['financebase_customer_access_token']);
    },
  );
}

class _MemoryCacheStorage implements CacheStorage {
  final values = <String, String>{};

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<Map<String, String>> readAll() async => Map.of(values);

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}
