import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/premium_helper.dart';

class PremiumOverlay extends StatelessWidget {
  final Widget child;

  final String description;

  final bool isSubscribed = PremiumHelper.isPremiumUser;

  final bool canSubscribe = GetIt.I<AppServices>().user?.role.isAdmin ?? false;

  PremiumOverlay({
    required this.child,
    required this.description,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (isSubscribed) {
      return child;
    }

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: <Widget>[
        // Blurred content
        child,

        // Premium unlock overlay
        Positioned.fill(
          child: InkWell(
            onTap: () => _showPremiumSheet(context),
            borderRadius: BorderRadius.circular(16),
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 5,
                  sigmaY: 5,
                ),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.workspace_premium,
                          color: Colors.white,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          LocaleKeys.get_the_feature.tr(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            shadows: <Shadow>[
                              Shadow(
                                color: Colors.black26,
                                offset: Offset(1, 1),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showPremiumSheet(BuildContext context) {
    PremiumHelper.showPremiumSheet(
      context,
      description: description,
      canSubscribe: canSubscribe,
    );
  }
}

/// Extension to easily wrap any widget with premium overlay
extension PremiumOverlayExtension on Widget {
  Widget withPremiumOverlay({
    required String description,
  }) =>
      PremiumOverlay(
        description: description,
        child: this,
      );
}
