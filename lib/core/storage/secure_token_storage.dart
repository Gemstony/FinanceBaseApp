import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'token_storage.dart';

class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const accessTokenKey = 'financebase_customer_access_token';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() => _storage.read(key: accessTokenKey);

  @override
  Future<void> writeToken(String token) {
    final accessToken = token.trim();
    if (accessToken.isEmpty) {
      throw ArgumentError.value(
        token,
        'token',
        'Access token cannot be empty.',
      );
    }
    return _storage.write(key: accessTokenKey, value: accessToken);
  }

  @override
  Future<void> deleteToken() => _storage.delete(key: accessTokenKey);
}
