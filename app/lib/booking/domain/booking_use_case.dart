import 'package:ai_clinic/booking/domain/appointment.dart';
import 'package:ai_clinic/booking/domain/booking_repository.dart';

/// What a client does with a booking: take a time, move it, cancel it, rate the visit.
class BookingUseCase {
  BookingUseCase(this._repository);

  final BookingRepository _repository;

  /// Upcoming bookings and history, earliest first.
  Future<List<Appointment>> appointments() => _repository.appointments();

  /// [source] is "app" for the catalog and "chat" for a slot offered by the assistant.
  Future<Appointment> book({
    required int serviceId,
    required DateTime start,
    int? specialistId,
    String source = 'app',
  }) =>
      _repository.book(serviceId: serviceId, start: start, specialistId: specialistId, source: source);

  /// Moves a booking to another time with the same specialist.
  Future<Appointment> reschedule(int appointmentId, DateTime start) => _repository.reschedule(appointmentId, start);

  /// Returns the booking with the status "cancelled".
  Future<Appointment> cancel(int appointmentId) => _repository.cancel(appointmentId);

  /// Rates a finished visit, from 1 to 5.
  Future<Appointment> review(int appointmentId, int rating, String comment) =>
      _repository.review(appointmentId, rating, comment);
}
