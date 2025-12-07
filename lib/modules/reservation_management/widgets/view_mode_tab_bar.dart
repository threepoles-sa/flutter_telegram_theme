import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class ViewModeTabBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;

  const ViewModeTabBar({required this.currentIndex, this.onTap, super.key});

  @override
  Widget build(BuildContext context) => Container(
    height: 40,
    margin: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      spacing: 8,
      children: <Widget>[
        // 0 - List view
        _buildTabButton(context, 0, Icons.list, LocaleKeys.list.tr()),

        // 1 - 3-days view
        _buildTabButton(
          context,
          1,
          Icons.view_day,
          '3 ${LocaleKeys.days.tr()}',
        ),

        // 2 - Week view
        _buildTabButton(context, 2, Icons.view_week, LocaleKeys.week.tr()),

        // 3 - Month view
        _buildTabButton(
          context,
          3,
          Icons.calendar_month,
          LocaleKeys.month.tr(),
        ),
      ],
    ),
  );

  Widget _buildTabButton(
    BuildContext context,
    int index,
    IconData icon,
    String text,
  ) {
    final bool isSelected = currentIndex == index;
    final Color backgroundColor = isSelected
        ? kPrimaryColor
        : Colors.transparent;
    final Color borderColor = isSelected
        ? Colors.transparent
        : kLighterGrayColor;
    final Color iconTextColor = isSelected ? kWhiteColor : kBlackColor900;
    final FontWeight fontWeight = isSelected
        ? FontWeight.w600
        : FontWeight.normal;

    return Expanded(
      key: ValueKey('view_mode_tab_$index'),
      child: InkWell(
        onTap: () {
          onTap?.call(index);
        },
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          key: ValueKey('view_mode_tab_$index'),
          duration: kFastAnimationDuration,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor),
          ),
          alignment: Alignment.center,
          child: Row(
            spacing: 4,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 18, color: iconTextColor),

              Flexible(
                child: Text(
                  text,
                  style: TextStyle(
                    color: iconTextColor,
                    fontSize: 12,
                    fontWeight: fontWeight,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
