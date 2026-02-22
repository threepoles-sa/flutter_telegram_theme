import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:salon_template/constants/app_constants.dart';

/// A reusable card that matches the visual style used in `SwitchAccountView`.
///
/// - Shows a circular avatar + optional country flag.
/// - Displays `title`, optional `subtitle` and optional `roles` (rendered with `RoleChips`).
/// - When `loading` is true it renders skeleton placeholders identical to the
///   look used in the switch-account grid.
class EntityCard extends StatelessWidget {
  final String? imageUrl;
  final String title;
  final String? subtitle;
  final String? address;
  final bool loading;
  final VoidCallback? onTap;
  final bool selected;

  const EntityCard({
    super.key,
    this.imageUrl,
    required this.title,
    this.subtitle,
    this.address,
    this.loading = false,
    this.onTap,
    this.selected = false,
  });

  static const double _cardWidth = 100;
  static const double _avatarRadius = 24;

  @override
  Widget build(BuildContext context) {
    final Widget content = loading ? _buildShimmer() : _buildContent(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: loading ? null : onTap,
      child: Container(
        width: _cardWidth,
        padding: const EdgeInsets.all(16),
        decoration: const ShapeDecoration(
          shape: RoundedRectangleBorder(
            side: BorderSide(width: 1, color: kWhiteColor200),
            borderRadius: kDefaultRadius,
          ),
        ),
        child: content,
      ),
    );
  }

  Widget _buildShimmer() => const Column(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: <Widget>[
      Skeleton.shade(
        child: CircleAvatar(
          radius: _avatarRadius,
          backgroundColor: kWhiteColor100,
        ),
      ),
      Gap(10),
      Skeleton.shade(child: SizedBox(width: 80, height: 16)),
      Gap(10),
      Skeleton.shade(child: SizedBox(width: 120, height: 16)),
    ],
  );

  Widget _buildContent(BuildContext context) {
    final String? shownSubtitle = (address?.trim().isNotEmpty == true)
        ? address
        : subtitle;

    // central theme variables to avoid repeated Theme.of(context)
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        // Image & country flag
        Stack(
          clipBehavior: Clip.none,
          fit: StackFit.loose,
          children: <Widget>[
            CircleAvatar(
              radius: _avatarRadius,
              backgroundColor: kWhiteColor100,
              backgroundImage: imageUrl == null
                  ? kPersonPlaceholder.image
                  : CachedNetworkImageProvider(imageUrl!),
            ),
          ],
        ),

        const Gap(10),

        // Title
        Text(
          title,
          style: textTheme.titleMedium,
          textAlign: TextAlign.center,
          maxLines: 2,
          softWrap: true,
          overflow: TextOverflow.ellipsis,
        ),

        if (shownSubtitle != null && shownSubtitle.isNotEmpty) ...<Widget>[
          const Gap(6),
          Text(
            shownSubtitle,
            style: textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.tertiary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            softWrap: true,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}
