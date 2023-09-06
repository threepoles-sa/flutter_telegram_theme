import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/period.freezed.dart';

part 'period.g.dart';

@freezed
class Period with _$Period {
  factory Period({
    required DateTime from,
    required DateTime to,
  }) = _Period;

  factory Period.fromJson(Map<String, Object?> json) => _$PeriodFromJson(json);
}
