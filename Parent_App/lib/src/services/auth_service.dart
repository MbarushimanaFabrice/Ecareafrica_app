import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_context.dart';

/// Manages JWT token and current user context within the chat package.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'netrack_chat_jwt';
  static const _refreshTokenKey = 'netrack_chat_refresh';

  String? _token;
  String? _refreshToken;
  UserContext? _userContext;

  String? get currentToken => _token;
  String? get currentRefreshToken => _refreshToken;
  UserContext? get userContext => _userContext;
  bool get isAuthenticated => _token != null;

  /// Called by ChatroomWidget when the host app passes a JWT.
  Future<void> setToken(String token) async {
    _token = token;
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> setRefreshToken(String token) async {
    _refreshToken = token;
    await _storage.write(key: _refreshTokenKey, value: token);
  }

  /// Restore tokens from secure storage on app restart.
  Future<void> restoreToken() async {
    _token = await _storage.read(key: _tokenKey);
    _refreshToken = await _storage.read(key: _refreshTokenKey);
  }

  void setUserContext(UserContext ctx) => _userContext = ctx;

  Future<void> clearSession() async {
    _token = null;
    _refreshToken = null;
    _userContext = null;
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }
}
