import 'dart:convert';
import 'period.dart';

class WeekDay {
  int index;
  String name;
  List<Period> periods;

  WeekDay({
    required this.index,
    required this.name,
    required this.periods,
  });

  WeekDay copyWith({
    int? index,
    String? name,
    List<Period>? periods,
  }) {
    return WeekDay(
      index: index ?? this.index,
      name: name ?? this.name,
      periods: periods ?? this.periods,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'index': index,
      'name': name,
      'periods': periods.map((e) => e.toMap()).toList(),
    };
  }

  factory WeekDay.fromMap(Map<String, dynamic> map) {
    return WeekDay(
      index: map['index']?.toInt() ?? 0,
      name: map['name'] ?? '',
      periods: List<Period>.from(
        List.from(map['periods']).map(
          (e) => Period.fromMap(e),
        ),
      ),
    );
  }

  factory WeekDay.fromMapLocal(Map<String, dynamic> map) {
    return WeekDay(
      index: map['index']?.toInt() ?? 0,
      name: map['name'] ?? '',
      periods: List<Period>.from(
        List.from(map['periods']).map(
          (e) => Period.fromMapLocal(jsonDecode(e) as Map<String, dynamic>),
        ),
      ),
    );
  }

  String toJson() => jsonEncode({
        'index': index,
        'name': name,
        'periods': periods.map((e) => e.toJson()).toList(),
      });

  factory WeekDay.fromJson(String source) => WeekDay.fromMapLocal(json.decode(
        source,
      ));

  @override
  String toString() =>
      'WeekDay(index: $index, name: $name, periodsList: $periods)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is WeekDay &&
        other.index == index &&
        other.name == name &&
        other.periods == periods;
  }

  @override
  int get hashCode => index.hashCode ^ name.hashCode ^ periods.hashCode;
}
