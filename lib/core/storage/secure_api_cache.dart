import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class CacheStorage {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);

  Future<Map<String, String>> readAll();
}

class PlatformCacheStorage implements CacheStorage {
  PlatformCacheStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<Map<String, String>> readAll() => _storage.readAll();
}

class CachedApiResponse {
  const CachedApiResponse({required this.payload, required this.cachedAt});

  final Map<String, dynamic> payload;
  final DateTime cachedAt;
}

class SecureApiCache {
  SecureApiCache({
    CacheStorage? storage,
    this.maxAge = const Duration(hours: 24),
  }) : _storage = storage ?? PlatformCacheStorage();

  static const _prefix = 'financebase_api_snapshot_v1_';

  final CacheStorage _storage;
  final Duration maxAge;

  Future<void> write(String endpoint, Object? payload) async {
    if (payload is! Map) return;

    final record = <String, Object?>{
      'cached_at': DateTime.now().toUtc().toIso8601String(),
      'payload': payload,
    };
    await _storage.write(_cacheKey(endpoint), jsonEncode(record));
  }

  Future<CachedApiResponse?> read(String endpoint) async {
    final key = _cacheKey(endpoint);
    final raw = await _storage.read(key);
    if (raw == null) return null;

    try {
      final record = jsonDecode(raw);
      if (record is! Map ||
          record['cached_at'] is! String ||
          record['payload'] is! Map) {
        await _storage.delete(key);
        return null;
      }

      final cachedAt = DateTime.tryParse(record['cached_at'] as String);
      if (cachedAt == null ||
          DateTime.now().toUtc().difference(cachedAt) > maxAge) {
        await _storage.delete(key);
        return null;
      }

      final payload = (record['payload'] as Map).map(
        (key, value) => MapEntry(key.toString(), value),
      );
      return CachedApiResponse(payload: payload, cachedAt: cachedAt);
    } on FormatException {
      await _storage.delete(key);
      return null;
    }
  }

  Future<void> clear() async {
    final keys = (await _storage.readAll()).keys
        .where((key) => key.startsWith(_prefix))
        .toList(growable: false);
    for (final key in keys) {
      await _storage.delete(key);
    }
  }

  static String _cacheKey(String endpoint) =>
      '$_prefix${base64Url.encode(utf8.encode(endpoint))}';
}
