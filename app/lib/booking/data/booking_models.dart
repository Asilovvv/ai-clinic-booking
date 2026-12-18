// The server's JSON of a booking, read into the domain entity.
import 'package:ai_clinic/booking/domain/appointment.dart';

abstract final class AppointmentModel {
  static Appointment fromJson(Map<String, dynamic> json) => Appointment(
        id: json['id'] as int,
        businessId: json['business_id'] as int,
        businessName: json['business_name'] as String,
        category: json['category'] as String? ?? '',
        serviceId: json['service_id'] as int,
        serviceName: json['service_name'] as String,
        price: json['price'] as int? ?? 0,
        durationMin: json['duration_min'] as int? ?? 30,
        specialistId: json['specialist_id'] as int,
        specialistName: json['specialist_name'] as String,
        start: DateTime.parse(json['start'] as String),
        status: json['status'] as String? ?? 'booked',
        source: json['source'] as String? ?? 'app',
        clientName: json['client_name'] as String? ?? '',
        clientPhone: json['client_phone'] as String? ?? '',
        upcoming: json['upcoming'] as bool? ?? false,
        canReview: json['can_review'] as bool? ?? false,
        reviewRating: (json['review'] as Map<String, dynamic>?)?['rating'] as int?,
      );
}
