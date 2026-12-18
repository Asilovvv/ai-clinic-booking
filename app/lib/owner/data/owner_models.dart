// The server's JSON of the owner's statistics, read into the domain entities.
import 'package:ai_clinic/booking/data/booking_models.dart';
import 'package:ai_clinic/owner/domain/owner_stats.dart';

abstract final class DayStatModel {
  static DayStat fromJson(Map<String, dynamic> json) => DayStat(
        date: DateTime.parse(json['date'] as String),
        count: json['count'] as int,
        revenue: json['revenue'] as int,
      );
}

abstract final class ServiceStatModel {
  static ServiceStat fromJson(Map<String, dynamic> json) => ServiceStat(
        name: json['name'] as String,
        count: json['count'] as int,
        revenue: json['revenue'] as int,
      );
}

abstract final class OwnerStatsModel {
  static OwnerStats fromJson(Map<String, dynamic> json) => OwnerStats(
        todayCount: json['today_count'] as int? ?? 0,
        todayRevenue: json['today_revenue'] as int? ?? 0,
        loadPercent: json['load_percent'] as int? ?? 0,
        upcoming: json['upcoming'] as int? ?? 0,
        bookings: json['bookings'] as int? ?? 0,
        revenue: json['revenue'] as int? ?? 0,
        aiBookings: json['ai_bookings'] as int? ?? 0,
        rating: (json['rating'] as num?)?.toDouble(),
        reviewsCount: json['reviews_count'] as int? ?? 0,
        byDay:
            (json['by_day'] as List? ?? const []).map((e) => DayStatModel.fromJson(e as Map<String, dynamic>)).toList(),
        topServices: (json['top_services'] as List? ?? const [])
            .map((e) => ServiceStatModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        today: (json['today'] as List? ?? const [])
            .map((e) => AppointmentModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
