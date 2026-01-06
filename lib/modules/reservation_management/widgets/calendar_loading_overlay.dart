import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class CalendarLoadingOverlay extends StatelessWidget {
  final bool visible;
  final double topMargin;
  final Duration duration;

  const CalendarLoadingOverlay({
    Key? key,
    required this.visible,
    this.topMargin = 70.0,
    this.duration = kAnimationDuration,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: visible
          ? Container(
              key: const ValueKey('calendar_loading_overlay'),
              color: kBlackColor.withOpacity(0.3),
              margin: EdgeInsets.only(top: topMargin),
              height: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Center(
                    child: LoadingAnimationWidget.discreteCircle(
                      color: kPrimaryColor,
                      secondRingColor: kBlueColor,
                      thirdRingColor: kOrangeColor,
                      size: 60,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    LocaleKeys.loading.tr(),
                    style: textTheme.titleMedium?.copyWith(color: kWhiteColor),
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(key: ValueKey<String>('no_calendar_overlay')),
    );
  }
}
