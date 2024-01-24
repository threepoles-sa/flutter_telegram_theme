import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/user.dart';

class InvoiceData {
  final String salonName;
  final String creatorName;
  final Reservation appointment;
  final User user;

  InvoiceData({
    required this.salonName,
    required this.creatorName,
    required this.appointment,
    required this.user,
  });

  @override
  String toString() =>
      'InvoiceData{salonName: $salonName, creatorName: $creatorName, appointment: $appointment, user: $user}';

  Map<String, dynamic> toMap() => <String, dynamic>{
        'salonName': salonName,
        'creatorName': creatorName,
        'appointment': appointment,
        'user': user,
      };

  factory InvoiceData.fromMap(Map<String, dynamic> map) => InvoiceData(
        salonName: map['salonName'] as String,
        creatorName: map['creatorName'] as String,
        appointment: map['appointment'] as Reservation,
        user: map['user'] as User,
      );
}
