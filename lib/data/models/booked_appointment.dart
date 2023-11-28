import 'dart:convert';
import 'package:equatable/equatable.dart';

import 'package:salon_template/utilities/date_time_utils.dart';

class BookedAppointment extends Equatable {
  final int appointmentId;
  final String? specialistId;
  final DateTime? date;
  final DateTime? startTime;
  final DateTime? finishTime;

  const BookedAppointment({
    required this.appointmentId,
    this.specialistId,
    this.date,
    this.startTime,
    this.finishTime,
  });

  factory BookedAppointment.fromMap(Map<String, dynamic> data) =>
      BookedAppointment(
        appointmentId: data['appointment_id'] ?? 0,
        date: data['date'],
        startTime: data['start_time'],
        finishTime: data['finish_time'],
        specialistId: data['specialist_id'] ?? 0,
      );

  factory BookedAppointment.fromMapLocal(Map<String, dynamic> data) =>
      BookedAppointment(
        appointmentId: data['appointment_id'] ?? 0,
        date: DateTime.parse(data['date']),
        startTime: DateTime.parse(data['start_time']),
        finishTime: DateTime.parse(data['finish_time']),
        specialistId: data['specialist_id'],
      );

  factory BookedAppointment.fromJson(String data) =>
      BookedAppointment.fromMap(jsonDecode(data));

  Map<String, dynamic> toJson() => <String, dynamic>{
        'appointment_id': appointmentId,
        'date': DateTimeUtilities.dateTimeAsIs(date),
        'start_time': DateTimeUtilities.dateTimeAsIs(startTime),
        'finish_time': DateTimeUtilities.dateTimeAsIs(finishTime),
        'specialist_id': specialistId,
      };

  @override
  String toString() =>
      'BookedAppointment{appointmentId: $appointmentId, specialistId: $specialistId, date: $date, startTime: $startTime, finishTime: $finishTime}';

  @override
  List<Object?> get props =>
      <Object?>[appointmentId, specialistId, date, startTime, finishTime];
}
