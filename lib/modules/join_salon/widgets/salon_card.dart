import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:sharik_app_core/data/models/salon.dart';

/// Lightweight card for displaying a single `Salon`.
/// Similar look to `OrganizationCard` but intentionally does NOT show
/// the status/action button.
class SalonCard extends StatelessWidget {
  final Salon? salon;
  final bool isLoading;
  final VoidCallback? onTap;

  const SalonCard({
    required this.salon,
    this.isLoading = false,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final String? imageUrl = salon?.imagePath;
    final bool hasImage = imageUrl?.isNotEmpty ?? false;
    final String address = salon?.placeGeometry?.address?.trim() ?? '';

    return Skeletonizer(
      enabled: isLoading,
      child: Container(
        decoration: kContainerDecoration.copyWith(
          border: Border.all(color: colorScheme.primary.withValues(alpha: 30)),
        ),
        padding: const EdgeInsets.all(12),
        child: InkWell(
          onTap: onTap,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              CircleAvatar(
                radius: 24,
                backgroundColor: kWhiteColor100,
                backgroundImage: hasImage
                    ? CachedNetworkImageProvider(imageUrl ?? '')
                    : null,
                child: hasImage
                    ? null
                    : const Icon(Icons.storefront, color: kDarkWhiteColor),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      salon?.name ?? '',
                      style: const TextStyle(fontSize: 17),
                    ),

                    if (address.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        address,
                        style: const TextStyle(fontSize: 12),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '4.7',
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurface.withOpacity(0.66),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Reserve a small trailing gap to visually match OrganizationCard
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}
