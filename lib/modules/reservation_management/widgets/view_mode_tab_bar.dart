import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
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
      height: 50,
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

          // 2 - Month view
          _buildTabButton(
            context,
            2,
            Icons.calendar_month,
            LocaleKeys.month.tr(),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(
    BuildContext context,
    int index,
    IconData icon,
    String text,
  ) {
    final bool isSelected = currentIndex == index;

    final Object keySeed = groupId ?? identityHashCode(context);

    return AppChoiceChip(
      key: ValueKey('view_mode_tab_${keySeed}_$index'),
      label: Row(
        spacing: 4,
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 18),

          if (isSelected)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                text,
              ),
            ),
        ],
      ),
      selected: isSelected,
      onSelected: (bool _) => onTap?.call(index),
    );
  }
}
