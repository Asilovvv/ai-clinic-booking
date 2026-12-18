import 'package:ai_clinic/booking/domain/appointment.dart';

/// The client's bookings. The data layer implements it.
abstract class BookingRepository {
  /// Upcoming bookings and history, earliest first.
  Future<List<Appointment>> appointments();

  /// [source] is "app" for the catalog and "chat" for a slot offered by the assistant.
  Future<Appointment> book({
    required int serviceId,
    required DateTime start,
    int? specialistId,
    String source = 'app',
  });

  /// Moves a booking to another time with the same specialist.
  Future<Appointment> reschedule(int appointmentId, DateTime start);

  /// Returns the booking with the status "cancelled".
  Future<Appointment> cancel(int appointmentId);

  /// Rates a finished visit, from 1 to 5.
  Future<Appointment> review(int appointmentId, int rating, String comment);
}
