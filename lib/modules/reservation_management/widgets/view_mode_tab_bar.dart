import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class ViewModeTabBar extends StatelessWidget {
  final TabController controller;
  final ValueChanged<int>? onTap;

  const ViewModeTabBar({required this.controller, this.onTap, super.key});

  @override
  Widget build(BuildContext context) => TabBar(
      controller: controller,
      onTap: onTap,
      isScrollable: false,
      indicatorSize: TabBarIndicatorSize.tab,
      splashFactory: NoSplash.splashFactory,
      overlayColor: WidgetStateProperty.all<Color>(kTransparent),
      unselectedLabelColor: kBlackColor900,
      indicatorColor: kBlackColor900,
      labelColor: kBlackColor,
      dividerColor: kTransparent,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      indicator: const BoxDecoration(
        color: kPrimaryColor,
        borderRadius: kDefaultRadius,
      ),
      tabs: <Widget>[
        Tab(icon: const Icon(Icons.list, size: 20), text: LocaleKeys.list.tr()),
        Tab(
          icon: const Icon(Icons.calendar_month, size: 20),
          text: LocaleKeys.calendar.tr(),
        ),
        Tab(
          icon: const Icon(Icons.view_week, size: 20),
          text: LocaleKeys.week.tr(),
        ),
        Tab(
          icon: const Icon(Icons.view_day, size: 20),
          text: '3 ${LocaleKeys.days.tr()}',
        ),
      ],
    );
}
