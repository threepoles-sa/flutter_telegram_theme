import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String? id;
  final String? birthday;
  final String? name;
  final String? phoneNumber;
  final List<String>? favoriteSalons;

  const User(
      {this.id = "",
      this.birthday = "",
      this.name = "",
      this.favoriteSalons = const [],
      this.phoneNumber = ""});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'birthday': birthday,
      'name': name,
      'phoneNumber': phoneNumber,
      'favoriteSalons': favoriteSalons,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String,
      birthday: map['birthday'] as String,
      name: map['name'] as String,
      phoneNumber: map['phoneNumber'] as String,
      favoriteSalons: map['favoriteSalons'] as List<String>,
    );
  }

  @override
  List<Object?> get props => [id, birthday, name, phoneNumber];
}
