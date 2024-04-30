import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/subscription_record.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/models/week_day.dart';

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

@JsonSerializable()
class Salon {
  final String? id;
  final SalonStatus status;
  final String? email;
  final String name;
  final String? imagePath;
  final String? commercialRegisterUrl;
  PlaceGeometry? placeGeometry;
  final List<String> specialists;
  final List<String> services;
  final List<String> servicesPackages;
  final List<WeekDay> weekDays;
  final SubscriptionRecord? subscription;

  Salon({
    required this.name,
    required this.specialists,
    required this.services,
    required this.servicesPackages,
    required this.weekDays,
    this.status = SalonStatus.active,
    this.placeGeometry,
    this.id,
    this.imagePath,
    this.commercialRegisterUrl,
    this.email,
    this.subscription,
  });

  Salon copyWith({
    String? id,
    String? email,
    String? name,
    String? imagePath,
    String? phoneNumber,
    String? commercialRegisterUrl,
    SalonStatus? status,
    PlaceGeometry? placeGeometry,
    List<String>? specialists,
    List<String>? services,
    List<String>? servicesPackages,
    List<WeekDay>? weekDays,
    bool? isUserSetup,
    SubscriptionRecord? subscription,
  }) =>
      Salon(
        id: id ?? this.id,
        email: email ?? this.email,
        name: name ?? this.name,
        imagePath: imagePath ?? this.imagePath,
        status: status ?? this.status,
        placeGeometry: placeGeometry ?? this.placeGeometry,
        specialists: specialists ?? this.specialists,
        services: services ?? this.services,
        servicesPackages: servicesPackages ?? this.servicesPackages,
        weekDays: weekDays ?? this.weekDays,
        commercialRegisterUrl:
            commercialRegisterUrl ?? this.commercialRegisterUrl,
        subscription: subscription ?? this.subscription,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'status': status.value,
        'name': name,
        'email': email,
        'image_path': imagePath,
        'place_geometry': placeGeometry?.toJson(),
        'specialists': specialists,
        'week_days': weekDays.map((WeekDay x) => x.toMap()).toList(),
        'commercial_register_url': commercialRegisterUrl,
        'services': services,
        'services_packages': servicesPackages,
        'subscription': subscription?.toJson() ?? <String, dynamic>{},
      };

  factory Salon.fromMap(
    Map<String, dynamic>? map,
  ) =>
      Salon(
        id: map?['id'],
        status: SalonStatus.fromString(map?['status'] ?? 'active'),
        email: map?['email'],
        name: map?['name'] ?? '',
        imagePath: map?['image_path'] ?? '',
        commercialRegisterUrl: map?['commercial_register_url'] ?? '',
        placeGeometry: PlaceGeometry.fromJson(map?['place_geometry']),
        specialists: List<String>.from(
          map?['specialists'] ?? const Iterable<User>.empty(),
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

  Map<String, dynamic> toJson() => _$SalonToJson(this);

  factory Salon.fromJson(Map<String, dynamic> source) =>
      _$SalonFromJson(source);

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

  @override
  String toString() =>
      'Salon(id: $id, status: $status, email: $email, name: $name, imagePath: $imagePath, commercialRegisterUrl: $commercialRegisterUrl, placeGeometry: $placeGeometry, specialists: $specialists, services: $services, servicesPackages: $servicesPackages, weekDays: $weekDays, subscription: $subscription)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is Salon &&
        other.name == name &&
        email == other.email &&
        other.imagePath == imagePath &&
        other.placeGeometry == placeGeometry &&
        other.specialists == specialists &&
        other.services == services &&
        other.servicesPackages == servicesPackages &&
        other.weekDays == weekDays &&
        other.status == status &&
        other.subscription == subscription &&
        listEquals(other.specialists, specialists) &&
        listEquals(other.weekDays, weekDays);
  }

  @override
  int get hashCode =>
      name.hashCode ^
      imagePath.hashCode ^
      email.hashCode ^
      placeGeometry.hashCode ^
      specialists.hashCode ^
      services.hashCode ^
      servicesPackages.hashCode ^
      weekDays.hashCode ^
      status.hashCode ^
      subscription.hashCode ^
      specialists.hashCode ^
      status.hashCode ^
      weekDays.hashCode;
}
