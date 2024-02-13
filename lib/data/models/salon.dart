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
  final bool isAvailable;
  final String phoneNumber;
  final String commercialRegisterUrl;
  final PlaceGeometry? placeGeometry;
  final List<String> specialists;
  final List<WeekDay> weekDays;
  final List<ReservationWeekDay>? reservationWeekDays;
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
    required this.reservationWeekDays,
    required this.commercialRegisterUrl,
    required this.lastOrder,
    required this.isUserSetup,
    this.id,
    this.email,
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
    String? email,
    String? name,
    String? imagePath,
    bool? isAvailable,
    String? phoneNumber,
    String? commercialRegisterUrl,
    PlaceGeometry? placeGeometry,
    List<String>? specialists,
    List<WeekDay>? weekDays,
    List<ReservationWeekDay>? reservationWeekDays,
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
        email: email ?? this.email,
        name: name ?? this.name,
        imagePath: imagePath ?? this.imagePath,
        isAvailable: isAvailable ?? this.isAvailable,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        placeGeometry: placeGeometry ?? this.placeGeometry,
        specialists: specialists ?? this.specialists,
        weekDays: weekDays ?? this.weekDays,
        reservationWeekDays: reservationWeekDays ?? this.reservationWeekDays,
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
        'email': email,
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
        'reservation_week_days': reservationWeekDays
                ?.map((ReservationWeekDay e) => e.toJson())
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
        email: map?['email'],
        name: map?['name'] ?? '',
        imagePath: map?['image_path'] ?? '',
        isAvailable: map?['is_available'] ?? true,
        phoneNumber: map?['phone_number'] ?? '',
        commercialRegisterUrl: map?['commercial_register_url'] ?? '',
        placeGeometry: PlaceGeometry.fromJson(map?['place_geometry']),
        specialists: List<String>.from(
          map?['specialists'] ?? const Iterable<User>.empty(),
        ),
        lastOrder: map?['last_order'] ?? 0,
        weekDays: List<WeekDay>.from(
          map?['week_days']?.map((x) => WeekDay.fromMap(x)) ??
              const Iterable<WeekDay>.empty(),
        ),
        reservationWeekDays: List<ReservationWeekDay>.from(
          map?['week_days']
                  ?.map((e) => ReservationWeekDay.fromMap(e))
                  .toList() ??
              const Iterable<ReservationWeekDay>.empty(),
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
        email == other.email &&
        other.imagePath == imagePath &&
        other.isAvailable == isAvailable &&
        other.phoneNumber == phoneNumber &&
        other.placeGeometry == placeGeometry &&
        other.enableBookWithoutService == enableBookWithoutService &&
        other.disableCustomerInfoInput == disableCustomerInfoInput &&
        other.lastOrder == lastOrder &&
        other.specialists == specialists &&
        other.weekDays == weekDays &&
        other.reservationWeekDays == reservationWeekDays &&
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
      email.hashCode ^
      isAvailable.hashCode ^
      phoneNumber.hashCode ^
      placeGeometry.hashCode ^
      specialists.hashCode ^
      lastOrder.hashCode ^
      enableBookWithoutService.hashCode ^
      disableCustomerInfoInput.hashCode ^
      weekDays.hashCode ^
      reservationWeekDays.hashCode ^
      isUserSetup.hashCode ^
      birthday.hashCode ^
      canSwitch.hashCode ^
      switchPassword.hashCode ^
      tax.hashCode ^
      autoCheckTax.hashCode ^
      quickLoginDevice.hashCode;
}
