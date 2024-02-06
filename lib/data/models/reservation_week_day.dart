import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/reservation_period.dart';
import 'package:salon_template/data/models/booked_reservation.dart';


class ReservationWeekDay extends Equatable {
  final List<BookedReservation>? bookedReservations;
  final String? name;
  final List<ReservationPeriod>? periodsList;

  const ReservationWeekDay({
    this.bookedReservations = const <BookedReservation>[],
    this.name = '',
    this.periodsList = const <ReservationPeriod>[],
  });

  factory ReservationWeekDay.fromMap(Map<String, dynamic>? data) =>
      ReservationWeekDay(
        bookedReservations: data!['booked_reservations'] != null
            ? (data['booked_reservations'] as List<dynamic>?)
                ?.map(
                  (e) => BookedReservation.fromMap(e as Map<String, dynamic>),
                )
                .toList()
            : <BookedReservation>[],
        name: data['name'],
        periodsList: (data['periods'] as List<dynamic>?)
            ?.map((e) => ReservationPeriod.fromMap(e as Map<String, dynamic>))
            .toList(),
      );

  factory ReservationWeekDay.fromMapLocal(Map<String, dynamic>? data) =>
      ReservationWeekDay(
        bookedReservations: data!['booked_reservations'] != null
            ? (data['booked_reservations'] as List<dynamic>?)
                ?.map((e) => BookedReservation.fromMapLocal(e))
                .toList()
            : <BookedReservation>[],
        name: data['name'],
        periodsList: (data['periods'] as List<dynamic>?)
            ?.map(
              (e) => ReservationPeriod.fromJson(e as Map<String, dynamic>),
            )
            .toList(),
      );

  factory ReservationWeekDay.fromJson(String data) =>
      ReservationWeekDay.fromMapLocal(jsonDecode(data));

  Map<String, dynamic> toMap() => <String, dynamic>{
        'booked_reservations': bookedReservations
            ?.map((BookedReservation e) => e.toJson())
            .toList(),
        'name': name,
        'periods':
            periodsList?.map((ReservationPeriod e) => e.toMap()).toList(),
      };

  Map<String, String> toJson() => <String, String>{
        'booked_reservations': bookedReservations
                ?.map((BookedReservation e) => e.toJson())
                .toList()
                .toString() ??
            '',
        'name': name ?? '',
        'periods': periodsList
                ?.map((ReservationPeriod e) => e.toJson())
                .toList()
                .toString() ??
            '',
      };

  ReservationWeekDay copyWith({
    List<BookedReservation>? bookedReservations,
    String? name,
    List<ReservationPeriod>? periodsList,
  }) =>
      ReservationWeekDay(
        bookedReservations: bookedReservations ?? this.bookedReservations,
        name: name ?? this.name,
        periodsList: periodsList ?? this.periodsList,
      );

  @override
  List<Object?> get props => <Object?>[bookedReservations, name, periodsList];
}
