import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/astuto/astuto_user.dart';

/// Represents a vote on a post in Astuto
class AstutoVote extends Equatable {
  final int id;
  final int postId;
  final AstutoUser? user;
  final String createdAt;
  final String updatedAt;

  const AstutoVote({
    required this.id,
    required this.postId,
    this.user,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AstutoVote.fromJson(Map<String, dynamic> json) {
    return AstutoVote(
      id: json['id'] as int,
      postId: json['post_id'] as int,
      user: json['user'] != null
          ? AstutoUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'post_id': postId,
      'user': user?.toJson(),
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  @override
  List<Object?> get props => <Object?>[id, postId, user, createdAt, updatedAt];
}
