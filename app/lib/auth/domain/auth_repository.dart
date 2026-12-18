import 'package:ai_clinic/auth/domain/user.dart';

/// Sign-in, registration and the saved session. The data layer implements it.
abstract class AuthRepository {
  /// Returns the user if a saved session is still valid, null when there is none.
  /// Throws ApiException when the server cannot be reached.
  Future<User?> restoreSession();

  Future<User> login(String email, String password);

  /// [role] is "customer" or "owner".
  Future<User> register(String name, String email, String password, {String role = 'customer'});

  /// One-tap sign-in to the demo client or the demo owner.
  Future<User> demoLogin(String role);

  /// Whether the server offers demo accounts.
  Future<bool> demoAvailable();

  Future<void> logout();
}
