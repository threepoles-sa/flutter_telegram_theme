import 'package:auto_route/auto_route.dart';
import 'package:banner_widget/banner_widget.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/modules/home/models/promo_resource.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class HomePromoCarousel extends StatelessWidget {
  final List<PromoResource> banners;

  const HomePromoCarousel({required this.banners, super.key});

  @override
  Widget build(BuildContext context) {
    // only show banners that user is allowed to see
    final List<PromoResource> allowed = banners
        .where((PromoResource p) => p.canShow)
        .toList();
    if (allowed.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<BannerResource> resources = allowed
        .map(
          (PromoResource promo) => BannerResource(
            path: promo.path,
            onTap: promo.hasAction
                ? () {
                    // guard interaction permission as well
                    if (promo.canInteract) {
                      _handlePromoAction(context, promo);
                    } else {
                      // // show appropriate denial message
                      // PermissionHelper.checkAnyPermissionWithDialog(
                      //   context: context,
                      //   permissionOrKeys: promo.interactPermissions ?? <String>[],
                      // );
                    }
                  }
                : null,
            fit: BoxFit.cover,
          ),
        )
        .toList();

    return CustomBannerWidget(
      resources: resources,
      height: 140,
      autoPlay: true,
      enlargeCenterPage: true,
      centerPageScale: 0.7,
      autoPlayDuration: const Duration(seconds: 6),
      indicatorActiveColor: context.appColors.selectedIndicatorColor,
      indicatorInactiveColor: context.appColors.unselectedIndicatorColor.withValues(alpha: 0.53),
      indicatorPosition: IndicatorPosition.belowCenter,
      indicatorPadding: const EdgeInsets.only(bottom: 8),
    );
  }

  void _handlePromoAction(BuildContext context, PromoResource promo) {
    if (!promo.hasAction) return;

    switch (promo.actionType) {
      case PromoActionType.internal:
        // Navigate to internal route using AutoRoute
        if (promo.actionValue != null) {
          context.router.navigatePath(promo.actionValue!);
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
