import 'package:auto_route/auto_route.dart';
import 'package:banner_widget/banner_widget.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/modules/home/models/promo_resource.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePromoCarousel extends StatelessWidget {
  final List<PromoResource> banners;

  const HomePromoCarousel({required this.banners, super.key});

  @override
  Widget build(BuildContext context) {
    if (banners.isEmpty) {
      return const SizedBox.shrink();
    }

    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final List<BannerResource> resources = banners
        .map(
          (PromoResource promo) => BannerResource(
            path: promo.path,
            onTap: promo.hasAction
                ? () => _handlePromoAction(context, promo)
                : null,
            fit: BoxFit.cover,
            placeholder: Container(
              color: colors.surfaceContainerHighest,
              child: Icon(
                Icons.image_not_supported,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        )
        .toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: CustomBannerWidget(
        resources: resources,
        height: 140,
        autoPlay: true,
        autoPlayDuration: const Duration(seconds: 4),
        indicatorActiveColor: colors.onTertiary,
        indicatorInactiveColor: colors.tertiaryContainer.withValues(
          alpha: 0.53,
        ),
        indicatorPosition: IndicatorPosition.belowCenter,
        indicatorPadding: const EdgeInsets.only(bottom: 8),
      ),
    );
  }

  void _handlePromoAction(BuildContext context, PromoResource promo) {
    if (!promo.hasAction) return;

    switch (promo.actionType) {
      case PromoActionType.internal:
        // Navigate to internal route using AutoRoute
        if (promo.actionValue != null) {
          context.router.pushPath(promo.actionValue!);
        }
        break;

      case PromoActionType.external:
        // Open external URL
        if (promo.actionValue != null) {
          final Uri? uri = Uri.tryParse(promo.actionValue!);
          if (uri != null) {
            launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        }
        break;

      case PromoActionType.none:
        break;
    }
  }
}
