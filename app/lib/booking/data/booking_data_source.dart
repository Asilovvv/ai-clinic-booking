import 'package:ai_clinic/booking/data/booking_models.dart';
import 'package:ai_clinic/booking/domain/appointment.dart';
import 'package:ai_clinic/core/api_client.dart';
import 'package:ai_clinic/core/formatters.dart';

/// The client's bookings on the server.
class BookingDataSourceRemote {
  BookingDataSourceRemote(this._api);

  final ApiClient _api;

  /// Upcoming bookings and history, earliest first.
  Future<List<Appointment>> appointments() async {
    final data = (await _api.get('/appointments')) as List;
    return data.map((e) => AppointmentModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// [source] is "app" for the catalog and "chat" for a slot offered by the assistant.
  Future<Appointment> book({
    required int serviceId,
    required DateTime start,
    int? specialistId,
    String source = 'app',
  }) async {
    final data = await _api.post('/appointments', {
      'service_id': serviceId,
      'specialist_id': specialistId,
      'start': formatApiDate(start),
      'source': source,
    });
    return AppointmentModel.fromJson(data as Map<String, dynamic>);
  }

  /// Moves a booking to another time with the same specialist.
  Future<Appointment> reschedule(int appointmentId, DateTime start) async {
    final data = await _api.patch('/appointments/$appointmentId', {'start': formatApiDate(start)});
    return AppointmentModel.fromJson(data as Map<String, dynamic>);
  }

  /// Returns the booking with the status "cancelled".
  Future<Appointment> cancel(int appointmentId) async {
    final data = await _api.delete('/appointments/$appointmentId');
    return AppointmentModel.fromJson(data as Map<String, dynamic>);
  }

  /// Rates a finished visit, from 1 to 5.
  Future<Appointment> review(int appointmentId, int rating, String comment) async {
    final data = await _api.post('/appointments/$appointmentId/review', {'rating': rating, 'comment': comment});
    return AppointmentModel.fromJson(data as Map<String, dynamic>);
  }
}
