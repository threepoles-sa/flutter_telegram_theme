
import 'appointment.dart';
import 'specialist.dart';

class InvoiceData {
  final String salonName;
  final String creatorName;
  final Appointment appointment;
  final Specialist specialist;

  InvoiceData({
    required this.salonName,
    required this.creatorName,
    required this.appointment,
    required this.specialist,
  });

  @override
  String toString() {
    return 'InvoiceData{salonName: $salonName, creatorName: $creatorName, appointment: $appointment, specialist: $specialist}';
  }

  Map<String, dynamic> toMap() {
    return {
      'salonName': salonName,
      'creatorName': creatorName,
      'appointment': appointment,
      'specialist': specialist,
    };
  }

  factory InvoiceData.fromMap(Map<String, dynamic> map) {
    return InvoiceData(
      salonName: map['salonName'] as String,
      creatorName: map['creatorName'] as String,
      appointment: map['appointment'] as Appointment,
      specialist: map['specialist'] as Specialist,
    );
  }
}
