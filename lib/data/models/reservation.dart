import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class Reservation extends Equatable {
  /// Unique id of the reservation in the database.
  final String id;

  /// Number of the reservation in the salon.
  final int reservationId;
  final String salonId;
  final String salonImage;
  final String salonName;
  final PlaceGeometry salonPos;

  /// Id of the specialist who will provide the service.
  final String specialistId;

  /// The reason why the reservation was closed or canceled.
  final String closingCause;

  /// Total price of the reservation if the client pays with credit.
  final double totalPriceCredit;

  /// Total price of the reservation if the client pays with cash.
  final double totalPriceCash;

  /// Total price of the reservation, is the sum of the prices of the services.
  final double totalPrice;

  /// The final price of the reservation after applying the discount.
  final double actualPrice;

  /// The discount applied to the reservation.
  final double discount;

  /// The total tax applied to the reservation.
  final double totalTax;

  /// The tax percentage applied to the reservation.
  final double tax;

  /// The time when the reservation starts.
  final DateTime startTime;

  /// The time when the reservation ends.
  final DateTime finishTime;

  /// The date when the reservation will take place.
  final DateTime date;

  /// Refers to if the reservation is still not completed or canceled.
  final bool active;

  /// Refers to if the reservation is accepted by the salon.
  final bool isAccepted;

  /// Refers to if the reservation is canceled after completion.
  final bool isDeleted;

  /// The services that the client will receive.
  final List<Service> services;

  /// The services package that the client will receive.
  /// [ServicesPackage] is a group of [Service] that are offered as a package.
  final List<ServicesPackage> servicesPackage;

  /// The time when the reservation was created.
  final DateTime timeCreated;

  /// The payment method used by the client.
  final String paymentMethod;

  /// The id of the user who created the reservation.
  final String createdBy;

  final String? clientId;
  final String? clientName;
  final String? clientPhoneNumber;

  bool get isCreatedBySalon => createdBy == salonId || createdBy.isEmpty;

  bool isLate() => startTime.isBefore(DateTime.now());

  bool get isCancelled => !isAccepted && !active;

//<editor-fold desc="Data Methods">
  const Reservation({
    required this.id,
    required this.reservationId,
    required this.salonId,
    required this.salonImage,
    required this.salonName,
    required this.salonPos,
    required this.specialistId,
    required this.closingCause,
    required this.totalPriceCredit,
    required this.totalPriceCash,
    required this.totalPrice,
    required this.actualPrice,
    required this.discount,
    required this.totalTax,
    required this.tax,
    required this.startTime,
    required this.finishTime,
    required this.date,
    required this.active,
    required this.isAccepted,
    required this.isDeleted,
    required this.services,
    required this.servicesPackage,
    required this.timeCreated,
    required this.paymentMethod,
    required this.createdBy,
    this.clientId,
    this.clientName,
    this.clientPhoneNumber,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reservation &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          reservationId == other.reservationId &&
          salonId == other.salonId &&
          salonImage == other.salonImage &&
          salonName == other.salonName &&
          salonPos == other.salonPos &&
          specialistId == other.specialistId &&
          clientPhoneNumber == other.clientPhoneNumber &&
          closingCause == other.closingCause &&
          totalPriceCredit == other.totalPriceCredit &&
          totalPriceCash == other.totalPriceCash &&
          totalPrice == other.totalPrice &&
          actualPrice == other.actualPrice &&
          discount == other.discount &&
          totalTax == other.totalTax &&
          tax == other.tax &&
          startTime == other.startTime &&
          finishTime == other.finishTime &&
          date == other.date &&
          active == other.active &&
          isAccepted == other.isAccepted &&
          isDeleted == other.isDeleted &&
          services == other.services &&
          servicesPackage == other.servicesPackage &&
          timeCreated == other.timeCreated &&
          paymentMethod == other.paymentMethod &&
          createdBy == other.createdBy &&
          clientName == other.clientName);

  @override
  int get hashCode =>
      id.hashCode ^
      reservationId.hashCode ^
      salonId.hashCode ^
      salonImage.hashCode ^
      salonName.hashCode ^
      salonPos.hashCode ^
      specialistId.hashCode ^
      clientPhoneNumber.hashCode ^
      closingCause.hashCode ^
      totalPriceCredit.hashCode ^
      totalPriceCash.hashCode ^
      totalPrice.hashCode ^
      actualPrice.hashCode ^
      discount.hashCode ^
      totalTax.hashCode ^
      tax.hashCode ^
      startTime.hashCode ^
      finishTime.hashCode ^
      date.hashCode ^
      active.hashCode ^
      isAccepted.hashCode ^
      isDeleted.hashCode ^
      services.hashCode ^
      servicesPackage.hashCode ^
      timeCreated.hashCode ^
      paymentMethod.hashCode ^
      createdBy.hashCode ^
      clientName.hashCode;

  @override
  String toString() =>
      'Appointment{ id: $id, reservationId: $reservationId, salonId: $salonId, salonImage: $salonImage, salonName: $salonName, salonPos: $salonPos, specialistId: $specialistId, userPhoneNumber: $clientPhoneNumber, closingCause: $closingCause, totalPriceCredit: $totalPriceCredit, totalPriceCash: $totalPriceCash, totalPrice: $totalPrice, actualPrice: $actualPrice, discount: $discount, totalTax: $totalTax, tax: $tax, startTime: $startTime, finishTime: $finishTime, date: $date, active: $active, isAccepted: $isAccepted, isDeleted: $isDeleted, services: $services, servicesGroup: $servicesPackage, timeCreated: $timeCreated, paymentMethod: $paymentMethod, createdBy: $createdBy, userName: $clientName,}';

  Reservation copyWith({
    String? id,
    int? reservationId,
    String? salonId,
    String? salonImage,
    String? salonName,
    PlaceGeometry? salonPos,
    String? specialistId,
    String? userPhoneNumber,
    String? closingCause,
    double? totalPriceCredit,
    double? totalPriceCash,
    double? totalPrice,
    double? actualPrice,
    double? discount,
    double? totalTax,
    double? tax,
    DateTime? startTime,
    DateTime? finishTime,
    DateTime? date,
    bool? active,
    bool? isAccepted,
    bool? isDeleted,
    List<Service>? services,
    List<ServicesPackage>? servicesGroup,
    DateTime? timeCreated,
    String? paymentMethod,
    String? createdBy,
    String? userName,
  }) =>
      Reservation(
        id: id ?? this.id,
        reservationId: reservationId ?? this.reservationId,
        salonId: salonId ?? this.salonId,
        salonImage: salonImage ?? this.salonImage,
        salonName: salonName ?? this.salonName,
        salonPos: salonPos ?? this.salonPos,
        specialistId: specialistId ?? this.specialistId,
        clientPhoneNumber: userPhoneNumber ?? clientPhoneNumber,
        closingCause: closingCause ?? this.closingCause,
        totalPriceCredit: totalPriceCredit ?? this.totalPriceCredit,
        totalPriceCash: totalPriceCash ?? this.totalPriceCash,
        totalPrice: totalPrice ?? this.totalPrice,
        actualPrice: actualPrice ?? this.actualPrice,
        discount: discount ?? this.discount,
        totalTax: totalTax ?? this.totalTax,
        tax: tax ?? this.tax,
        startTime: startTime ?? this.startTime,
        finishTime: finishTime ?? this.finishTime,
        date: date ?? this.date,
        active: active ?? this.active,
        isAccepted: isAccepted ?? this.isAccepted,
        isDeleted: isDeleted ?? this.isDeleted,
        services: services ?? this.services,
        servicesPackage: servicesGroup ?? servicesPackage,
        timeCreated: timeCreated ?? this.timeCreated,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        createdBy: createdBy ?? this.createdBy,
        clientName: userName ?? clientName,
      );

  String toJson() => jsonEncode(toMap());

  String fromJson(String source) => jsonDecode(source);

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'reservation_id': reservationId,
        'salon_id': salonId,
        'salon_image': salonImage,
        'salon_name': salonName,
        'salon_pos': salonPos.toJson(),
        'specialist_id': specialistId,
        'user_phone_number': clientPhoneNumber,
        // 'user_id': userId,
        'user_name': clientName,
        'closing_cause': closingCause,
        'total_price_cash': totalPriceCash,
        'total_price_credit': totalPriceCredit,
        'total_price': totalPrice,
        'actual_price': actualPrice,
        'discount': discount,
        'start_time': startTime,
        'finish_time': finishTime,
        'total_tax': totalTax,
        'tax': tax,
        'date': DateTimeUtilities.dateTimeAsIs(date),
        'active': active,
        'is_accepted': isAccepted,
        'is_deleted': isDeleted,
        'create_time': timeCreated,
        'services': services.map((Service x) => x.toMap()).toList(),
        'services_package':
            servicesPackage.map((ServicesPackage x) => x.toMap()).toList(),
        'payment_method': paymentMethod,
        'created_by': createdBy,
      };

  factory Reservation.fromMap(Map<String, dynamic> map) => Reservation(
        id: map['id'] as String,
        reservationId: int.tryParse(map['reservation_id'].toString()) ?? 0,
        salonId: map['salon_id'] ?? '',
        salonImage: map['salon_image'] ?? '',
        salonName: map['salon_name'] ?? '',
        salonPos: PlaceGeometry.fromJson(map['salon_pos']),
        specialistId: map['specialist_id'] ?? '',
        clientPhoneNumber: map['user_phone_number'] ?? '',
        // userId: map['user_id'] ?? '',
        clientName: map['user_name'] ?? '',
        closingCause: map['closing_cause'] ?? '',
        totalPriceCredit: map['total_price_credit']?.toDouble() ?? 0.0,
        totalPriceCash:
            (map['total_price_cash'] ?? map['total_price'] ?? map['avg_price'])
                    .toDouble() ??
                0.0,
        discount: (map['discount']?.toDouble() ?? 0) > 0
            ? map['discount']?.toDouble() * -1
            : map['discount']?.toDouble() ?? 0,
        totalPrice: (map['total_price'] ?? map['avg_price']).toDouble() ?? 0.0,
        actualPrice: map['actual_price']?.toDouble() ?? 0.0,
        tax: map['tax'] ?? 0.15,
        totalTax: map['total_tax'] ?? 0.0,
        startTime: map['start_time'].toDate(),
        finishTime: map['finish_time'].toDate(),
        date: map['date'].toDate(),
        active: map['active'] ?? false,
        isAccepted: map['is_accepted'] ?? false,
        isDeleted: map['is_deleted'] ?? false,
        timeCreated: map['create_time'].toDate(),
        services:
            List<Service>.from(map['services']?.map((x) => Service.fromMap(x))),
        servicesPackage: List<ServicesPackage>.from(
          map['services_package']?.map((x) => ServicesPackage.fromMap(x)) ??
              <ServicesPackage>[],
        ),
        paymentMethod: map['payment_method'] ?? 'cash',
        createdBy: map['created_by'] ?? '',
      );

//</editor-fold>

  @override
  List<Object?> get props => <Object?>[
        id,
        reservationId,
        salonId,
        salonImage,
        salonName,
        salonPos,
        specialistId,
        clientPhoneNumber,
        closingCause,
        totalPriceCredit,
        totalPriceCash,
        totalPrice,
        actualPrice,
        discount,
        totalTax,
        tax,
        startTime,
        finishTime,
        date,
        active,
        isAccepted,
        isDeleted,
        services,
        servicesPackage,
        timeCreated,
        paymentMethod,
        createdBy,
        clientName,
      ];
}
