import 'package:equatable/equatable.dart';

/// Represents an Astuto board
class AstutoBoard extends Equatable {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final String createdAt;
  final String updatedAt;

  const AstutoBoard({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AstutoBoard.fromJson(Map<String, dynamic> json) {
    return AstutoBoard(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    slug,
    description,
    createdAt,
    updatedAt,
  ];
}
