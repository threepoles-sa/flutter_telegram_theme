import 'package:equatable/equatable.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class ReservationPeriod extends Equatable {
  final DateTime? from;
  final DateTime? to;
  final Duration? duration;

  const ReservationPeriod({
    this.from,
    this.to,
    this.duration = const Duration(minutes: 0),
  });

  factory ReservationPeriod.fromMap(Map<String, dynamic> data) =>
      ReservationPeriod(from: data['from'], to: data['to']);

  factory ReservationPeriod.fromMapLocal(Map<String, dynamic> data) =>
      ReservationPeriod(
        from: DateTime.parse(data['from']),
        to: DateTime.parse(data['to']),
      );

  factory ReservationPeriod.fromJson(Map<String, dynamic> data) =>
      ReservationPeriod.fromMapLocal(data);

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
