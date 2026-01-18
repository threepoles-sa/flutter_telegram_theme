import 'package:banner_widget/banner_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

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

    return Stack(
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: CustomBannerWidget(
            resources: resources,
            height: 140,
            autoPlay: true,
            autoPlayDuration: const Duration(seconds: 4),
            indicatorActiveColor: colors.primary,
            indicatorInactiveColor: colors.onSurface.withOpacity(0.3),
            indicatorPosition: IndicatorPosition.bottomCenter,
            indicatorPadding: const EdgeInsets.only(bottom: 8),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  colors.surface.withOpacity(0.0),
                  colors.surface.withOpacity(0.8),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        PositionedDirectional(
          start: 16,
          end: 16,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                LocaleKeys.welcome_manage_reservations.tr(),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                LocaleKeys.welcome_manage_reservations_desc.tr(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
