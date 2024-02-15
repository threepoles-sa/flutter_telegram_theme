// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'salon.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Salon _$SalonFromJson(Map<String, dynamic> json) => Salon(
      name: json['name'] as String,
      imagePath: json['imagePath'] as String,
      isAvailable: json['isAvailable'] as bool,
      phoneNumber: json['phoneNumber'] as String,
      placeGeometry: json['placeGeometry'] == null
          ? null
          : PlaceGeometry.fromJson(
              json['placeGeometry'] as Map<String, dynamic>,
            ),
      specialists: (json['specialists'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      weekDays: (json['weekDays'] as List<dynamic>)
          .map((e) => WeekDay.fromJson(e as String))
          .toList(),
      reservationWeekDays: (json['reservationWeekDays'] as List<dynamic>?)
          ?.map((e) => ReservationWeekDay.fromJson(e as String))
          .toList(),
      commercialRegisterUrl: json['commercialRegisterUrl'] as String,
      lastOrder: json['lastOrder'] as int,
      isUserSetup: json['isUserSetup'] as bool,
      id: json['id'] as String?,
      email: json['email'] as String?,
      birthday: json['birthday'] as String?,
      disableCustomerInfoInput:
          json['disableCustomerInfoInput'] as bool? ?? false,
      enableBookWithoutService:
          json['enableBookWithoutService'] as bool? ?? true,
      canSwitch: json['canSwitch'] as bool? ?? false,
      switchPassword: json['switchPassword'] as String?,
      tax: (json['tax'] as num?)?.toDouble() ?? 0.0,
      autoCheckTax: json['autoCheckTax'] as bool? ?? false,
      quickLoginDevice: json['quickLoginDevice'] as String?,
    );

Map<String, dynamic> _$SalonToJson(Salon instance) => <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'name': instance.name,
      'imagePath': instance.imagePath,
      'isAvailable': instance.isAvailable,
      'phoneNumber': instance.phoneNumber,
      'commercialRegisterUrl': instance.commercialRegisterUrl,
      'placeGeometry': instance.placeGeometry,
      'specialists': instance.specialists,
      'weekDays': instance.weekDays,
      'reservationWeekDays': instance.reservationWeekDays,
      'lastOrder': instance.lastOrder,
      'isUserSetup': instance.isUserSetup,
      'birthday': instance.birthday,
      'disableCustomerInfoInput': instance.disableCustomerInfoInput,
      'enableBookWithoutService': instance.enableBookWithoutService,
      'canSwitch': instance.canSwitch,
      'switchPassword': instance.switchPassword,
      'tax': instance.tax,
      'autoCheckTax': instance.autoCheckTax,
      'quickLoginDevice': instance.quickLoginDevice,
    };
