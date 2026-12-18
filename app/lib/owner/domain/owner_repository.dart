import 'package:ai_clinic/booking/domain/appointment.dart';
import 'package:ai_clinic/catalog/domain/business.dart';
import 'package:ai_clinic/owner/domain/owner_stats.dart';

/// The owner's cabinet: the business, its services and staff, the schedule and statistics. The data layer implements it.
abstract class OwnerRepository {
  /// The owner's business, or null when it has not been created yet.
  Future<Business?> business();

  /// With [useTemplate] the typical services of the niche are added at once.
  Future<Business> createBusiness({
    required String category,
    required String name,
    String description = '',
    String address = '',
    String phone = '',
    int openHour = 9,
    int closeHour = 18,
    List<int> workingDays = const [0, 1, 2, 3, 4, 5],
    bool useTemplate = true,
  });

  /// Changes only the fields that are given.
  Future<Business> updateBusiness({
    String? name,
    String? description,
    String? address,
    String? phone,
    int? openHour,
    int? closeHour,
    List<int>? workingDays,
    bool? isActive,
  });

  /// Adds a service, or changes the one with [id]. Every call returns the updated business.
  Future<Business> saveService({
    int? id,
    required String name,
    required int durationMin,
    required int price,
    String description = '',
    List<int>? specialistIds,
  });

  Future<Business> deleteService(int id);

  /// Adds a specialist, or renames the one with [id].
  Future<Business> saveSpecialist({int? id, required String name, String title = '', List<int>? serviceIds});

  Future<Business> deleteSpecialist(int id);

  /// The schedule of one day.
  Future<List<Appointment>> agenda(DateTime day);

  /// [status] is booked, completed, no_show or cancelled.
  Future<Appointment> setStatus(int appointmentId, String status);

  /// Books a client who called or walked in.
  Future<Appointment> book({
    required int serviceId,
    required DateTime start,
    required String clientName,
    int? specialistId,
    String clientPhone = '',
  });

  Future<OwnerStats> stats({int days = 7});
}
