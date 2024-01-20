import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/models/appointment_week_day.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/specialist.dart';
import 'package:salon_template/data/models/week_day.dart';

part 'salon.g.dart';

@JsonSerializable()
class Salon {
  final String? id;
  final String name;
  final String imagePath;
  final bool isAvailable;
  final String phoneNumber;
  final String commercialRegisterUrl;
  final PlaceGeometry? placeGeometry;
  final List<String> specialists;
  final List<WeekDay> weekDays;
  final List<AppointmentWeekDay>? appointmentWeekDays;
  final int lastOrder;
  final bool isUserSetup;
  final String? birthday;
  Map<String, bool>? salonSettings;

  Salon({
    required this.name,
    required this.imagePath,
    required this.isAvailable,
    required this.phoneNumber,
    required this.placeGeometry,
    required this.specialists,
    required this.weekDays,
    required this.appointmentWeekDays,
    required this.commercialRegisterUrl,
    required this.lastOrder,
    required this.isUserSetup,
    this.id,
    this.birthday,
    Map<String, bool>? salonSettings,
  }) {
    this.salonSettings = salonSettings ??
        <String, bool>{
          AppStrings.disableCustomerInfoInputKey: false,
          AppStrings.bookWithoutServiceKey: true,
        };
  }

  Salon copyWith({
    String? id,
    String? name,
    String? imagePath,
    bool? isAvailable,
    String? phoneNumber,
    String? commercialRegisterUrl,
    PlaceGeometry? placeGeometry,
    List<String>? specialists,
    List<WeekDay>? weekDays,
    List<AppointmentWeekDay>? appointmentWeekDays,
    bool? isUserSetup,
    int? lastOrder,
    String? birthday,
    Map<String, bool>? salonSettings,
  }) =>
      Salon(
        id: id ?? this.id,
        name: name ?? this.name,
        imagePath: imagePath ?? this.imagePath,
        isAvailable: isAvailable ?? this.isAvailable,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        placeGeometry: placeGeometry ?? this.placeGeometry,
        specialists: specialists ?? this.specialists,
        weekDays: weekDays ?? this.weekDays,
        appointmentWeekDays: appointmentWeekDays ?? this.appointmentWeekDays,
        commercialRegisterUrl:
            commercialRegisterUrl ?? this.commercialRegisterUrl,
        isUserSetup: isUserSetup ?? this.isUserSetup,
        birthday: birthday ?? this.birthday,
        lastOrder: lastOrder ?? this.lastOrder,
        salonSettings: salonSettings ?? this.salonSettings,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'name': name,
        'image_path': imagePath,
        'is_available': isAvailable,
        'phone_number': phoneNumber,
        'place_geometry': placeGeometry?.toJson(),
        'specialists': specialists,
        'week_days': weekDays.map((WeekDay x) => x.toMap()).toList(),
        'commercial_register_url': commercialRegisterUrl,
        'last_order': lastOrder,
        'is_user_setup': isUserSetup,
        'birthday': birthday,
        'salon_settings': salonSettings,
      };

  factory Salon.fromMap(
    Map<String, dynamic>? map,
  ) =>
      Salon(
        id: map?['id'],
        name: map?['name'] ?? '',
        imagePath: map?['image_path'] ?? '',
        isAvailable: map?['is_available'] ?? true,
        phoneNumber: map?['phone_number'] ?? '',
        commercialRegisterUrl: map?['commercial_register_url'] ?? '',
        placeGeometry: PlaceGeometry.fromJson(map?['place_geometry']),
        specialists: List<String>.from(
          map?['specialists'] ?? const Iterable<Specialist>.empty(),
        ),
        lastOrder: map?['last_order'] ?? 0,
        weekDays: List<WeekDay>.from(
          map?['week_days']?.map((x) => WeekDay.fromMap(x)) ??
              const Iterable<WeekDay>.empty(),
        ),
        appointmentWeekDays: List<AppointmentWeekDay>.from(
          map?['week_days']
                  ?.map((e) => AppointmentWeekDay.fromMap(e))
                  .toList() ??
              const Iterable<AppointmentWeekDay>.empty(),
        ),
        isUserSetup: map?['is_user_setup'] ?? false,
        birthday: map?['birthday'],
        salonSettings: map?['salon_settings'] != null
            ? Map<String, bool>.from(map?['salon_settings'])
            : null,
      );

  Map<String, dynamic> toJson() => _$SalonToJson(this);

  factory Salon.fromJson(Map<String, dynamic> source) =>
      _$SalonFromJson(source);

  bool get enableBookWithoutService =>
      salonSettings![AppStrings.bookWithoutServiceKey] ?? true;

  bool get disableCustomerInfoInput =>
      salonSettings![AppStrings.disableCustomerInfoInputKey] ?? false;

  @override
  String toString() =>
      'Salon(\nname: $name,\n imagePath: $imagePath,\n isAvailable: $isAvailable,\n phoneNumber: $phoneNumber,\n placeGeometry: $placeGeometry,\n specialists: $specialists,\n weekDays: ${weekDays.map((WeekDay e) => "$e\n")}\n)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is Salon &&
        other.name == name &&
        other.imagePath == imagePath &&
        other.isAvailable == isAvailable &&
        other.phoneNumber == phoneNumber &&
        other.placeGeometry == placeGeometry &&
        other.salonSettings == salonSettings &&
        other.lastOrder == lastOrder &&
        listEquals(other.specialists, specialists) &&
        listEquals(other.weekDays, weekDays);
  }

  @override
  int get hashCode =>
      name.hashCode ^
      imagePath.hashCode ^
      isAvailable.hashCode ^
      phoneNumber.hashCode ^
      placeGeometry.hashCode ^
      specialists.hashCode ^
      lastOrder.hashCode ^
      salonSettings.hashCode ^
      weekDays.hashCode;
}
