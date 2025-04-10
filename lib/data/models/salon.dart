import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/subscription_record.dart';
import 'package:salon_template/data/models/week_day.dart';

part 'freezed/salon.freezed.dart';
part 'salon.g.dart';

enum SalonStatus {
  active('active'),
  suspended('suspended'),
  subscriptionExpired('subscription_expired'),
  demo('demo');

  final String value;

  const SalonStatus(this.value);

  bool get isActive => this == SalonStatus.active;

  bool get isSuspended => this == SalonStatus.suspended;

  bool get isSubscriptionExpired => this == SalonStatus.subscriptionExpired;

  bool get isDemo => this == SalonStatus.demo;

  factory SalonStatus.fromString(String status) {
    switch (status) {
      case 'active':
        return SalonStatus.active;
      case 'suspended':
        return SalonStatus.suspended;
      case 'subscription_expired':
        return SalonStatus.subscriptionExpired;
      case 'demo' || 'new':
        return SalonStatus.demo;
      default:
        return SalonStatus.active;
    }
  }
}

@freezed
class Salon with _$Salon {

  bool get hasSpecialists => specialists.length > 1;
  bool get hasServices => services.isNotEmpty;
  bool get hasWeekDays => weekDays.isNotEmpty;
  /// Check if the salon is complete(setup is complete).
  /// A salon is complete if it has specialists, services and week days.
  bool get isComplete =>
      hasSpecialists && hasServices && hasWeekDays;
  bool get hasServicesPackages => servicesPackages.isNotEmpty;



  const factory Salon({
    required String name,
    required List<String> specialists,
    required List<String> services,
    required List<String> servicesPackages,
    required List<WeekDay> weekDays,
    String? id,
    @Default(SalonStatus.demo) SalonStatus status,
    String? imagePath,
    String? commercialRegisterUrl,
    PlaceGeometry? placeGeometry,
    SubscriptionRecord? subscription,
  }) = _Salon;

  const Salon._();

  factory Salon.fromJson(Map<String, dynamic> json) => _$SalonFromJson(json);

  factory Salon.fromMap(Map<String, dynamic>? map) => Salon(
      id: map?['id'],
      status: SalonStatus.fromString(map?['status'] ?? 'active'),
      name: map?['name'] ?? '',
      imagePath: map?['image_path'] ?? '',
      commercialRegisterUrl: map?['commercial_register_url'] ?? '',
      placeGeometry: PlaceGeometry.fromJson(map?['place_geometry']),
      specialists: List<String>.from(
        map?['specialists'] ?? const Iterable<String>.empty(),
      ),
      services: List<String>.from(
        map?['services'] ?? const Iterable<String>.empty(),
      ),
      servicesPackages: List<String>.from(
        map?['services_packages'] ?? const Iterable<String>.empty(),
      ),
      weekDays: List<WeekDay>.from(
        map?['week_days']?.map((x) => WeekDay.fromMap(x)) ??
            const Iterable<WeekDay>.empty(),
      ),
      subscription: SubscriptionRecord.fromJson(
        map?['subscription'] ?? <String, dynamic>{},
      ),
    );

  factory Salon.fromResponse(Map<String, dynamic> map) {
    final Map<String, dynamic> salonAttributes = map['data']['attributes'];
    final Map<String, dynamic> salonRelationships =
        map['data']['relationships'];
    final SubscriptionRecord? subscription =
        salonAttributes['subscription_type'] != null &&
                salonAttributes['subscription_type'].isNotEmpty
            ? SubscriptionRecord.fromResponse(
                salonAttributes['subscription_type'] ?? <String, dynamic>{},
              )
            : null;

    final SalonStatus status = subscription == null
        ? SalonStatus.demo
        : subscription.isExpired
            ? SalonStatus.subscriptionExpired
            : SalonStatus.fromString(
                salonAttributes['status'] ?? 'active',
              );

    return Salon(
      id: map['data']['id'].toString(),
      name: salonAttributes['name'],
      status: status,
      weekDays: (salonAttributes['working_hours'] is List<dynamic>)
          ? (salonAttributes['working_hours'] as List<dynamic>)
              .map<WeekDay>(
                (e) => WeekDay.fromMapLocal(e as Map<String, dynamic>),
              )
              .toList()
              .cast<WeekDay>()
          : (((salonAttributes['working_hours']
                          as Map<dynamic, dynamic>?)?['opening_hours']
                      as Map<dynamic, dynamic>?) ??
                  <dynamic, dynamic>{})
              .map<dynamic, WeekDay>(
                (key, value) {
                  WeekDay weekDay = WeekDay.fromString(
                    dayName: key,
                    periods: value as List<dynamic>,
                  );

                  // Set opening status
                  weekDay = weekDay.copyWith(
                    isOpen: salonAttributes['working_hours']['opening_days']
                        [key],
                  );

                  return MapEntry<dynamic, WeekDay>(
                    key,
                    weekDay,
                  );
                },
              )
              .values
              .toList(),
      imagePath: salonAttributes['image'],
      commercialRegisterUrl: salonAttributes['commercial_register'],
      specialists: (salonRelationships['users']['data'] as List<dynamic>)
          .map<String>(
            (e) => e['id'].toString(),
          )
          .toList(),
      services: (salonRelationships['services']['data'] as List<dynamic>)
          .map<String>(
            (e) => e['id'].toString(),
          )
          .toList(),
      servicesPackages:
          (salonRelationships['packages']['data'] as List<dynamic>)
              .map<String>(
                (e) => e['id'].toString(),
              )
              .toList(),
      placeGeometry: salonAttributes.containsKey('location') &&
              salonAttributes['location'].isNotEmpty
          ? PlaceGeometry.fromString(
              salonAttributes['location'],
            )
          : null,
      subscription: subscription,
    );
  }
}
