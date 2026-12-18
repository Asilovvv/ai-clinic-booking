import 'package:ai_clinic/booking/domain/appointment.dart';
import 'package:ai_clinic/catalog/domain/business.dart';
import 'package:ai_clinic/owner/domain/owner_repository.dart';
import 'package:ai_clinic/owner/domain/owner_stats.dart';

/// What an owner does: set up the business, keep services and staff, run the schedule, read the numbers.
class OwnerUseCase {
  OwnerUseCase(this._repository);

  final OwnerRepository _repository;

  /// The owner's business, or null when it has not been created yet.
  Future<Business?> business() => _repository.business();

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
  }) =>
      _repository.createBusiness(
          category: category,
          name: name,
          description: description,
          address: address,
          phone: phone,
          openHour: openHour,
          closeHour: closeHour,
          workingDays: workingDays,
          useTemplate: useTemplate);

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
  }) =>
      _repository.updateBusiness(
          name: name,
          description: description,
          address: address,
          phone: phone,
          openHour: openHour,
          closeHour: closeHour,
          workingDays: workingDays,
          isActive: isActive);

  /// Adds a service, or changes the one with [id]. Every call returns the updated business.
  Future<Business> saveService({
    int? id,
    required String name,
    required int durationMin,
    required int price,
    String description = '',
    List<int>? specialistIds,
  }) =>
      _repository.saveService(
          id: id,
          name: name,
          durationMin: durationMin,
          price: price,
          description: description,
          specialistIds: specialistIds);

  Future<Business> deleteService(int id) => _repository.deleteService(id);

  /// Adds a specialist, or renames the one with [id].
  Future<Business> saveSpecialist({int? id, required String name, String title = '', List<int>? serviceIds}) =>
      _repository.saveSpecialist(id: id, name: name, title: title, serviceIds: serviceIds);

  Future<Business> deleteSpecialist(int id) => _repository.deleteSpecialist(id);

  /// The schedule of one day.
  Future<List<Appointment>> agenda(DateTime day) => _repository.agenda(day);

  /// [status] is booked, completed, no_show or cancelled.
  Future<Appointment> setStatus(int appointmentId, String status) => _repository.setStatus(appointmentId, status);

  /// Books a client who called or walked in.
  Future<Appointment> book({
    required int serviceId,
    required DateTime start,
    required String clientName,
    int? specialistId,
    String clientPhone = '',
  }) =>
      _repository.book(
          serviceId: serviceId,
          start: start,
          clientName: clientName,
          specialistId: specialistId,
          clientPhone: clientPhone);

  Future<OwnerStats> stats({int days = 7}) => _repository.stats(days: days);
}
