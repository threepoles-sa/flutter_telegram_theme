import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/reservation_week_day.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/models/week_day.dart';

part 'salon.g.dart';

@JsonSerializable()
class Salon {
  final String? id;
  final String? email;
  final String name;
  final String imagePath;
  final String phoneNumber;
  final String commercialRegisterUrl;
  PlaceGeometry? placeGeometry;
  final List<String> specialists;
  final List<String> services;
  final List<String> servicesPackages;
  final List<WeekDay> weekDays;
  final int lastOrder;
  final bool isUserSetup;
  final String? birthday;

  Salon({
    required this.name,
    required this.imagePath,
    required this.phoneNumber,
    required this.placeGeometry,
    required this.specialists,
    required this.services,
    required this.servicesPackages,
    required this.weekDays,
    required this.commercialRegisterUrl,
    required this.lastOrder,
    required this.isUserSetup,
    this.id,
    this.email,
    this.birthday,
  });

  Salon copyWith({
    String? id,
    String? email,
    String? name,
    String? imagePath,
    String? phoneNumber,
    String? commercialRegisterUrl,
    PlaceGeometry? placeGeometry,
    List<String>? specialists,
    List<String>? services,
    List<String>? servicesPackages,
    List<WeekDay>? weekDays,
    bool? isUserSetup,
    int? lastOrder,
    String? birthday,
  }) =>
      Salon(
        id: id ?? this.id,
        email: email ?? this.email,
        name: name ?? this.name,
        imagePath: imagePath ?? this.imagePath,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        placeGeometry: placeGeometry ?? this.placeGeometry,
        specialists: specialists ?? this.specialists,
        services: services ?? this.services,
        servicesPackages: servicesPackages ?? this.servicesPackages,
        weekDays: weekDays ?? this.weekDays,
        commercialRegisterUrl:
            commercialRegisterUrl ?? this.commercialRegisterUrl,
        isUserSetup: isUserSetup ?? this.isUserSetup,
        birthday: birthday ?? this.birthday,
        lastOrder: lastOrder ?? this.lastOrder,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'email': email,
        'name': name,
        'image_path': imagePath,
        'phone_number': phoneNumber,
        'place_geometry': placeGeometry?.toJson(),
        'specialists': specialists,
        'week_days': weekDays.map((WeekDay x) => x.toMap()).toList(),
        'commercial_register_url': commercialRegisterUrl,
        'last_order': lastOrder,
        'is_user_setup': isUserSetup,
        'birthday': birthday,
      };

  factory Salon.fromMap(
    Map<String, dynamic>? map,
  ) =>
      Salon(
        id: map?['id'],
        email: map?['email'],
        name: map?['name'] ?? '',
        imagePath: map?['image_path'] ?? '',
        phoneNumber: map?['phone_number'] ?? '',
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
        lastOrder: map?['last_order'] ?? 0,
        weekDays: List<WeekDay>.from(
          map?['week_days']?.map((x) => WeekDay.fromMap(x)) ??
              const Iterable<WeekDay>.empty(),
        ),
        isUserSetup: map?['is_user_setup'] ?? false,
        birthday: map?['birthday'],
      );

  Map<String, dynamic> toJson() => _$SalonToJson(this);

  factory Salon.fromJson(Map<String, dynamic> source) =>
      _$SalonFromJson(source);

  factory Salon.fromServer(Map<String, dynamic> map) {
    final Map<String, dynamic> userAttributes =
        map['included'][0]['attributes'];
    final Map<String, dynamic> salonAttributes = map['data']['attributes'];
    final Map<String, dynamic> salonRelationships =
        map['data']['relationships'];
    return Salon(
      id: map['data']['id'].toString(),
      name: salonAttributes['name'],
      phoneNumber: userAttributes['phone'],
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
                (key, value) => MapEntry<dynamic, WeekDay>(
                  key,
                  WeekDay.fromString(
                    dayName: key,
                    periods: value as List<dynamic>,
                  ),
                ),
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
      isUserSetup: salonAttributes['is_user_setup'] ?? true,
      lastOrder: 0,
      placeGeometry: salonAttributes.containsKey('address_description') &&
              salonAttributes['address_description'].isNotEmpty
          ? PlaceGeometry.fromString(
              salonAttributes['address_description'],
            )
          : null,
    );
  }

  @override
  String toString() =>
      'Salon(\nname: $name,\n imagePath: $imagePath,\n phoneNumber: $phoneNumber,\n placeGeometry: $placeGeometry,\n specialists: $specialists,\n weekDays: ${weekDays.map((WeekDay e) => "$e\n")}\n)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is Salon &&
        other.name == name &&
        email == other.email &&
        other.imagePath == imagePath &&
        other.phoneNumber == phoneNumber &&
        other.placeGeometry == placeGeometry &&
        other.lastOrder == lastOrder &&
        other.specialists == specialists &&
        other.services == services &&
        other.servicesPackages == servicesPackages &&
        other.weekDays == weekDays &&
        other.isUserSetup == isUserSetup &&
        other.birthday == birthday &&
        listEquals(other.specialists, specialists) &&
        listEquals(other.weekDays, weekDays);
  }

  @override
  int get hashCode =>
      name.hashCode ^
      imagePath.hashCode ^
      email.hashCode ^
      phoneNumber.hashCode ^
      placeGeometry.hashCode ^
      specialists.hashCode ^
      services.hashCode ^
      servicesPackages.hashCode ^
      lastOrder.hashCode ^
      weekDays.hashCode ^
      isUserSetup.hashCode ^
      birthday.hashCode ^
      specialists.hashCode ^
      weekDays.hashCode;
}
