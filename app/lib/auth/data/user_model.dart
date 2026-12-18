// The server's JSON of a user, read into the domain entity.
import 'package:ai_clinic/auth/domain/user.dart';

abstract final class UserModel {
  static User fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as int,
        name: json['name'] as String,
        email: json['email'] as String,
        role: json['role'] as String? ?? 'customer',
      );
}
