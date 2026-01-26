import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class UnderlineTabs extends StatelessWidget implements PreferredSizeWidget {
  const UnderlineTabs({
    required this.tabs,
    super.key,
    this.controller,
    this.onSettingsTap,
    this.onTap,
  });

  final TabController? controller;
  final VoidCallback? onSettingsTap;
  final ValueChanged<int>? onTap;
  final List<String> tabs;

  @override
  Size get preferredSize => const Size.fromHeight(52);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final Color tertiaryColor = colorScheme.tertiary;
    final Color labelColor = kBlackColor;
    final Color unselectedColor = kDarkWhiteColor;
    final TextStyle labelStyle = const TextStyle(fontSize: 25);
    final TextStyle unselectedStyle = TextStyle(
      fontSize: 20,
      color: unselectedColor,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Material(
        color: theme.colorScheme.surface,
        child: SafeArea(
          bottom: false,
          right: false,
          left: false,
          child: Row(
            children: <Widget>[
              Expanded(
                child: TabBar(
                  controller: controller,
                  isScrollable: true,
                  labelColor: labelColor,
                  unselectedLabelColor: unselectedColor,
                  labelStyle: labelStyle,
                  unselectedLabelStyle: unselectedStyle,
                  onTap: onTap,
                  indicatorSize: TabBarIndicatorSize.label,
                  splashFactory: NoSplash.splashFactory,
                  tabAlignment: TabAlignment.start,
                  // remove extra start padding (directional so it respects RTL/LTR)
                  labelPadding: const EdgeInsetsDirectional.only(
                    end: 24,
                    bottom: 8,
                  ),
                  dividerColor: colorScheme.surfaceBright.withValues(
                    alpha: 0.3,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  indicatorPadding: EdgeInsets.zero,
                  indicator: UnderlineTabIndicator(
                    borderRadius: BorderRadius.circular(100),
                    borderSide: BorderSide(color: tertiaryColor, width: 4.0),
                  ),
                  tabs: tabs
                      .map((String t) => Tab(text: t))
                      .toList(growable: false),
                ),
              ),
              if (onSettingsTap != null)
                IconButton(
                  onPressed: onSettingsTap,
                  icon: Icon(
                    Icons.settings_outlined,
                    color: theme.iconTheme.color,
                  ),
                  tooltip: LocaleKeys.settings.tr(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
