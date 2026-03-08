import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class SetAddressFlag extends StatelessWidget {
  const SetAddressFlag({super.key});

  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: kOrangeColor.withValues(alpha: 0.1),
        border: Border.all(color: kOrangeColor),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        spacing: 6,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          LoadingAnimationWidget.beat(color: kOrangeColor, size: 12),

          Text(
            LocaleKeys.campaign_location_required_title.tr(),
            style: context.textTheme.bodySmall?.copyWith(
              color: kOrangeColor,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
}
