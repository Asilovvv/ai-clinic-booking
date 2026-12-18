import 'package:ai_clinic/catalog/data/catalog_data_source.dart';
import 'package:ai_clinic/catalog/domain/business.dart';
import 'package:ai_clinic/catalog/domain/catalog_repository.dart';
import 'package:ai_clinic/catalog/domain/category.dart';
import 'package:ai_clinic/catalog/domain/slot.dart';

/// The catalog's niches, businesses and free time come from the server: every call goes to the remote data source.
class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl({required this.remote});

  final CatalogDataSourceRemote remote;

  @override
  Future<List<Category>> categories() => remote.categories();

  @override
  Future<List<Business>> businesses({String? category}) => remote.businesses(category: category);

  @override
  Future<Business> business(int id) => remote.business(id);

  @override
  Future<List<Slot>> slots(
    int businessId,
    int serviceId, {
    required DateTime day,
    int? specialistId,
    int? excludeAppointmentId,
  }) =>
      remote.slots(businessId, serviceId,
          day: day, specialistId: specialistId, excludeAppointmentId: excludeAppointmentId);
}
