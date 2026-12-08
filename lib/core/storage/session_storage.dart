import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the JWT returned by the backend, so the parent stays logged in.
class SessionStorage {
  SessionStorage._();

  static final SessionStorage instance = SessionStorage._();

  static const String _tokenKey = 'auth_token';

  SharedPreferences? _prefs;
  String? _token;

  String? get token => _token;

  bool get isLoggedIn => _token != null;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _token = _prefs!.getString(_tokenKey);
  }

  Future<void> saveToken(String token) async {
    _token = token;
    await _prefs?.setString(_tokenKey, token);
  }

  Future<void> clear() async {
    _token = null;
    await _prefs?.remove(_tokenKey);
  }
}
