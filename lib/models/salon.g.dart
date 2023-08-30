// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'salon.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Salon _$SalonFromJson(Map<String, dynamic> json) {
  return Salon(
    id: json['id'] as String?,
    name: json['name'] as String,
    imagePath: json['imagePath'] as String,
    isAvailable: json['isAvailable'] as bool,
    phoneNumber: json['phoneNumber'] as String,
    placeGeometry: PlaceGeometry.fromJson(json['placeGeometry'].toString()),
    specialists:
        (json['specialists'] as List<dynamic>).map((e) => e as String).toList(),
    weekDays: (json['weekDays'] as List<dynamic>).map((e) {
      return WeekDay.fromJson(e as String);
    }).toList(),
    appointmentWeekDays: (json['appointmentWeekDays'] as List<dynamic>?)
            ?.map((e) => AppointmentWeekDay.fromJson(e))
            .toList() ??
        [],
    commercialRegisterUrl: json['commercialRegisterUrl'] as String,
    lastOrder: json['lastOrder'] as int,
    isUserSetup: json['isUserSetup'] as bool,
    birthday: json['birthday'] as String?,
  );
}

Map<String, dynamic> _$SalonToJson(Salon instance) {
  List<String> weekDayJson = instance.weekDays
      .map((e) => jsonEncode(e.toMap(), toEncodable: (value) {
            return value.toString();
          }))
      .toList();
  List<String> appointmentWeekDayJson = instance.appointmentWeekDays
          ?.map((e) => jsonEncode(e.toJson(), toEncodable: (value) {
                return (value as DateTime).toString();
              }))
          .toList() ??
      [];

  return <String, dynamic>{
    'id': instance.id,
    'name': instance.name,
    'imagePath': instance.imagePath,
    'isAvailable': instance.isAvailable,
    'phoneNumber': instance.phoneNumber,
    'commercialRegisterUrl': instance.commercialRegisterUrl,
    'placeGeometry': {
      '"geohash"': '"${instance.placeGeometry.geohash}"',
      '"latitude"': '"${instance.placeGeometry.latitude ?? 24.774265}"',
      '"longitude"': '"${instance.placeGeometry.longitude ?? 46.738586}"'
    },
    'specialists': instance.specialists,
    'weekDays': weekDayJson,
    'appointmentWeekDays': appointmentWeekDayJson,
    'lastOrder': instance.lastOrder,
    'isUserSetup': instance.isUserSetup,
    'birthday': instance.birthday,
  };
}
