import 'package:flutter/foundation.dart';

import '../errors/api_exception.dart';
import '../storage/token_storage.dart';

class AuthSession extends ChangeNotifier {
  AuthSession({required this.tokenStorage, this.validateAccessToken}) {
    restoration = _restore();
  }

  final TokenStorage tokenStorage;
  final Future<void> Function()? validateAccessToken;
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
    String? token;
    try {
      token = await tokenStorage.readToken();
    } catch (_) {
      _isAuthenticated = false;
    }

    if (token != null && token.trim().isNotEmpty) {
      try {
        await validateAccessToken?.call();
        _isAuthenticated = true;
      } on ApiException catch (exception) {
        _isAuthenticated = exception.type != ApiErrorType.unauthorized;
      } catch (_) {
        // Keep an existing session available if the API is temporarily offline.
        _isAuthenticated = true;
      }
    }

    _isReady = true;
    notifyListeners();
  }
}
