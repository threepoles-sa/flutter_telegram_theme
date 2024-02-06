import 'dart:convert';
import 'package:equatable/equatable.dart';

import 'package:salon_template/utilities/date_time_utils.dart';

class BookedReservation extends Equatable {
  final int reservationId;
  final String? specialistId;
  final DateTime? date;
  final DateTime? startTime;
  final DateTime? finishTime;

  const BookedReservation({
    required this.reservationId,
    this.specialistId,
    this.date,
    this.startTime,
    this.finishTime,
  });

  factory BookedReservation.fromMap(Map<String, dynamic> data) =>
      BookedReservation(
        reservationId: data['reservation_id'] ?? 0,
        date: data['date'],
        startTime: data['start_time'],
        finishTime: data['finish_time'],
        specialistId: data['specialist_id'] ?? 0,
      );

  factory BookedReservation.fromMapLocal(Map<String, dynamic> data) =>
      BookedReservation(
        reservationId: data['reservation_id'] ?? 0,
        date: DateTime.parse(data['date']),
        startTime: DateTime.parse(data['start_time']),
        finishTime: DateTime.parse(data['finish_time']),
        specialistId: data['specialist_id'],
      );

  factory BookedReservation.fromJson(String data) =>
      BookedReservation.fromMap(jsonDecode(data));

  Map<String, dynamic> toJson() => <String, dynamic>{
        'reservation_id': reservationId,
        'date': DateTimeUtilities.dateTimeAsIs(date),
        'start_time': DateTimeUtilities.dateTimeAsIs(startTime),
        'finish_time': DateTimeUtilities.dateTimeAsIs(finishTime),
        'specialist_id': specialistId,
      };

  @override
  String toString() =>
      'BookedReservation{reservationId: $reservationId, specialistId: $specialistId, date: $date, startTime: $startTime, finishTime: $finishTime}';

  @override
  List<Object?> get props =>
      <Object?>[reservationId, specialistId, date, startTime, finishTime];
}
