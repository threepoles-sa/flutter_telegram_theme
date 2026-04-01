import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

/// Central FieldContainer used across opening hours widgets.
class FieldContainer extends StatelessWidget {
  final bool isFrom;
  final String text;
  final bool isDisabled;
  final bool hasError;
  final DateTime? time;

  const FieldContainer({
    required this.isFrom,
    required this.text,
    this.isDisabled = false,
    this.hasError = false,
    this.time,
    super.key,
  });

  Widget _getTimeIcon(DateTime time) {
    final int hour = time.hour;
    return hour >= 6 && hour < 18
        ? Lottie.asset(AppStrings.sunLottie, height: 40, fit: BoxFit.fitHeight)
        : Lottie.asset(
            AppStrings.moonLottie,
            height: 40,
            fit: BoxFit.fitHeight,
          );
  }

  @override
  Widget build(BuildContext context) {
    final Color borderColor = hasError
        ? context.appColors.error
        : context.appColors.outline;
    final Color background = isDisabled
        ? context.appColors.disabledBackground
        : (hasError
              ? context.appColors.errorContainer
              : context.appColors.surfaceContainer);

    return Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          isFrom ? LocaleKeys.from.tr() : LocaleKeys.to.tr(),
          style: context.textTheme.titleSmall?.copyWith(
            color: context.appColors.onSurfaceSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        Container(
          decoration: ShapeDecoration(
            color: background,
            shape: RoundedRectangleBorder(
              side: BorderSide(width: 1, color: borderColor),
              borderRadius: kDefaultRadius,
            ),
          ),
          height: 50,
          margin: const EdgeInsetsDirectional.only(
            end: 8.0,
            top: 0.0,
            // bottom: 16.0,
          ),
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              if (time != null) _getTimeIcon(time!),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(2, 12, 12, 12),
                child: Text(
                  text,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: context.appColors.onSurface,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
