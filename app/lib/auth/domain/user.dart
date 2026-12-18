import 'package:equatable/equatable.dart';

class User extends Equatable {
  const User({required this.id, required this.name, required this.email, this.role = 'customer'});

  final int id;
  final String name;
  final String email;

  /// "customer" or "owner".
  final String role;

  bool get isOwner => role == 'owner';

  @override
  List<Object?> get props => [id, name, email, role];
}
