import 'dart:convert';

import 'package:equatable/equatable.dart';

import 'package:salon_template/data/models/appointment_period.dart';
import 'package:salon_template/data/models/booked_appointment.dart';

class AppointmentWeekDay extends Equatable {
  final List<BookedAppointment>? bookedAppointments;
  final String? name;
  final List<AppointmentPeriod>? periodsList;

  const AppointmentWeekDay({
    this.bookedAppointments = const <BookedAppointment>[],
    this.name = "",
    this.periodsList = const <AppointmentPeriod>[],
  });

  factory AppointmentWeekDay.fromMap(Map<String, dynamic>? data) =>
      AppointmentWeekDay(
        bookedAppointments: data!['booked_appointments'] != null
            ? (data['booked_appointments'] as List<dynamic>?)
                ?.map(
                  (e) => BookedAppointment.fromMap(e as Map<String, dynamic>),
                )
                .toList()
            : <BookedAppointment>[],
        name: data['name'],
        periodsList: (data['periods'] as List<dynamic>?)
            ?.map((e) => AppointmentPeriod.fromMap(e as Map<String, dynamic>))
            .toList(),
      );

  factory AppointmentWeekDay.fromMapLocal(Map<String, dynamic>? data) =>
      AppointmentWeekDay(
        bookedAppointments: data!['booked_appointments'] != null
            ? (data['booked_appointments'] as List<dynamic>?)
                ?.map((e) => BookedAppointment.fromMapLocal(e))
                .toList()
            : <BookedAppointment>[],
        name: data['name'],
        periodsList: (data['periods'] as List<dynamic>?)
            ?.map(
              (e) => AppointmentPeriod.fromJson(e as Map<String, dynamic>),
            )
            .toList(),
      );

  factory AppointmentWeekDay.fromJson(String data) =>
      AppointmentWeekDay.fromMapLocal(jsonDecode(data));

  Map<String, dynamic> toMap() => <String, dynamic>{
        'booked_appointments': bookedAppointments
            ?.map((BookedAppointment e) => e.toJson())
            .toList(),
        'name': name,
        'periods':
            periodsList?.map((AppointmentPeriod e) => e.toMap()).toList(),
      };

  Map<String, String> toJson() => <String, String>{
        'booked_appointments': bookedAppointments
                ?.map((BookedAppointment e) => e.toJson())
                .toList()
                .toString() ??
            '',
        'name': name ?? '',
        'periods': periodsList
                ?.map((AppointmentPeriod e) => e.toJson())
                .toList()
                .toString() ??
            '',
      };

  AppointmentWeekDay copyWith({
    List<BookedAppointment>? bookedAppointments,
    String? name,
    List<AppointmentPeriod>? periodsList,
  }) =>
      AppointmentWeekDay(
        bookedAppointments: bookedAppointments ?? this.bookedAppointments,
        name: name ?? this.name,
        periodsList: periodsList ?? this.periodsList,
      );

  @override
  List<Object?> get props => <Object?>[bookedAppointments, name, periodsList];
}
