import 'package:ai_clinic/catalog/domain/business.dart';
import 'package:ai_clinic/catalog/domain/catalog_repository.dart';
import 'package:ai_clinic/catalog/domain/category.dart';
import 'package:ai_clinic/catalog/domain/slot.dart';

/// What a client does in the catalog: browse niches and businesses, open one, see free time.
class CatalogUseCase {
  CatalogUseCase(this._repository);

  final CatalogRepository _repository;

  Future<List<Category>> categories() => _repository.categories();

  Future<List<Business>> businesses({String? category}) => _repository.businesses(category: category);

  /// One business with services, specialists and reviews.
  Future<Business> business(int id) => _repository.business(id);

  /// Free start times of a service on [day], every 30 minutes.
  /// [excludeAppointmentId] frees the time of a booking that is being moved.
  Future<List<Slot>> slots(
    int businessId,
    int serviceId, {
    required DateTime day,
    int? specialistId,
    int? excludeAppointmentId,
  }) =>
      _repository.slots(businessId, serviceId,
          day: day, specialistId: specialistId, excludeAppointmentId: excludeAppointmentId);
}
