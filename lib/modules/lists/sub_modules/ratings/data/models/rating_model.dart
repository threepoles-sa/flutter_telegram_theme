import 'package:equatable/equatable.dart';
import 'package:salon_template/modules/lists/sub_modules/ratings/data/models/rating_category.dart';

/// Represents a single rating/review entry.
///
/// TODO(backend): Replace with the actual API response model when the backend
/// is ready. All fields mirror what we expect the endpoint to return.
class RatingModel extends Equatable {
  final String id;
  final String? reviewerName;
  final String? comment;
  final double rating;
  final DateTime createdAt;
  final RatingCategory category;

  /// The name of the rated entity (salon name, specialist name, or service name).
  final String targetName;

  const RatingModel({
    required this.id,
    required this.rating,
    required this.createdAt,
    required this.category,
    required this.targetName,
    this.reviewerName,
    this.comment,
  });

  @override
  List<Object?> get props => <Object?>[
    id,
    reviewerName,
    comment,
    rating,
    createdAt,
    category,
    targetName,
  ];
}
