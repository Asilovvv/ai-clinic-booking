import 'package:ai_clinic/booking/data/booking_data_source.dart';
import 'package:ai_clinic/booking/domain/appointment.dart';
import 'package:ai_clinic/booking/domain/booking_repository.dart';

/// The client's bookings come from the server: every call goes to the remote data source.
class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl({required this.remote});

  final BookingDataSourceRemote remote;

  @override
  Future<List<Appointment>> appointments() => remote.appointments();

  @override
  Future<Appointment> book({
    required int serviceId,
    required DateTime start,
    int? specialistId,
    String source = 'app',
  }) =>
      remote.book(serviceId: serviceId, start: start, specialistId: specialistId, source: source);

  @override
  Future<Appointment> reschedule(int appointmentId, DateTime start) => remote.reschedule(appointmentId, start);

  @override
  Future<Appointment> cancel(int appointmentId) => remote.cancel(appointmentId);

  @override
  Future<Appointment> review(int appointmentId, int rating, String comment) =>
      remote.review(appointmentId, rating, comment);
}
