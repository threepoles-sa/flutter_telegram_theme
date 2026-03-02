import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class UnderlineTabs extends StatelessWidget implements PreferredSizeWidget {
  const UnderlineTabs({
    required this.tabs,
    super.key,
    this.controller,
    this.onSettingsTap,
    this.onTap,
    this.fillWidth = false,
    this.backgroundColor,
    this.slim = false,
  });

  final TabController? controller;
  final VoidCallback? onSettingsTap;
  final ValueChanged<int>? onTap;
  final List<String> tabs;
  final bool fillWidth;
  final Color? backgroundColor;

  /// If true, uses a more compact height and font size suitable for tight spaces
  final bool slim;

  @override
  Size get preferredSize => const Size.fromHeight(52);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final Color tertiaryColor = colorScheme.tertiary;
    final Color labelColor =
        theme.tabBarTheme.labelColor ?? colorScheme.onSurface;
    final Color unselectedColor =
        theme.tabBarTheme.unselectedLabelColor ?? colorScheme.onSurfaceVariant;
    final TextStyle labelStyle = slim
        ? const TextStyle(fontSize: 18, fontWeight: FontWeight.normal)
        : const TextStyle(fontSize: 25);
    final TextStyle unselectedStyle = slim
        ? TextStyle(
            fontSize: 16,
            color: unselectedColor,
            fontWeight: FontWeight.normal,
          )
        : TextStyle(fontSize: 20, color: unselectedColor);

    final bool isScrollable = !fillWidth;
    final TabAlignment alignment = fillWidth
        ? TabAlignment.fill
        : TabAlignment.start;
    final EdgeInsetsGeometry barPadding = fillWidth
        ? EdgeInsets.zero
        : const EdgeInsets.symmetric(horizontal: 28);
    final EdgeInsetsGeometry labelPadding = fillWidth
        ? EdgeInsets.zero
        : const EdgeInsetsDirectional.only(end: 24, bottom: 8);
    final TabBarIndicatorSize indicatorSize = fillWidth
        ? TabBarIndicatorSize.tab
        : TabBarIndicatorSize.label;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          theme.appBarTheme.systemOverlayStyle ??
          const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
      child: Material(
        color: backgroundColor ?? Colors.transparent,
        child: SafeArea(
          bottom: false,
          right: false,
          left: false,
          child: Row(
            children: <Widget>[
              Expanded(
                child: TabBar(
                  key: Key(
                    'underline_tab_bar_${tabs.join("_")}_${context.locale.languageCode}',
                  ),
                  controller: controller,
                  isScrollable: isScrollable,
                  labelColor: labelColor,
                  unselectedLabelColor: unselectedColor,
                  labelStyle: labelStyle,
                  unselectedLabelStyle: unselectedStyle,
                  onTap: onTap,
                  indicatorSize: indicatorSize,
                  splashFactory: NoSplash.splashFactory,
                  tabAlignment: alignment,
                  // remove extra start padding (directional so it respects RTL/LTR)
                  labelPadding: labelPadding,
                  dividerColor: colorScheme.surfaceBright.withValues(
                    alpha: 0.3,
                  ),
                  padding: barPadding,
                  indicatorPadding: EdgeInsets.zero,
                  indicator: UnderlineTabIndicator(
                    borderRadius: BorderRadius.circular(100),
                    borderSide: BorderSide(color: tertiaryColor, width: 4.0),
                    insets: fillWidth
                        ? const EdgeInsets.symmetric(horizontal: 30)
                        : EdgeInsets.zero,
                  ),
                  tabs: tabs
                      .map(
                        (String t) => Tab(
                          key: ValueKey(
                            'underline_tab_$t-${context.locale.languageCode}',
                          ),
                          text: t.tr(),
                        ),
                      )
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
