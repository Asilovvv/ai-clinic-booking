import 'package:shared_preferences/shared_preferences.dart';

import 'package:ai_clinic/auth/data/user_model.dart';
import 'package:ai_clinic/auth/domain/user.dart';
import 'package:ai_clinic/core/api_client.dart';

/// The account on the server: sign-in, registration, "who am I".
class AuthDataSourceRemote {
  AuthDataSourceRemote(this._api);

  final ApiClient _api;

  /// Every later request carries this token; null signs the client out.
  void useToken(String? token) => _api.token = token;

  /// The user the current token belongs to.
  Future<User> me() async => UserModel.fromJson(await _api.get('/me') as Map<String, dynamic>);

  Future<(User, String)> login(String email, String password) =>
      _authenticate('/auth/login', {'email': email, 'password': password});

  /// [role] is "customer" or "owner".
  Future<(User, String)> register(String name, String email, String password, {String role = 'customer'}) =>
      _authenticate('/auth/register', {'name': name, 'email': email, 'password': password, 'role': role});

  /// One-tap sign-in to the demo client or the demo owner.
  Future<(User, String)> demoLogin(String role) => _authenticate('/auth/demo', {'role': role});

  /// Whether the server offers demo accounts.
  Future<bool> demoAvailable() async {
    try {
      final data = await _api.get('/config');
      return data is Map && data['demo'] == true;
    } on ApiException {
      return false;
    }
  }

  /// The signed-in user and the token of the new session.
  Future<(User, String)> _authenticate(String path, Map<String, dynamic> body) async {
    final data = (await _api.post(path, body)) as Map<String, dynamic>;
    return (UserModel.fromJson(data['user'] as Map<String, dynamic>), data['token'] as String);
  }
}

/// The token of the session, kept on the device between launches.
class AuthDataSourceLocal {
  static const _tokenKey = 'auth_token';

  Future<String?> readToken() async => (await SharedPreferences.getInstance()).getString(_tokenKey);

  Future<void> saveToken(String token) async => (await SharedPreferences.getInstance()).setString(_tokenKey, token);

  Future<void> clearToken() async => (await SharedPreferences.getInstance()).remove(_tokenKey);
}
