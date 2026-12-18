import 'package:ai_clinic/auth/domain/auth_repository.dart';
import 'package:ai_clinic/auth/domain/user.dart';

/// What the app does with an account: restore a session, sign in, register, sign out.
class AuthUseCase {
  AuthUseCase(this._repository);

  final AuthRepository _repository;

  /// Returns the user if a saved session is still valid, null when there is none.
  Future<User?> restoreSession() => _repository.restoreSession();

  Future<User> login(String email, String password) => _repository.login(email, password);

  /// [role] is "customer" or "owner".
  Future<User> register(String name, String email, String password, {String role = 'customer'}) =>
      _repository.register(name, email, password, role: role);

  /// One-tap sign-in to the demo client or the demo owner.
  Future<User> demoLogin(String role) => _repository.demoLogin(role);

  /// Whether the server offers demo accounts.
  Future<bool> demoAvailable() => _repository.demoAvailable();

  Future<void> logout() => _repository.logout();
}
