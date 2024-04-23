import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/client.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/referenceable_order_item.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/utilities/app_functions.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class Reservation extends Equatable {
  /// Unique id of the reservation in the database.
  final String id;

  /// Id of the specialist who will provide the service.
  final String? specialistId;

  /// The reason why the reservation was closed or canceled.
  final String? closingCause;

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

  /// The list of [ReferenceableOrderItem] that references the reservation's services & packages.
  ///
  final List<ReferenceableOrderItem> orderItems;

  /// The services that the client will receive.
  final List<Service> services;

  /// The services package that the client will receive.
  /// [ServicesPackage] is a group of [Service] that are offered as a package.
  final List<ServicesPackage> servicesPackage;

  /// The time when the reservation was created.
  final DateTime timeCreated;

  /// The payment method used by the client.
  final PaymentMethod paymentMethod;

  /// The id of the user who created the reservation.
  final String createdBy;

  final ElementStatus status;

  final Client? client;

  bool isLate() => startTime.isBefore(DateTime.now());

  int get notificationId => AppFunctions.extractNumbersFromString(id);

//<editor-fold desc="Data Methods">
  const Reservation({
    required this.id,
    required this.totalPriceCredit,
    required this.totalPriceCash,
    required this.totalTax,
    required this.startTime,
    required this.finishTime, // required this.date,
    required this.services,
    required this.servicesPackage,
    required this.timeCreated,
    required this.paymentMethod,
    required this.totalPrice,
    required this.actualPrice,
    required this.discount,
    required this.tax,
    required this.createdBy,
    this.orderItems = const <ReferenceableOrderItem>[],
    this.specialistId,
    this.closingCause,
    this.client,
    this.status = ElementStatus.active,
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
          // date == other.date &&
          services == other.services &&
          servicesPackage == other.servicesPackage &&
          timeCreated == other.timeCreated &&
          paymentMethod == other.paymentMethod &&
          createdBy == other.createdBy &&
          client == other.client &&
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
      // date.hashCode ^
      services.hashCode ^
      servicesPackage.hashCode ^
      timeCreated.hashCode ^
      paymentMethod.hashCode ^
      createdBy.hashCode ^
      client.hashCode ^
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
        'services': services,
        'services_package': servicesPackage,
        'payment_method': paymentMethod,
        // 'date': DateTimeUtilities.dateTimeAsIs(date).toString(),
        'created_by': createdBy.toString(),
        'start_time': startTime.toString(),
        'finish_time': finishTime.toString(),
        'create_time': timeCreated.toString(),
        'status': status.name,
        'client': client,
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
        // startTime: map['start_time'].toDate(),
        // finishTime: map['finish_time'].toDate(),
        // // date: map['date'].toDate(),
        // timeCreated: map['create_time'].toDate(),
        startTime: DateTime.tryParse(map['start_time']) ?? DateTime.now(),
        finishTime: DateTime.tryParse(map['finish_time']) ?? DateTime.now(),
        timeCreated: DateTime.tryParse(map['create_time']) ?? DateTime.now(),

        services: map['services'] != null
            ? List<Service>.from(
                map['services']?.map(
                      (x) => Service.fromJson(x),
                    ) ??
                    const Iterable<Service>.empty(),
              )
            : const <Service>[],

        servicesPackage: map['services_package'] != null
            ? List<ServicesPackage>.from(
                map['services_package']?.map(
                      (x) => ServicesPackage.fromJson(x),
                    ) ??
                    const Iterable<ServicesPackage>.empty(),
              )
            : const <ServicesPackage>[],
        paymentMethod: map['payment_method'] ?? 'cash',
        createdBy: map['created_by'],
        status: ElementStatus.fromString(map['status']),
        client: map['client'] == null ? null : Client.fromJson(map['client']),
      );

//</editor-fold>

  factory Reservation.fromResponse(Map<String, dynamic> map) {
    final Map<String, dynamic> reservationAttributes = map['attributes'];
    // final double actualPrice  = double.tryParse(
    //       reservationAttributes['total']?.toString() ?? '0.0',
    //     ) ??
    //     0.0;
    // final double totalPrice = double.tryParse(
    //       reservationAttributes['actual_price']?.toString() ?? '0.0',
    //     ) ??
    //     0.0;
    // final double discount = double.tryParse(
    //       reservationAttributes['discount_amount']?.toString() ?? '0.0',
    //     ) ??
    //     0.0;
    return Reservation(
      id: map['id'].toString(),
      specialistId: reservationAttributes['user_id'].toString(),
      createdBy: reservationAttributes['created_by_id']?.toString() ??
          reservationAttributes['user_id']?.toString() ??
          '',
      closingCause: reservationAttributes['closing_cause'] ?? '',
      totalPriceCredit: double.tryParse(
            reservationAttributes['CardPaymentTotal']?.toString() ?? '0.0',
          ) ??
          0.0,
      totalPriceCash: double.tryParse(
            reservationAttributes['CashPaymentTotal']?.toString() ?? '0.0',
          ) ??
          0.0,
      totalPrice: double.tryParse(
            reservationAttributes['amount']?.toString() ?? '0.0',
          ) ??
          0.0,
      actualPrice: double.tryParse(
            reservationAttributes['total']?.toString() ?? '0.0',
          ) ??
          0.0,
      discount: double.tryParse(
            reservationAttributes['discount_amount']?.toString() ?? '0.0',
          ) ??
          0.0,
      totalTax: double.tryParse(
            reservationAttributes['total_tax']?.toString() ?? '0.0',
          ) ??
          0.0,
      tax: double.tryParse(
            reservationAttributes['tax']?.toString() ?? '0.0',
          ) ??
          0.0,
      startTime: DateTimeUtils.fromServerDateTimeFormat(
        reservationAttributes['start_time'],
      ),
      finishTime: DateTimeUtils.fromServerDateTimeFormat(
        reservationAttributes['end_time'],
      ),
      // services: List<Service>.from(
      //   reservationAttributes['services'] ?? const Iterable<String>.empty(),
      // ),
      // servicesPackage: List<ServicesPackage>.from(
      //   reservationAttributes['services_package'] ??
      //       const Iterable<String>.empty(),
      // ),
      services: const <Service>[],
      servicesPackage: const <ServicesPackage>[],
      orderItems: List<ReferenceableOrderItem>.from(
        reservationAttributes['orderItems']?.map(
              (x) => ReferenceableOrderItem.fromResponse(x),
            ) ??
            const Iterable<ReferenceableOrderItem>.empty(),
      ),

      timeCreated: DateTimeUtils.fromServerDateTimeFormat(
        reservationAttributes['createdAt'],
      ),
      paymentMethod: PaymentMethod.fromString(
        reservationAttributes['payment_method']?.toString() ?? 'cash',
      ),
      status: ElementStatus.fromString(reservationAttributes['status']),
      client: reservationAttributes['client'] != null
          ? Client.fromJson(reservationAttributes['client'])
          : null,
    );
  }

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
        services,
        servicesPackage,
        timeCreated,
        paymentMethod,
        createdBy,
        client,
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
    // DateTime? date,
    List<Service>? services,
    List<ServicesPackage>? servicesPackage,
    DateTime? timeCreated,
    PaymentMethod? paymentMethod,
    String? createdBy,
    Client? client,
    ElementStatus? status,
    bool clearClient = false,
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
        // date: date ?? this.date,
        services: services ?? this.services,
        servicesPackage: servicesPackage ?? this.servicesPackage,
        timeCreated: timeCreated ?? this.timeCreated,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        createdBy: createdBy ?? this.createdBy,
        client: clearClient ? null : client ?? this.client,
        status: status ?? this.status,
      );

  @override
  String toString() =>
      'Reservation{id: $id, specialistId: $specialistId, closingCause: $closingCause, totalPriceCredit: $totalPriceCredit, totalPriceCash: $totalPriceCash, totalPrice: $totalPrice, actualPrice: $actualPrice, discount: $discount, totalTax: $totalTax, tax: $tax, startTime: $startTime, finishTime: $finishTime, orderItems: $orderItems, services: $services, servicesPackage: $servicesPackage, timeCreated: $timeCreated, paymentMethod: $paymentMethod, createdBy: $createdBy, status: $status, client: $client}';
}
