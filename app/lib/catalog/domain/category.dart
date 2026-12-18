import 'package:equatable/equatable.dart';

/// A niche: dental, barbershop, car service...
class Category extends Equatable {
  const Category({required this.id, required this.title});

  final String id;
  final String title;

  @override
  List<Object?> get props => [id];
}
