import 'package:equatable/equatable.dart';

import 'package:ai_clinic/booking/domain/appointment.dart';

class DayStat extends Equatable {
  const DayStat({required this.date, required this.count, required this.revenue});

  final DateTime date;
  final int count;
  final int revenue;

  @override
  List<Object?> get props => [date, count, revenue];
}

class ServiceStat extends Equatable {
  const ServiceStat({required this.name, required this.count, required this.revenue});

  final String name;
  final int count;
  final int revenue;

  @override
  List<Object?> get props => [name, count, revenue];
}

/// Numbers of the owner's dashboard.
class OwnerStats extends Equatable {
  const OwnerStats({
    this.todayCount = 0,
    this.todayRevenue = 0,
    this.loadPercent = 0,
    this.upcoming = 0,
    this.bookings = 0,
    this.revenue = 0,
    this.aiBookings = 0,
    this.rating,
    this.reviewsCount = 0,
    this.byDay = const [],
    this.topServices = const [],
    this.today = const [],
  });

  final int todayCount;
  final int todayRevenue;
  final int loadPercent;
  final int upcoming;

  /// Bookings and revenue of the last seven days.
  final int bookings;
  final int revenue;

  /// How many of those bookings the AI administrator took in the chat.
  final int aiBookings;
  final double? rating;
  final int reviewsCount;
  final List<DayStat> byDay;
  final List<ServiceStat> topServices;

  /// Today's schedule.
  final List<Appointment> today;

  int get aiPercent => bookings == 0 ? 0 : (100 * aiBookings / bookings).round();

  @override
  List<Object?> get props => [
        todayCount,
        todayRevenue,
        loadPercent,
        upcoming,
        bookings,
        revenue,
        aiBookings,
        rating,
        reviewsCount,
        byDay,
        topServices,
        today,
      ];
}
