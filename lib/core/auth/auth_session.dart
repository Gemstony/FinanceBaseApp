import 'package:flutter/foundation.dart';

import '../storage/token_storage.dart';

class AuthSession extends ChangeNotifier {
  AuthSession({required this.tokenStorage}) {
    restoration = _restore();
  }

  final TokenStorage tokenStorage;
  late final Future<void> restoration;

  bool _isReady = false;
  bool _isAuthenticated = false;

  bool get isReady => _isReady;
  bool get isAuthenticated => _isAuthenticated;

  Future<void> saveAccessToken(String token) async {
    await tokenStorage.writeToken(token);
    _isReady = true;
    _isAuthenticated = true;
    notifyListeners();
  }

  Future<void> signOut() async {
    await tokenStorage.deleteToken();
    _isReady = true;
    _isAuthenticated = false;
    notifyListeners();
  }

  Future<void> expireSession() async {
    _isReady = true;
    _isAuthenticated = false;
    notifyListeners();
    await tokenStorage.deleteToken();
  }

  Future<void> _restore() async {
    try {
      final token = await tokenStorage.readToken();
      _isAuthenticated = token != null && token.trim().isNotEmpty;
    } catch (_) {
      _isAuthenticated = false;
    } finally {
      _isReady = true;
      notifyListeners();
    }
  }
}
