import 'dart:convert';

import 'package:equatable/equatable.dart';

import 'appointment_period.dart';
import 'booked_appointment.dart';

class AppointmentWeekDay extends Equatable {
  final List<BookedAppointment>? bookedAppointments;
  final String? name;
  final List<AppointmentPeriod>? periodsList;

  const AppointmentWeekDay(
      {this.bookedAppointments = const [],
      this.name = "",
      this.periodsList = const []});

  factory AppointmentWeekDay.fromMap(Map<String, dynamic>? data) =>
      AppointmentWeekDay(
          bookedAppointments: data!['booked_appointments'] != null
              ? (data['booked_appointments'] as List<dynamic>?)
                  ?.map((e) =>
                      BookedAppointment.fromMap(e as Map<String, dynamic>))
                  .toList()
              : [],
          name: data['name'],
          periodsList: (data['periods'] as List<dynamic>?)
              ?.map((e) => AppointmentPeriod.fromMap(e as Map<String, dynamic>))
              .toList());

  factory AppointmentWeekDay.fromMapLocal(Map<String, dynamic>? data) =>
      AppointmentWeekDay(
          bookedAppointments: data!['booked_appointments'] != null
              ? (data['booked_appointments'] as List<dynamic>?)?.map((e) {
                  return BookedAppointment.fromMapLocal(e);
                }).toList()
              : [],
          name: data['name'],
          periodsList: (data['periods'] as List<dynamic>?)
              ?.map(
                  (e) => AppointmentPeriod.fromJson(e as Map<String, dynamic>))
              .toList());

  factory AppointmentWeekDay.fromJson(String data) =>
      AppointmentWeekDay.fromMapLocal(jsonDecode(data));

  Map<String, dynamic> toMap() {
    return {
      'booked_appointments':
          bookedAppointments?.map((e) => e.toJson()).toList(),
      'name': name,
      'periods': periodsList?.map((e) => e.toMap()).toList()
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'booked_appointments':
          bookedAppointments?.map((e) => e.toJson()).toList(),
      'name': name,
      'periods': periodsList?.map((e) => e.toJson()).toList()
    };
  }

  AppointmentWeekDay copyWith(
      {List<BookedAppointment>? bookedAppointments,
      String? name,
      List<AppointmentPeriod>? periodsList}) {
    return AppointmentWeekDay(
        bookedAppointments: bookedAppointments ?? this.bookedAppointments,
        name: name ?? this.name,
        periodsList: periodsList ?? this.periodsList);
  }

  @override
  List<Object?> get props => [bookedAppointments, name, periodsList];
}
