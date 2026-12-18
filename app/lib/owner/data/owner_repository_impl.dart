import 'package:ai_clinic/booking/domain/appointment.dart';
import 'package:ai_clinic/catalog/domain/business.dart';
import 'package:ai_clinic/owner/data/owner_data_source.dart';
import 'package:ai_clinic/owner/domain/owner_repository.dart';
import 'package:ai_clinic/owner/domain/owner_stats.dart';

/// The owner's business, schedule and statistics come from the server: every call goes to the remote data source.
class OwnerRepositoryImpl implements OwnerRepository {
  OwnerRepositoryImpl({required this.remote});

  final OwnerDataSourceRemote remote;

  @override
  Future<Business?> business() => remote.business();

  @override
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
      remote.createBusiness(
          category: category,
          name: name,
          description: description,
          address: address,
          phone: phone,
          openHour: openHour,
          closeHour: closeHour,
          workingDays: workingDays,
          useTemplate: useTemplate);

  @override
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
      remote.updateBusiness(
          name: name,
          description: description,
          address: address,
          phone: phone,
          openHour: openHour,
          closeHour: closeHour,
          workingDays: workingDays,
          isActive: isActive);

  @override
  Future<Business> saveService({
    int? id,
    required String name,
    required int durationMin,
    required int price,
    String description = '',
    List<int>? specialistIds,
  }) =>
      remote.saveService(
          id: id,
          name: name,
          durationMin: durationMin,
          price: price,
          description: description,
          specialistIds: specialistIds);

  @override
  Future<Business> deleteService(int id) => remote.deleteService(id);

  @override
  Future<Business> saveSpecialist({int? id, required String name, String title = '', List<int>? serviceIds}) =>
      remote.saveSpecialist(id: id, name: name, title: title, serviceIds: serviceIds);

  @override
  Future<Business> deleteSpecialist(int id) => remote.deleteSpecialist(id);

  @override
  Future<List<Appointment>> agenda(DateTime day) => remote.agenda(day);

  @override
  Future<Appointment> setStatus(int appointmentId, String status) => remote.setStatus(appointmentId, status);

  @override
  Future<Appointment> book({
    required int serviceId,
    required DateTime start,
    required String clientName,
    int? specialistId,
    String clientPhone = '',
  }) =>
      remote.book(
          serviceId: serviceId,
          start: start,
          clientName: clientName,
          specialistId: specialistId,
          clientPhone: clientPhone);

  @override
  Future<OwnerStats> stats({int days = 7}) => remote.stats(days: days);
}
