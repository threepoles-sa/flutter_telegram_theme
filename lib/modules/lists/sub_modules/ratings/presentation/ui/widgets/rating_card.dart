import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/ratings/data/models/rating_model.dart';
import 'package:salon_template/modules/lists/sub_modules/ratings/presentation/ui/widgets/rating_stars.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_text_styles.dart';

/// A card that displays a single rating/review entry.
class RatingCard extends StatelessWidget {
  final RatingModel rating;

  const RatingCard({required this.rating, super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    final AppTextStyles textStyles = context.appTextStyles;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF67B8AC),
            Color(0xFF4A857C),
            Color(0xFF2E524D),
          ],
          stops: <double>[0.0, 0.5, 1.0],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Header: reviewer name + stars
          Row(
            children: <Widget>[
              // Avatar
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    _getInitials(rating.reviewerName),
                    style: textStyles.labelLarge.copyWith(
                      color: colors.onSurfaceSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Name + stars
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      rating.reviewerName ?? LocaleKeys.anonymous.tr(),
                      style: textStyles.labelLarge.copyWith(
                        color: colors.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    RatingStars(rating: rating.rating),
                  ],
                ),
              ),
            ],
          ),

          // Comment
          if (rating.comment != null && rating.comment!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              rating.comment!,
              style: textStyles.bodyLarge.copyWith(
                color: colors.onSurface,
                height: 1.5,
              ),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
      ),
    );
  }

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) {
      return '?';
    }
    final List<String> parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }
}
