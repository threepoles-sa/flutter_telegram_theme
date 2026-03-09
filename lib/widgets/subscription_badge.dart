import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Small circular badge used to indicate an active subscription.
///
/// The appearance is a gradient-bordered circle containing a premium icon.
/// Defaults match the style previously used in `OrganizationCard`:
/// - outer padding 5
/// - border width 1
/// - icon size 16
/// - gradient from [kOrangeColor200] to [kOrangeColor300]
class SubscriptionBadge extends StatelessWidget {
  /// Padding applied around the icon inside the outer circle.
  final double outerPadding;

  /// Width of the gradient border.
  final double borderWidth;

  /// Icon size of the premium symbol.
  final double iconSize;

  /// Gradient colours used for the border.
  final List<Color> gradientColors;

  /// Gradient begin alignment.
  final Alignment begin;

  /// Gradient end alignment.
  final Alignment end;

  final bool hasSubscription;
  final bool canGetTrial;

  const SubscriptionBadge({
    this.outerPadding = 5.0,
    this.borderWidth = 1.0,
    this.iconSize = 16.0,
    this.gradientColors = const <Color>[kOrangeColor200, kOrangeColor300],
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
    this.hasSubscription = true,
    this.canGetTrial = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Skeleton.ignore(
    child: hasSubscription
        ? Container(
            padding: EdgeInsets.all(outerPadding),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: GradientBoxBorder(
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: begin,
                  end: end,
                ),
                width: borderWidth,
              ),
            ),
            child: Icon(
              Icons.workspace_premium_outlined,
              size: iconSize,
              color: kOrangeColor200,
            ),
          )
        : InkWell(
            onTap: () => PremiumHelper.showPremiumSheet(
              context,
              canSubscribe: PermissionHelper.canManageSubscription,
            ),
            child: Card.outlined(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(200),
                side: BorderSide(color: ColorScheme.of(context).outline),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10.0, 3.0, 10.0, 6.0),
                child: Row(
                  spacing: 4,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    const Icon(
                      Icons.workspace_premium_outlined,
                      size: 12,
                      color: kOrangeColor200,
                    ),
                    Text(
                      canGetTrial
                          ? LocaleKeys.try_plus.tr()
                          : kIsWeb
                          ? LocaleKeys.get_plus.tr()
                          : LocaleKeys.manage_subscription.tr(),
                    ),
                  ],
                ),
              ),
            ),
          ),
  );
}
