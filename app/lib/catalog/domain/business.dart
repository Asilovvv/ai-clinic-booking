import 'package:equatable/equatable.dart';

/// A person or a resource (a wash bay) that performs services.
class Specialist extends Equatable {
  const Specialist({required this.id, required this.name, this.title = ''});

  final int id;
  final String name;
  final String title;

  String get initials => name.split(' ').where((p) => p.isNotEmpty).take(2).map((p) => p[0].toUpperCase()).join();

  @override
  List<Object?> get props => [id, name, title];
}

class Service extends Equatable {
  const Service({
    required this.id,
    required this.name,
    required this.durationMin,
    required this.price,
    this.description = '',
    this.specialistIds = const [],
  });

  final int id;
  final String name;
  final int durationMin;
  final int price;
  final String description;

  /// Who performs the service.
  final List<int> specialistIds;

  @override
  List<Object?> get props => [id, name, durationMin, price, description, specialistIds];
}

class Review extends Equatable {
  const Review({required this.rating, required this.comment, required this.author});

  final int rating;
  final String comment;
  final String author;

  @override
  List<Object?> get props => [rating, comment, author];
}

/// A business. Lists in the catalog carry the summary; one loaded on its own
/// also has services, specialists and reviews.
class Business extends Equatable {
  const Business({
    required this.id,
    required this.category,
    required this.name,
    this.description = '',
    this.address = '',
    this.phone = '',
    this.openHour = 9,
    this.closeHour = 18,
    this.workingDays = const [0, 1, 2, 3, 4, 5],
    this.isActive = true,
    this.rating,
    this.reviewsCount = 0,
    this.priceFrom,
    this.searchText = '',
    this.services = const [],
    this.specialists = const [],
    this.reviews = const [],
  });

  final int id;
  final String category;
  final String name;
  final String description;
  final String address;
  final String phone;
  final int openHour;
  final int closeHour;

  /// 0 is Monday.
  final List<int> workingDays;
  final bool isActive;
  final double? rating;
  final int reviewsCount;
  final int? priceFrom;

  /// Lower-cased name, address and service names for the catalog search.
  final String searchText;
  final List<Service> services;
  final List<Specialist> specialists;
  final List<Review> reviews;

  @override
  List<Object?> get props => [
        id,
        category,
        name,
        description,
        address,
        phone,
        openHour,
        closeHour,
        workingDays,
        isActive,
        rating,
        reviewsCount,
        priceFrom,
        services,
        specialists,
        reviews,
      ];
}
