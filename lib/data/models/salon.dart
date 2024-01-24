import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';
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
  final bool disableCustomerInfoInput;
  final bool enableBookWithoutService;
  bool canSwitch;
  String? switchPassword;
  final double tax;
  final bool autoCheckTax;
  String? quickLoginDevice;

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
    this.disableCustomerInfoInput = false,
    this.enableBookWithoutService = true,
    this.canSwitch = false,
    this.switchPassword,
    this.tax = 0.0,
    this.autoCheckTax = false,
    this.quickLoginDevice,
  });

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
    bool? disableCustomerInfoInput,
    bool? enableBookWithoutService,
    bool? canSwitch,
    String? switchPassword,
    double? tax,
    bool? autoCheckTax,
    String? quickLoginDevice,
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
        disableCustomerInfoInput:
            disableCustomerInfoInput ?? this.disableCustomerInfoInput,
        enableBookWithoutService:
            enableBookWithoutService ?? this.enableBookWithoutService,
        canSwitch: canSwitch ?? this.canSwitch,
        switchPassword: switchPassword ?? this.switchPassword,
        tax: tax ?? this.tax,
        autoCheckTax: autoCheckTax ?? this.autoCheckTax,
        quickLoginDevice: quickLoginDevice ?? this.quickLoginDevice,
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
        'enable_book_without_service': enableBookWithoutService,
        'disable_customer_info_input': disableCustomerInfoInput,
        'appointment_week_days': appointmentWeekDays
                ?.map((AppointmentWeekDay e) => e.toJson())
                .toList() ??
            <Map<String, String>>[],
        'can_switch': canSwitch,
        'switch_password': switchPassword,
        'tax': tax,
        'auto_check_tax': autoCheckTax,
        'quick_login_device': quickLoginDevice,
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
        disableCustomerInfoInput: map?['disable_customer_info_input'] ?? false,
        enableBookWithoutService: map?['enable_book_without_service'] ?? true,
        canSwitch: map?['can_switch'] ?? false,
        switchPassword: map?['switch_password'],
        tax: map?['tax'] ?? 0.0,
        autoCheckTax: map?['auto_check_tax'] ?? false,
        quickLoginDevice: map?['quick_login_device'],
      );

  Map<String, dynamic> toJson() => _$SalonToJson(this);

  factory Salon.fromJson(Map<String, dynamic> source) =>
      _$SalonFromJson(source);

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
        other.enableBookWithoutService == enableBookWithoutService &&
        other.disableCustomerInfoInput == disableCustomerInfoInput &&
        other.lastOrder == lastOrder &&
        other.specialists == specialists &&
        other.weekDays == weekDays &&
        other.appointmentWeekDays == appointmentWeekDays &&
        other.isUserSetup == isUserSetup &&
        other.birthday == birthday &&
        other.canSwitch == canSwitch &&
        other.switchPassword == switchPassword &&
        other.tax == tax &&
        other.autoCheckTax == autoCheckTax &&
        other.quickLoginDevice == quickLoginDevice &&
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
      enableBookWithoutService.hashCode ^
      disableCustomerInfoInput.hashCode ^
      weekDays.hashCode ^
      appointmentWeekDays.hashCode ^
      isUserSetup.hashCode ^
      birthday.hashCode ^
      canSwitch.hashCode ^
      switchPassword.hashCode ^
      tax.hashCode ^
      autoCheckTax.hashCode ^
      quickLoginDevice.hashCode;
}
