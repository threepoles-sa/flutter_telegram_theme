import 'dart:convert';

class Specialist {
  final String? imageUrl;
  final String name;
  final String id;
  final String nationality;
  final int avgWaitTime;
  final String phoneNumber;
  bool active;
  final String salonId;

  Specialist(
      {this.imageUrl,
      required this.name,
      required this.id,
      required this.nationality,
      required this.avgWaitTime,
      required this.phoneNumber,
      required this.active,
      required this.salonId});

  Specialist copyWith(
      {String? imageUrl,
      String? name,
      String? id,
      String? nationality,
      int? avgWaitTime,
      String? phoneNumber,
      bool? active,
      String? salonId}) {
    return Specialist(
      imageUrl: imageUrl ?? this.imageUrl,
      name: name ?? this.name,
      id: id ?? this.id,
      nationality: nationality ?? this.nationality,
      avgWaitTime: avgWaitTime ?? this.avgWaitTime,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      active: active ?? this.active,
      salonId: salonId ?? this.salonId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'imageUrl': imageUrl,
      'name': name,
      'id': id,
      'nationality': nationality,
      'avg_wait_time': avgWaitTime,
      'phone_number': phoneNumber,
      'active': active,
      'salon_id': salonId,
    };
  }

  factory Specialist.fromMap(Map<String, dynamic> map) {
    return Specialist(
        imageUrl: map['imageUrl'],
        name: map['name'] ?? '',
        id: map['id'] ?? '',
        nationality: map['nationality'] ?? '',
        avgWaitTime: int.tryParse(map['avg_wait_time'].toString()) ?? 0,
        phoneNumber: map['phone_number'] ?? '',
        active: map['active'] ?? false,
        salonId: map['salon_id'] ?? '');
  }

  String toJson() => json.encode(toMap());

  factory Specialist.fromJson(String source) =>
      Specialist.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Specialist(imageUrl: $imageUrl, name: $name, id: $id, nationality: $nationality, avgWaitTime: $avgWaitTime, phoneNumber: $phoneNumber, active: $active)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Specialist &&
        other.imageUrl == imageUrl &&
        other.name == name &&
        other.id == id &&
        other.nationality == nationality &&
        other.avgWaitTime == avgWaitTime &&
        other.phoneNumber == phoneNumber &&
        other.active == active;
  }

  @override
  int get hashCode {
    return imageUrl.hashCode ^
        name.hashCode ^
        id.hashCode ^
        nationality.hashCode ^
        avgWaitTime.hashCode ^
        phoneNumber.hashCode ^
        active.hashCode;
  }
}
