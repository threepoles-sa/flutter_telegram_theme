import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/astuto/astuto_user.dart';

/// Represents a comment on a post in Astuto
class AstutoComment extends Equatable {
  final int id;
  final String body;
  final int postId;
  final bool isPostUpdate;
  final AstutoUser? user;
  final int? parentId;
  final String createdAt;
  final String updatedAt;

  const AstutoComment({
    required this.id,
    required this.body,
    required this.postId,
    required this.isPostUpdate,
    this.user,
    this.parentId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AstutoComment.fromJson(Map<String, dynamic> json) {
    return AstutoComment(
      id: json['id'] as int,
      body: json['body'] as String,
      postId: json['post_id'] as int,
      isPostUpdate: json['is_post_update'] as bool,
      user: json['user'] != null
          ? AstutoUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      parentId: json['parent_id'] as int?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'body': body,
      'post_id': postId,
      'is_post_update': isPostUpdate,
      'user': user?.toJson(),
      'parent_id': parentId,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    body,
    postId,
    isPostUpdate,
    user,
    parentId,
    createdAt,
    updatedAt,
  ];
}
