import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class Appointment_Removed extends Equatable {
  final bool? active;
  final int? id;
  final String? docId;
  final double? totalPrice;
  final double? totalPriceCredit;
  final double? totalPriceCash;
  final double? actualPrice;
  final double? discount;
  final String? closingCause;
  final DateTime? createTime;
  final DateTime? date;
  final DateTime? finishTime;
  final String? salonId;
  final List<Service>? services;
  final bool? isAccepted;
  final String? specialistId;
  final DateTime? startTime;
  final String? userId;
  final String? userName;
  String? userPhoneNumber;
  final bool? waitList;
  final String? salonName;
  final String? salonImage;
  final Map<String, dynamic>? salonPos;
  final String? paymentMethod;
  List<ServicesPackage>? servicesGroup;

  Appointment_Removed({
    this.active,
    this.docId,
    this.salonImage,
    this.salonName,
    this.salonPos,
    this.id,
    this.totalPriceCredit,
    this.totalPriceCash,
    this.totalPrice,
    this.actualPrice,
    this.discount,
    this.closingCause,
    this.createTime,
    this.date,
    this.finishTime,
    this.salonId,
    this.services,
    this.specialistId,
    this.startTime,
    this.userId,
    this.userName,
    this.isAccepted,
    this.userPhoneNumber,
    this.waitList,
    this.paymentMethod,
    this.servicesGroup,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'appointment_id': id,
        'total_price': totalPrice,
        'total_price_cash': totalPriceCash,
        'total_price_credit': totalPriceCredit,
        'actual_price': actualPrice,
        'discount': discount,
        'active': active,
        'closing_cause': closingCause,
        'create_time': DateTimeUtilities.dateTimeAsIs(createTime),
        'date': DateTimeUtilities.dateTimeAsIs(date),
        'finish_time': DateTimeUtilities.dateTimeAsIs(finishTime),
        'salon_id': salonId,
        'services': services?.map((Service e) => e.toMap()).toList(),
        'services_group':
            servicesGroup?.map((ServicesPackage e) => e.toMap()).toList(),
        'specialist_id': specialistId,
        'start_time': DateTimeUtilities.dateTimeAsIs(startTime),
        'user_id': userId,
        'user_name': userName,
        'user_phone_number': userPhoneNumber,
        'wait_list': waitList,
        'salon_pos': salonPos,
        'is_accepted': isAccepted,
        'salon_image': salonImage,
        'salon_name': salonName,
        'payment_method': paymentMethod,
      };

  @override
  List<Object?> get props => <Object?>[
        active,
        totalPrice,
        userId,
        userName,
        userPhoneNumber,
        services,
        salonId,
        specialistId,
        startTime,
        finishTime,
        closingCause,
        createTime,
        date,
        waitList,
        id,
        salonImage,
        salonName,
        salonPos,
        paymentMethod,
        servicesGroup,
      ];
}
