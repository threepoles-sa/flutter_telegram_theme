import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/astuto/astuto_board.dart';
import 'package:salon_template/data/models/astuto/astuto_post_status.dart';
import 'package:salon_template/data/models/astuto/astuto_user.dart';

/// Represents a post/idea in Astuto
class AstutoPost extends Equatable {
  final int id;
  final String title;
  final String? description;
  final AstutoBoard? board;
  final AstutoPostStatus? postStatus;
  final AstutoUser? user;
  final String? approvalStatus;
  final String slug;
  final String createdAt;
  final String updatedAt;

  const AstutoPost({
    required this.id,
    required this.title,
    this.description,
    this.board,
    this.postStatus,
    this.user,
    this.approvalStatus,
    required this.slug,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AstutoPost.fromJson(Map<String, dynamic> json) {
    return AstutoPost(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String?,
      board: json['board'] != null
          ? AstutoBoard.fromJson(json['board'] as Map<String, dynamic>)
          : null,
      postStatus: json['post_status'] != null
          ? AstutoPostStatus.fromJson(
              json['post_status'] as Map<String, dynamic>,
            )
          : null,
      user: json['user'] != null
          ? AstutoUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      approvalStatus: json['approval_status'] as String?,
      slug: json['slug'] as String,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'board': board?.toJson(),
      'post_status': postStatus?.toJson(),
      'user': user?.toJson(),
      'approval_status': approvalStatus,
      'slug': slug,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    description,
    board,
    postStatus,
    user,
    approvalStatus,
    slug,
    createdAt,
    updatedAt,
  ];
}
