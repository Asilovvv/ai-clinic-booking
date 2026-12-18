import 'package:equatable/equatable.dart';

class Appointment extends Equatable {
  const Appointment({
    required this.id,
    required this.businessId,
    required this.businessName,
    required this.serviceId,
    required this.serviceName,
    required this.specialistId,
    required this.specialistName,
    required this.start,
    this.category = '',
    this.price = 0,
    this.durationMin = 30,
    this.status = 'booked',
    this.source = 'app',
    this.clientName = '',
    this.clientPhone = '',
    this.upcoming = true,
    this.canReview = false,
    this.reviewRating,
  });

  final int id;
  final int businessId;
  final String businessName;
  final String category;
  final int serviceId;
  final String serviceName;
  final int price;
  final int durationMin;
  final int specialistId;
  final String specialistName;
  final DateTime start;

  /// booked, completed, cancelled or no_show.
  final String status;

  /// chat (taken by the AI), app (catalog) or owner (typed in by the owner).
  final String source;
  final String clientName;
  final String clientPhone;

  /// Still ahead and active.
  final bool upcoming;

  /// The visit is over and has not been rated yet.
  final bool canReview;
  final int? reviewRating;

  DateTime get end => start.add(Duration(minutes: durationMin));

  @override
  List<Object?> get props => [id, serviceId, specialistId, start, status, upcoming, canReview, reviewRating];
}
