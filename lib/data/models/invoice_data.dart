import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user.dart';

class InvoiceData {
  final String salonName;
  final String creatorName;
  final Reservation reservation;
  final List<Service> services;
  final List<ServicesPackage> servicesPackages;
  final User user;

  InvoiceData({
    required this.salonName,
    required this.creatorName,
    required this.reservation,
    required this.services,
    required this.servicesPackages,
    required this.user,
  });

  @override
  String toString() =>
      'InvoiceData{salonName: $salonName, creatorName: $creatorName, reservation: $reservation, user: $user}';

  Map<String, dynamic> toMap() => <String, dynamic>{
        'salonName': salonName,
        'creatorName': creatorName,
        'reservation': reservation,
        'services': services,
        'servicesPackages': servicesPackages,
        'user': user,
      };

  factory InvoiceData.fromMap(Map<String, dynamic> map) => InvoiceData(
        salonName: map['salonName'] as String,
        creatorName: map['creatorName'] as String,
        reservation: map['reservation'] as Reservation,
        services: map['services'] as List<Service>,
        servicesPackages: map['servicesPackages'] as List<ServicesPackage>,
        user: map['user'] as User,
      );
}
