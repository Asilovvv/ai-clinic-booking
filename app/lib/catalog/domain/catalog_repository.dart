import 'package:ai_clinic/catalog/domain/business.dart';
import 'package:ai_clinic/catalog/domain/category.dart';
import 'package:ai_clinic/catalog/domain/slot.dart';

/// The public catalog: niches, businesses and free time. The data layer implements it.
abstract class CatalogRepository {
  Future<List<Category>> categories();

  Future<List<Business>> businesses({String? category});

  /// One business with services, specialists and reviews.
  Future<Business> business(int id);

  /// Free start times of a service on [day], every 30 minutes.
  /// [excludeAppointmentId] frees the time of a booking that is being moved.
  Future<List<Slot>> slots(
    int businessId,
    int serviceId, {
    required DateTime day,
    int? specialistId,
    int? excludeAppointmentId,
  });
}
