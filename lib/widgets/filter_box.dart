import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class FilterBox extends StatelessWidget {
  final String title;
  final int appliedFiltersCount;

  /// Whether the filter is enabled or not, based on the applied filters count.
  /// If the count is greater than 0, the filter is enabled.
  final bool isEnabled;
  final Function()? onTap;
  final bool minimal;

  final EdgeInsetsGeometry? margin;

  const FilterBox({
    required this.title,
    this.appliedFiltersCount = 0,
    bool isEnabled = false,
    this.onTap,
    this.margin,
    this.minimal = false,
    super.key,
  }) : isEnabled = isEnabled || appliedFiltersCount > 0;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = isEnabled
        ? context.appColors.infoCardHeader
        : context.appColors.surface;
    final Color borderColor = isEnabled
        ? context.appColors.primary
        : context.appColors.outline;
    final Color contentColor = context.appColors.onSurfaceHint;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Align(
          alignment: Alignment.center,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              margin: margin,
              decoration: kContainerDecoration.copyWith(
                color: backgroundColor,
                border: Border.all(color: borderColor, width: 1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: IntrinsicWidth(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 2,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        title,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: contentColor,
                        ),
                        softWrap: true,
                      ),
                    ),
                    if (!minimal)
                      Icon(
                        Icons.expand_more_outlined,
                        size: 18,
                        color: contentColor,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (appliedFiltersCount > 0 && !minimal)
          Positioned(
            top: -6,
            right: context.isRtl ? null : 0,
            left: context.isLtr ? null : 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.appColors.primary,
                shape: BoxShape.circle,
              ),
              child: Text(
                appliedFiltersCount.toString(),
                textAlign: TextAlign.center,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.appColors.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
