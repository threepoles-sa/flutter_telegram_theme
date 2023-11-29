import 'package:equatable/equatable.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class AppointmentPeriod extends Equatable {
  final DateTime? from;
  final DateTime? to;
  final Duration? duration;

  const AppointmentPeriod({
    this.from,
    this.to,
    this.duration = const Duration(minutes: 0),
  });

  factory AppointmentPeriod.fromMap(Map<String, dynamic> data) =>
      AppointmentPeriod(from: data['from'], to: data['to']);

  factory AppointmentPeriod.fromMapLocal(Map<String, dynamic> data) =>
      AppointmentPeriod(
        from: DateTime.parse(data['from']),
        to: DateTime.parse(data['to']),
      );

  factory AppointmentPeriod.fromJson(Map<String, dynamic> data) =>
      AppointmentPeriod.fromMapLocal(data);

  Map<String, DateTime> toMap() => <String, DateTime>{
        'from': DateTimeUtilities.dateTimeAsIs(from),
        'to': DateTimeUtilities.dateTimeAsIs(to),
      };

  /// Converts DateTime to strings
  Map<String, String> toJson() => <String, String>{
        'from': from?.toIso8601String() ?? '',
        'to': to?.toIso8601String() ?? '',
      };

  @override
  List<Object?> get props => <Object?>[from, to];
}
