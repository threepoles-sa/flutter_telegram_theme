import 'dart:convert';

class Period {
  DateTime from;
  DateTime to;

  Period({
    required this.from,
    required this.to,
  });

  Period copyWith({
    DateTime? from,
    DateTime? to,
  }) {
    return Period(
      from: from ?? this.from,
      to: to ?? this.to,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'from': from,
      'to': to,
    };
  }

  factory Period.fromMap(Map<String, dynamic> map) {
    final from = map['from'];
    final to = map['to'];
    return Period(
      from: from,
      to: to,
    );
  }

  factory Period.fromMapLocal(Map<String, dynamic> map) {
    var from = map['from'];
    var to = map['to'];
    return Period(
      from: DateTime.parse(from),
      to: DateTime.parse(to),
    );
  }

  String toJson() => json.encode({
        'from': from.toString(),
        'to': to.toString(),
      });

  factory Period.fromJson(String source) => Period.fromMap(json.decode(source));

  @override
  String toString() => 'Period(from: $from, to: $to)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Period && other.from == from && other.to == to;
  }

  @override
  int get hashCode => from.hashCode ^ to.hashCode;
}
