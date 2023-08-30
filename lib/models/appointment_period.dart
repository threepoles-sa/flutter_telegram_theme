import 'package:equatable/equatable.dart';
import '../utilities/date_time_utils.dart';

class AppointmentPeriod extends Equatable {
  final DateTime? from;
  final DateTime? to;
  final Duration? duration;

  const AppointmentPeriod(
      {this.from, this.to, this.duration = const Duration(minutes: 0)});

  factory AppointmentPeriod.fromMap(Map<String, dynamic> data) =>
      AppointmentPeriod(from: data['from'], to: data['to']);

  factory AppointmentPeriod.fromMapLocal(Map<String, dynamic> data) =>
      AppointmentPeriod(
        from: DateTime.parse(data['from']),
        to: DateTime.parse(data['to']),
      );

  factory AppointmentPeriod.fromJson(data) =>
      AppointmentPeriod.fromMapLocal(data);

  Map<String, dynamic> toJson() {
    return {
      'from': DateTimeUtilities.dateTimeAsIs(from),
      'to': DateTimeUtilities.dateTimeAsIs(to)
    };
  }

  @override
  List<Object?> get props => [from, to];
}
