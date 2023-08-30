import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String? id;
  final String? birthday;
  final String? name;
  final String? phoneNumber;
  final List<String>? favoriteSalones;

  const User(
      {this.id = "",
      this.birthday = "",
      this.name = "",
      this.favoriteSalones = const [],
      this.phoneNumber = ""});

  factory User.fromFirestore(Map<String, dynamic> map) {
    return User(
        id: map['id'],
        favoriteSalones: map['favorite_salons'] != null
            ? (map['favorite_salons'] as List<dynamic>)
                .map((e) => e.toString())
                .toList()
            : [],
        // birthday: doc['birthDay'],
        name: map['name'],
        phoneNumber: map['phone_number']);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'birthDay': birthday,
      'name': name,
      'phone_number': phoneNumber,
    };
  }

  @override
  // TODO: implement props
  List<Object?> get props => [id, birthday, name, phoneNumber];
}
