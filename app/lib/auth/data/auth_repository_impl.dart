import 'package:ai_clinic/auth/data/auth_data_source.dart';
import 'package:ai_clinic/auth/domain/auth_repository.dart';
import 'package:ai_clinic/auth/domain/user.dart';
import 'package:ai_clinic/core/api_exception.dart';

/// Joins the two sources of a session: the server and the token saved on the device.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.remote, required this.local});

  final AuthDataSourceRemote remote;
  final AuthDataSourceLocal local;

  @override
  Future<User?> restoreSession() async {
    final token = await local.readToken();
    if (token == null) return null;
    remote.useToken(token);
    try {
      return await remote.me();
    } on ApiException catch (e) {
      remote.useToken(null);
      // 401: the token is no longer valid. Anything else keeps it for the next launch.
      if (e.statusCode != 401) rethrow;
      await local.clearToken();
      return null;
    }
  }

  @override
  Future<User> login(String email, String password) => _open(remote.login(email, password));

  @override
  Future<User> register(String name, String email, String password, {String role = 'customer'}) =>
      _open(remote.register(name, email, password, role: role));

  @override
  Future<User> demoLogin(String role) => _open(remote.demoLogin(role));

  @override
  Future<bool> demoAvailable() => remote.demoAvailable();

  @override
  Future<void> logout() async {
    remote.useToken(null);
    await local.clearToken();
  }

  /// A new session: the token goes into the client and onto the device.
  Future<User> _open(Future<(User, String)> request) async {
    final (user, token) = await request;
    remote.useToken(token);
    await local.saveToken(token);
    return user;
  }
}
