import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class Appointment extends Equatable {
  final String id;
  final int appointmentId;
  final String salonId;
  final String salonImage;
  final String salonName;
  final PlaceGeometry salonPos;
  final String specialistId;
  final String userPhoneNumber;
  final String closingCause;
  final double totalPriceCredit;
  final double totalPriceCash;
  final double totalPrice;
  final double actualPrice;
  final double discount;
  final DateTime startTime;
  final DateTime finishTime;
  final DateTime date;
  final bool active;
  final bool isAccepted;
  final List<Service> services;
  final List<ServicesPackage> servicesGroup;
  final DateTime timeCreated;
  final String paymentMethod;

  // final String? userId;
  final String? userName;

  const Appointment({
    required this.id,
    required this.appointmentId,
    required this.salonId,
    required this.salonImage,
    required this.salonName,
    required this.salonPos,
    required this.specialistId,
    required this.closingCause,
    required this.totalPrice,
    required this.totalPriceCredit,
    required this.totalPriceCash,
    required this.actualPrice,
    required this.discount,
    required this.startTime,
    required this.finishTime,
    required this.date,
    required this.active,
    required this.isAccepted,
    required this.services,
    required this.servicesGroup,
    required this.timeCreated,
    required this.paymentMethod,
    required this.userPhoneNumber,
    // this.userId,
    this.userName,
  });

  Appointment copyWith({
    String? id,
    int? appointmentId,
    String? salonId,
    String? salonImage,
    String? salonName,
    PlaceGeometry? salonPos,
    String? specialistId,
    String? userPhoneNumber,
    // String? userId,
    String? userName,
    String? closingCause,
    double? totalPriceCredit,
    double? totalPriceCash,
    double? totalPrice,
    double? actualPrice,
    double? discount,
    DateTime? startTime,
    DateTime? finishTime,
    DateTime? date,
    bool? active,
    bool? isAccepted,
    List<Service>? services,
    DateTime? timeCreated,
    String? paymentMethod,
    List<ServicesPackage>? servicesGroup,
  }) =>
      Appointment(
        id: id ?? this.id,
        appointmentId: appointmentId ?? this.appointmentId,
        salonId: salonId ?? this.salonId,
        salonImage: salonImage ?? this.salonImage,
        salonName: salonName ?? this.salonName,
        salonPos: salonPos ?? this.salonPos,
        specialistId: specialistId ?? this.specialistId,
        userPhoneNumber: userPhoneNumber ?? this.userPhoneNumber,
        // userId: userId ?? this.userId,
        userName: userName ?? this.userName,
        closingCause: closingCause ?? this.closingCause,
        totalPriceCredit: totalPriceCredit ?? this.totalPriceCredit,
        totalPriceCash: totalPriceCash ?? this.totalPriceCash,
        totalPrice: totalPrice ?? this.totalPrice,
        actualPrice: actualPrice ?? this.actualPrice,
        startTime: startTime ?? this.startTime,
        finishTime: finishTime ?? this.finishTime,
        date: date ?? this.date,
        active: active ?? this.active,
        isAccepted: isAccepted ?? this.isAccepted,
        services: services ?? this.services,
        servicesGroup: servicesGroup ?? this.servicesGroup,
        timeCreated: timeCreated ?? this.timeCreated,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        discount: discount ?? this.discount,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'appointment_id': appointmentId,
        'salon_id': salonId,
        'salon_image': salonImage,
        'salon_name': salonName,
        'salon_pos': salonPos.toJson(),
        'specialist_id': specialistId,
        'user_phone_number': userPhoneNumber,
        // 'user_id': userId,
        'user_name': userName,
        'closing_cause': closingCause,
        'total_price_cash': totalPriceCash,
        'total_price_credit': totalPriceCredit,
        'total_price': totalPrice,
        'actual_price': actualPrice,
        'discount': discount,
        'start_time': startTime,
        'finish_time': finishTime,
        'date': DateTimeUtilities.dateTimeAsIs(date),
        'active': active,
        'is_accepted': isAccepted,
        'create_time': timeCreated,
        'services': services.map((Service x) => x.toMap()).toList(),
        'services_group':
            servicesGroup.map((ServicesPackage x) => x.toMap()).toList(),
        'payment_method': paymentMethod,
      };

  factory Appointment.fromMap(Map<String, dynamic> map, String id) =>
      Appointment(
        id: id,
        appointmentId: int.tryParse(map['appointment_id'].toString()) ?? 0,
        salonId: map['salon_id'] ?? '',
        salonImage: map['salon_image'] ?? '',
        salonName: map['salon_name'] ?? '',
        salonPos: PlaceGeometry.fromJson(map['salon_pos']),
        specialistId: map['specialist_id'] ?? '',
        userPhoneNumber: map['user_phone_number'] ?? '',
        // userId: map['user_id'] ?? '',
        userName: map['user_name'] ?? '',
        closingCause: map['closing_cause'] ?? '',
        totalPriceCredit: map['total_price_credit']?.toDouble() ?? 0.0,
        totalPriceCash:
            (map['total_price_cash'] ?? map['total_price'] ?? map['avg_price'])
                    .toDouble() ??
                0.0,
        discount: map['discount']?.toDouble() ?? 0.0,
        totalPrice: (map['total_price'] ?? map['avg_price']).toDouble() ?? 0.0,
        actualPrice: map['actual_price']?.toDouble() ?? 0.0,
        startTime: map['start_time'].toDate(),
        finishTime: map['finish_time'].toDate(),
        date: map['date'].toDate(),
        active: map['active'] ?? false,
        isAccepted: map['is_accepted'] ?? false,
        timeCreated: map['create_time'].toDate(),
        services: List<Service>.from(
          map['services']?.map(
            (Map<String, dynamic> x) => Service.fromMap(x),
          ),
        ),
        servicesGroup: List<ServicesPackage>.from(
          map['services_group']?.map(
                (Map<String, dynamic> x) => ServicesPackage.fromMap(x),
              ) ??
              <ServicesPackage>[],
        ),
        paymentMethod: map['payment_method'] ?? 'cash',
      );

  String toJson() => json.encode(toMap());

  bool isLate() => startTime.isBefore(DateTime.now());

// factory Appointment.fromJson(String source) =>
  //     Appointment.fromMap(json.decode(source,));

  @override
  String toString() =>
      'Appointment{id: $id, appointmentId: $appointmentId, salonId: $salonId, salonImage: $salonImage, salonName: $salonName, salonPos: $salonPos, specialistId: $specialistId, userPhoneNumber: $userPhoneNumber, closingCause: $closingCause, totalPriceCredit: $totalPriceCredit, totalPriceCash: $totalPriceCash, totalPrice: $totalPrice, startTime: $startTime, finishTime: $finishTime, date: $date, active: $active, isAccepted: $isAccepted,\nservicesGroup: $servicesGroup, timeCreated: $timeCreated, paymentMethod: $paymentMethod\nservices: $services,}';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Appointment &&
        other.id == id &&
        other.appointmentId == appointmentId &&
        other.salonId == salonId &&
        other.salonImage == salonImage &&
        other.salonName == salonName &&
        other.salonPos == salonPos &&
        other.specialistId == specialistId &&
        other.userPhoneNumber == userPhoneNumber &&
        // other.userId == userId &&
        other.userName == userName &&
        other.closingCause == closingCause &&
        other.totalPrice == totalPrice &&
        other.totalPriceCredit == totalPriceCredit &&
        other.totalPriceCash == totalPriceCash &&
        other.actualPrice == actualPrice &&
        other.discount == discount &&
        other.startTime == startTime &&
        other.finishTime == finishTime &&
        other.date == date &&
        other.timeCreated == timeCreated &&
        other.active == active &&
        other.isAccepted == isAccepted &&
        other.id == id &&
        other.paymentMethod == paymentMethod &&
        listEquals(other.services, services) &&
        listEquals(other.servicesGroup, servicesGroup);
  }

  @override
  int get hashCode =>
      appointmentId.hashCode ^
      salonId.hashCode ^
      id.hashCode ^
      salonImage.hashCode ^
      id.hashCode ^
      salonName.hashCode ^
      salonPos.hashCode ^
      specialistId.hashCode ^
      userPhoneNumber.hashCode ^
      closingCause.hashCode ^
      totalPrice.hashCode ^
      totalPriceCash.hashCode ^
      totalPriceCredit.hashCode ^
      actualPrice.hashCode ^
      startTime.hashCode ^
      finishTime.hashCode ^
      date.hashCode ^
      active.hashCode ^
      isAccepted.hashCode ^
      timeCreated.hashCode ^
      paymentMethod.hashCode ^
      services.hashCode ^
      servicesGroup.hashCode;

  @override
  List<Object?> get props => <Object?>[
        active,
        totalPrice,
        // userId,
        userName,
        userPhoneNumber,
        services,
        salonId,
        specialistId,
        startTime,
        finishTime,
        closingCause,
        startTime,
        date,
        appointmentId,
        id,
        salonImage,
        salonName,
        salonPos,
        paymentMethod,
        servicesGroup,
      ];
}
