import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/ratings/data/models/rating_model.dart';
import 'package:salon_template/modules/lists/sub_modules/ratings/presentation/ui/widgets/rating_card.dart';
import 'package:salon_template/modules/lists/sub_modules/ratings/presentation/ui/widgets/ai_rating_summary_card.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_text_styles.dart';
import 'package:salon_template/widgets/empty_state.dart';
import 'package:shimmer/shimmer.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';

enum RatingTabType { salon, specialists, services }

/// Generic tab content that renders a list of [RatingModel] items.
///
/// Handles loading (shimmer), empty, and loaded states.
class RatingsTabContent extends StatefulWidget {
  final List<RatingModel> ratings;
  final RequestStatus status;
  final RatingTabType type;

  const RatingsTabContent({
    required this.ratings,
    required this.status,
    required this.type,
    super.key,
  });

  @override
  State<RatingsTabContent> createState() => _RatingsTabContentState();
}

class _RatingsTabContentState extends State<RatingsTabContent> {
  String? _selectedFilter;

  @override
  Widget build(BuildContext context) {
    if (widget.status == RequestStatus.loading || widget.status == RequestStatus.initial) {
      return _buildShimmer(context);
    }

    final List<RatingModel> filteredRatings = _selectedFilter == null
        ? widget.ratings
        : widget.ratings.where((RatingModel r) => r.targetName == _selectedFilter).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (widget.type == RatingTabType.salon)
          const AiRatingSummaryCard(),
        if (widget.type != RatingTabType.salon && widget.ratings.isNotEmpty)
          _buildFilters(),
        Expanded(
          child: filteredRatings.isEmpty
              ? Center(
                  child: EmptyState(title: LocaleKeys.no_ratings_yet.tr()),
                )
              : ListView.builder(
                  padding: EdgeInsets.only(
                    top: widget.type == RatingTabType.salon ? 0 : 12,
                    bottom: 12,
                  ),
                  itemCount: filteredRatings.length,
                  itemBuilder: (BuildContext context, int index) => RatingCard(
                    rating: filteredRatings[index],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildFilters() {

    // Extract unique target names
    final Set<String> uniqueTargets =
        widget.ratings.map((RatingModel r) => r.targetName).toSet();
    if (uniqueTargets.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: <Widget>[
          _buildFilterChip(
            label: LocaleKeys.all.tr(),
            isSelected: _selectedFilter == null,
            onTap: () => setState(() => _selectedFilter = null),
          ),
          ...uniqueTargets.map(
            (String targetName) => _buildFilterChip(
              label: targetName,
              isSelected: _selectedFilter == targetName,
              onTap: () => setState(() => _selectedFilter = targetName),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final AppColors colors = context.appColors;
    final AppTextStyles textStyles = context.appTextStyles;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colors.primary : colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: textStyles.labelSmall.copyWith(
            color: isSelected ? colors.onPrimary : colors.onSurfaceSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildShimmer(BuildContext context) {
    final AppColors colors = context.appColors;

    return ListView.builder(
      padding: EdgeInsets.only(
        top: widget.type == RatingTabType.salon ? 0 : 12,
        bottom: 12,
      ),
      itemCount: 5,
      itemBuilder: (BuildContext context, int index) => Shimmer.fromColors(
        baseColor: colors.surfaceContainer,
        highlightColor: colors.surface,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          height: 140,
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
