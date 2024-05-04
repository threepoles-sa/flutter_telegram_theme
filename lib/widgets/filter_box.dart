import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class FilterBox extends StatelessWidget {
  final String title;
  final String? filteredValue;
  final bool isEnabled;
  final Function()? onTap;

  final EdgeInsetsGeometry? margin;

  const FilterBox({
    required this.title,
    this.isEnabled = false,
    this.filteredValue,
    this.onTap,
    this.margin,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        margin: margin,
        decoration: kContainerDecoration.copyWith(
          color: isEnabled ? kPrimaryColor100 : kWhiteColor,
          border: Border.all(
            color: isEnabled ? kPrimaryColor : kWhiteColor200,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 100),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final TextPainter textPainter = TextPainter(
                      text: TextSpan(
                        text: filteredValue ?? title,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: kDarkWhiteColor500,
                        ),
                      ),
                      maxLines: 1,
                      textDirection: context.direction,
                    )..layout(maxWidth: constraints.maxWidth);

                    final bool isOverflowing = textPainter.didExceedMaxLines;

                    return ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 40),
                      child: Text(
                        isOverflowing
                            ? LocaleKeys.custom.tr()
                            : (filteredValue ?? title),
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: kDarkWhiteColor500,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Icon(
                Icons.expand_more_outlined,
                size: 18,
                color: kDarkWhiteColor500,
              ),
            ],
          ),
        ),
      );
}
