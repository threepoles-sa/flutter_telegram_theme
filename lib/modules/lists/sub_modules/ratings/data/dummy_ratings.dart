import 'package:salon_template/modules/lists/sub_modules/ratings/data/models/rating_category.dart';
import 'package:salon_template/modules/lists/sub_modules/ratings/data/models/rating_model.dart';

/// Dummy ratings data used until the backend is ready.
///
/// TODO(backend): Delete this file and fetch from the API instead.
abstract final class DummyRatings {
  static final List<RatingModel> salonRatings = <RatingModel>[
    RatingModel(
      id: 's1',
      reviewerName: 'Ahmed Ali',
      comment: 'Excellent salon with great ambiance and cleanliness.',
      rating: 5.0,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      category: RatingCategory.salon,
      targetName: 'Main Branch',
    ),
    RatingModel(
      id: 's2',
      reviewerName: 'Sara Mohammed',
      comment: 'Good experience overall, but the waiting area could be improved.',
      rating: 4.0,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      category: RatingCategory.salon,
      targetName: 'Main Branch',
    ),
    RatingModel(
      id: 's3',
      comment: 'Nice place, will visit again.',
      rating: 4.5,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
      category: RatingCategory.salon,
      targetName: 'Main Branch',
    ),
    RatingModel(
      id: 's4',
      reviewerName: 'Khalid Omar',
      comment: 'Average experience. Nothing special.',
      rating: 3.0,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      category: RatingCategory.salon,
      targetName: 'Downtown Branch',
    ),
    RatingModel(
      id: 's5',
      reviewerName: 'Fatima Hassan',
      comment: 'The best salon in the area!',
      rating: 5.0,
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
      category: RatingCategory.salon,
      targetName: 'Main Branch',
    ),
  ];

  static final List<RatingModel> specialistRatings = <RatingModel>[
    RatingModel(
      id: 'sp1',
      reviewerName: 'Nora Sayed',
      comment: 'Very professional and skilled. Highly recommended!',
      rating: 5.0,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      category: RatingCategory.specialist,
      targetName: 'Mohammed Al-Rashid',
    ),
    RatingModel(
      id: 'sp2',
      reviewerName: 'Omar Youssef',
      comment: 'Great service but took a bit longer than expected.',
      rating: 4.0,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      category: RatingCategory.specialist,
      targetName: 'Layla Ahmed',
    ),
    RatingModel(
      id: 'sp3',
      comment: 'Knows what they are doing. Very precise.',
      rating: 4.5,
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
      category: RatingCategory.specialist,
      targetName: 'Mohammed Al-Rashid',
    ),
    RatingModel(
      id: 'sp4',
      reviewerName: 'Huda Ibrahim',
      comment: 'Friendly and attentive.',
      rating: 5.0,
      createdAt: DateTime.now().subtract(const Duration(days: 12)),
      category: RatingCategory.specialist,
      targetName: 'Layla Ahmed',
    ),
    RatingModel(
      id: 'sp5',
      reviewerName: 'Tariq Mansour',
      rating: 3.5,
      createdAt: DateTime.now().subtract(const Duration(days: 18)),
      category: RatingCategory.specialist,
      targetName: 'Fahad Al-Salem',
    ),
  ];

  static final List<RatingModel> serviceRatings = <RatingModel>[
    RatingModel(
      id: 'sv1',
      reviewerName: 'Yousef Ahmad',
      comment: 'The haircut was exactly what I wanted!',
      rating: 5.0,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      category: RatingCategory.service,
      targetName: 'Haircut',
    ),
    RatingModel(
      id: 'sv2',
      reviewerName: 'Mona Khalil',
      comment: 'Color treatment was amazing.',
      rating: 4.5,
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
      category: RatingCategory.service,
      targetName: 'Hair Coloring',
    ),
    RatingModel(
      id: 'sv3',
      comment: 'Beard trim was quick and clean.',
      rating: 4.0,
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
      category: RatingCategory.service,
      targetName: 'Beard Trim',
    ),
    RatingModel(
      id: 'sv4',
      reviewerName: 'Reem Al-Faisal',
      comment: 'Facial treatment was relaxing.',
      rating: 5.0,
      createdAt: DateTime.now().subtract(const Duration(days: 14)),
      category: RatingCategory.service,
      targetName: 'Facial Treatment',
    ),
    RatingModel(
      id: 'sv5',
      reviewerName: 'Saad Nasser',
      comment: 'Expected better results for the price.',
      rating: 2.5,
      createdAt: DateTime.now().subtract(const Duration(days: 25)),
      category: RatingCategory.service,
      targetName: 'Hair Styling',
    ),
  ];
}
