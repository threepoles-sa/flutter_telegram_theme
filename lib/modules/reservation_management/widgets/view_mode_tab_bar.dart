import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/app_choice_chip.dart';

class ViewModeTabBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;
  final Object? groupId;

  const ViewModeTabBar({
    required this.currentIndex,
    this.onTap,
    this.groupId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final Object keySeed = groupId ?? identityHashCode(context);

    return Container(
      key: ValueKey('view_mode_tab_bar_$keySeed'),
      height: 60,
      margin: const EdgeInsetsDirectional.only(end: 16),
      child: Row(
        spacing: 8,
        children: <Widget>[
          // 0 - List view
          _buildTabButton(
            context,
            0,
            null,
            LocaleKeys.list.tr(),
            svgAsset: AppStrings.listFilledIcon,
          ),

          // 1 - Current day view
          _buildTabButton(
            context,
            1,
            null,
            LocaleKeys.today.tr(),
            iconWidget: const Icon(FontAwesomeIcons.calendarCheck, size: 18),
          ),

          // 2 - 3-days view
          _buildTabButton(
            context,
            2,
            null,
            '3 ${LocaleKeys.days.tr()}',
            svgAsset: AppStrings.viewDayIcon,
          ),

          // 3 - Month view
          _buildTabButton(
            context,
            3,
            null,
            LocaleKeys.month.tr(),
            svgAsset: AppStrings.calendarMonthOutlineIcon,
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(
    BuildContext context,
    int index,
    IconData? icon,
    String text, {
    Widget? iconWidget,
    String? svgAsset,
  }) {
    final bool isSelected = currentIndex == index;

    final Object keySeed = groupId ?? identityHashCode(context);

    // Resolve icon color from chip theme so SVGs adapt to dark mode.
    final ChipThemeData chipTheme = ChipTheme.of(context);
    final Color iconColor = isSelected
        ? (chipTheme.secondaryLabelStyle?.color ??
              Theme.of(context).colorScheme.onPrimary)
        : (chipTheme.labelStyle?.color ??
              Theme.of(context).colorScheme.onSurface);

    final Widget resolvedIcon = svgAsset != null
        ? SvgPicture.asset(
            svgAsset,
            width: 18,
            height: 18,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
          )
        : IconTheme(
            data: IconThemeData(color: iconColor, size: 18),
            child: iconWidget ?? Icon(icon, size: 18),
          );

    return AppChoiceChip(
      key: ValueKey('view_mode_tab_${keySeed}_$index'),
      label: Row(
        spacing: 4,
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          resolvedIcon,

          if (isSelected)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(text),
            ),
        ],
      ),
      selected: isSelected,
      onSelected: (bool _) => onTap?.call(index),
    );
  }
}
