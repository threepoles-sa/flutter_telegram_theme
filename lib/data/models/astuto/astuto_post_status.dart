import 'package:equatable/equatable.dart';

/// Represents a post status in Astuto
class AstutoPostStatus extends Equatable {
  final int id;
  final String name;
  final String color;
  final bool showInRoadmap;
  final String createdAt;
  final String updatedAt;

  const AstutoPostStatus({
    required this.id,
    required this.name,
    required this.color,
    required this.showInRoadmap,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AstutoPostStatus.fromJson(Map<String, dynamic> json) {
    return AstutoPostStatus(
      id: json['id'] as int,
      name: json['name'] as String,
      color: json['color'] as String,
      showInRoadmap: json['show_in_roadmap'] as bool,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'color': color,
      'show_in_roadmap': showInRoadmap,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    color,
    showInRoadmap,
    createdAt,
    updatedAt,
  ];
}
