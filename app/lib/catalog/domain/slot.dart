import 'package:equatable/equatable.dart';

import 'package:ai_clinic/core/formatters.dart';

/// A free start time of a service with a specialist.
class Slot extends Equatable {
  const Slot({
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
    this.specialistTitle = '',
  });

  final int businessId;
  final String businessName;
  final String category;
  final int serviceId;
  final String serviceName;
  final int price;
  final int durationMin;
  final int specialistId;
  final String specialistName;
  final String specialistTitle;
  final DateTime start;

  /// Unique key of a slot: one service, one specialist, one start time.
  String get key => '$serviceId|$specialistId|${formatApiDate(start)}';

  @override
  List<Object?> get props => [serviceId, specialistId, start];
}
