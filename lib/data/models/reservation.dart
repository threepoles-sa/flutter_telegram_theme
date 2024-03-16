import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

enum ReservationStatus {
  /// The reservation is still not completed or canceled.
  active,

  /// The reservation is completed.
  completed,

  /// The reservation is canceled.
  canceled,

  /// The reservation is deleted after completion.
  deleted;

  bool get isActive => this == ReservationStatus.active;

  bool get isCompleted => this == ReservationStatus.completed;

  bool get isCanceled => this == ReservationStatus.canceled;

  bool get isDeleted => this == ReservationStatus.deleted;

  factory ReservationStatus.from(String status) {
    switch (status) {
      case 'active':
        return ReservationStatus.active;
      case 'completed':
        return ReservationStatus.completed;
      case 'canceled':
        return ReservationStatus.canceled;
      case 'deleted':
        return ReservationStatus.deleted;
      default:
        return ReservationStatus.active;
    }
  }
}

class Reservation extends Equatable {
  /// Unique id of the reservation in the database.
  final String id;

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

  /// The services that the client will receive.
  final List<String> servicesIds;

  /// The services package that the client will receive.
  /// [ServicesPackage] is a group of [Service] that are offered as a package.
  final List<String> servicesPackageIds;

  /// The time when the reservation was created.
  final DateTime timeCreated;

  /// The payment method used by the client.
  final String paymentMethod;

  /// The id of the user who created the reservation.
  final String createdBy;

  final ReservationStatus status;

  final String? clientId;

  bool isLate() => startTime.isBefore(DateTime.now());

//<editor-fold desc="Data Methods">
  const Reservation({
    required this.id,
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
    required this.servicesIds,
    required this.servicesPackageIds,
    required this.timeCreated,
    required this.paymentMethod,
    required this.createdBy,
    this.clientId,
    this.status = ReservationStatus.active,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reservation &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          specialistId == other.specialistId &&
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
          servicesIds == other.servicesIds &&
          servicesPackageIds == other.servicesPackageIds &&
          timeCreated == other.timeCreated &&
          paymentMethod == other.paymentMethod &&
          createdBy == other.createdBy &&
          clientId == other.clientId &&
          status == other.status);

  @override
  int get hashCode =>
      id.hashCode ^
      specialistId.hashCode ^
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
      servicesIds.hashCode ^
      servicesPackageIds.hashCode ^
      timeCreated.hashCode ^
      paymentMethod.hashCode ^
      createdBy.hashCode ^
      clientId.hashCode ^
      status.hashCode;

  String toJson() => jsonEncode(toMap());

  String fromJson(String source) => jsonDecode(source);

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'specialist_id': specialistId,
        'closing_cause': closingCause,
        'total_price_cash': totalPriceCash,
        'total_price_credit': totalPriceCredit,
        'total_price': totalPrice,
        'actual_price': actualPrice,
        'discount': discount,
        'total_tax': totalTax,
        'tax': tax,
        'services': servicesIds,
        'services_package': servicesPackageIds,
        'payment_method': paymentMethod,
        'date': DateTimeUtilities.dateTimeAsIs(date).toString(),
        'created_by': createdBy.toString(),
        'start_time': startTime.toString(),
        'finish_time': finishTime.toString(),
        'create_time': timeCreated.toString(),
        'status': status.toString(),
        'client_id': clientId,
      };

  factory Reservation.fromMap(Map<String, dynamic> map) => Reservation(
        id: map['id'],
        specialistId: map['specialist_id'],
        // userId: map['user_id'] ?? '',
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
        timeCreated: map['create_time'].toDate(),
        servicesIds: List<String>.from(
          map['services'] ?? const Iterable<String>.empty(),
        ),
        servicesPackageIds: List<String>.from(
          map['services_package'] ?? const Iterable<String>.empty(),
        ),
        paymentMethod: map['payment_method'] ?? 'cash',
        createdBy: map['created_by'],
        status: ReservationStatus.from(map['status']),
        clientId: map['client_id'],
      );

//</editor-fold>

  @override
  List<Object?> get props => <Object?>[
        id,
        specialistId,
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
        servicesIds,
        servicesPackageIds,
        timeCreated,
        paymentMethod,
        createdBy,
        clientId,
        status,
      ];

  Reservation copyWith({
    String? id,
    String? specialistId,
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
    List<String>? servicesIds,
    List<String>? servicesPackageIds,
    DateTime? timeCreated,
    String? paymentMethod,
    String? createdBy,
    String? clientId,
    ReservationStatus? status,
  }) =>
      Reservation(
        id: id ?? this.id,
        specialistId: specialistId ?? this.specialistId,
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
        servicesIds: servicesIds ?? this.servicesIds,
        servicesPackageIds: servicesPackageIds ?? this.servicesPackageIds,
        timeCreated: timeCreated ?? this.timeCreated,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        createdBy: createdBy ?? this.createdBy,
        clientId: clientId ?? this.clientId,
        status: status ?? this.status,
      );
}
