import 'package:equatable/equatable.dart';

/// Represents an Astuto user
class AstutoUser extends Equatable {
  final int id;
  final String email;
  final String fullName;
  final String createdAt;
  final String updatedAt;

  const AstutoUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AstutoUser.fromJson(Map<String, dynamic> json) {
    return AstutoUser(
      id: json['id'] as int,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'email': email,
      'full_name': fullName,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    email,
    fullName,
    createdAt,
    updatedAt,
  ];
}
