import 'package:banner_widget/banner_widget.dart';
import 'package:flutter/material.dart';

class HomePromoCarousel extends StatelessWidget {
  final List<String> banners;

  const HomePromoCarousel({required this.banners, super.key});

  @override
  Widget build(BuildContext context) {
    if (banners.isEmpty) {
      return const SizedBox.shrink();
    }

    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final List<BannerResource> resources = banners
        .map((String path) => BannerResource(path: path))
        .toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: CustomBannerWidget(
        resources: resources,
        height: 140,
        autoPlay: true,
        autoPlayDuration: const Duration(seconds: 4),
        indicatorActiveColor: colors.onTertiary,
        indicatorInactiveColor: colors.tertiaryContainer.withValues(alpha: 0.53),
        indicatorPosition: IndicatorPosition.belowCenter,
        indicatorPadding: const EdgeInsets.only(bottom: 8),
      ),
    );
  }
}
