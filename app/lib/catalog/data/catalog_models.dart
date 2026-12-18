// The server's JSON of the catalog, read into the domain entities.
import 'package:ai_clinic/catalog/domain/business.dart';
import 'package:ai_clinic/catalog/domain/category.dart';
import 'package:ai_clinic/catalog/domain/slot.dart';

List<int> _ints(dynamic value) => (value as List? ?? const []).map((e) => e as int).toList();

abstract final class CategoryModel {
  static Category fromJson(Map<String, dynamic> json) =>
      Category(id: json['id'] as String, title: json['title'] as String);
}

abstract final class SpecialistModel {
  static Specialist fromJson(Map<String, dynamic> json) => Specialist(
        id: json['id'] as int,
        name: json['name'] as String,
        title: json['title'] as String? ?? '',
      );
}

abstract final class ServiceModel {
  static Service fromJson(Map<String, dynamic> json) => Service(
        id: json['id'] as int,
        name: json['name'] as String,
        durationMin: json['duration_min'] as int,
        price: json['price'] as int,
        description: json['description'] as String? ?? '',
        specialistIds: _ints(json['specialist_ids']),
      );
}

abstract final class ReviewModel {
  static Review fromJson(Map<String, dynamic> json) => Review(
        rating: json['rating'] as int,
        comment: json['comment'] as String? ?? '',
        author: json['author'] as String? ?? '',
      );
}

abstract final class BusinessModel {
  static Business fromJson(Map<String, dynamic> json) => Business(
        id: json['id'] as int,
        category: json['category'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        address: json['address'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        openHour: json['open_hour'] as int? ?? 9,
        closeHour: json['close_hour'] as int? ?? 18,
        workingDays: _ints(json['working_days']),
        isActive: json['is_active'] as bool? ?? true,
        rating: (json['rating'] as num?)?.toDouble(),
        reviewsCount: json['reviews_count'] as int? ?? 0,
        priceFrom: json['price_from'] as int?,
        searchText: json['search_text'] as String? ?? '',
        services: (json['services'] as List? ?? const [])
            .map((e) => ServiceModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        specialists: (json['specialists'] as List? ?? const [])
            .map((e) => SpecialistModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        reviews:
            (json['reviews'] as List? ?? const []).map((e) => ReviewModel.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

abstract final class SlotModel {
  static Slot fromJson(Map<String, dynamic> json) => Slot(
        businessId: json['business_id'] as int,
        businessName: json['business_name'] as String,
        category: json['category'] as String? ?? '',
        serviceId: json['service_id'] as int,
        serviceName: json['service_name'] as String,
        price: json['price'] as int? ?? 0,
        durationMin: json['duration_min'] as int? ?? 30,
        specialistId: json['specialist_id'] as int,
        specialistName: json['specialist_name'] as String,
        specialistTitle: json['specialist_title'] as String? ?? '',
        start: DateTime.parse(json['start'] as String),
      );
}
