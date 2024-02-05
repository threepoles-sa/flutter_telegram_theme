import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class FilterBox extends StatelessWidget {
  final String title;
  final String? filteredValue;
  final bool isEnabled;
  final Function()? onTab;

  final EdgeInsetsGeometry? margin;

  const FilterBox({
    required this.title,
    this.isEnabled = false,
    this.filteredValue,
    this.onTab,
    this.margin,
    super.key,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTab,
        child: Container(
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 40),
                child: Text(
                  filteredValue ?? title,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: kDarkWhiteColor500,
                  ),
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
