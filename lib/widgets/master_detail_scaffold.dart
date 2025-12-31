import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

/// A generic wrapper that handles:
/// 1. Responsive layout (Split vs Stack)
/// 2. Showing the List or the Placeholder on desktop
///
/// Usage:
/// ```dart
/// MasterDetailScaffold(
///   title: 'Items',
///   placeholderText: 'Select an item',
///   listWidget: MyListWidget(),
/// )
/// ```
class MasterDetailScaffold extends StatelessWidget {
  /// The widget to display in the sidebar (desktop) or as the list page content.
  final Widget listWidget;

  /// Text to display in the detail placeholder when no item is selected.
  final String? placeholderText;

  /// Title for the sidebar AppBar on desktop.
  final String title;

  /// Optional width ratio for the sidebar (0.0 - 1.0). Defaults to 0.4.
  final double sidebarWidthRatio;

  const MasterDetailScaffold({
    required this.listWidget,
    super.key,
    this.placeholderText,
    this.title = 'List',
    this.sidebarWidthRatio = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLarge = context.isLargerThanTablet;

    // Use LayoutBuilder to get the ACTUAL available width (excluding nav rail)
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) => Scaffold(
        body: Row(
          children: <Widget>[
            // SIDEBAR (Desktop Only)
            if (isLarge)
              SizedBox(
                // Use constraints.maxWidth for actual available width
                width: constraints.maxWidth * sidebarWidthRatio,
                child: Scaffold(
                  appBar: AppBar(
                    title: Text(title),
                    elevation: 0,
                    automaticallyImplyLeading: false,
                  ),
                  body: listWidget,
                ),
              ),

            if (isLarge) const VerticalDivider(width: 1, thickness: 1),

            // MAIN CONTENT AREA (Router Outlet)
            Expanded(
              child: AutoRouter(
                builder: (BuildContext context, Widget child) {
                  // KEY: Use context.router.current.path to check if at root
                  final bool isRoot = context.router.current.path == '';

                  if (isLarge && isRoot) {
                    return _DetailPlaceholder(
                      text: placeholderText ??
                          LocaleKeys.select_item_to_view_details.tr(),
                    );
                  }

                  return child;
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Internal placeholder widget for the detail pane.
class _DetailPlaceholder extends StatelessWidget {
  final String text;

  const _DetailPlaceholder({required this.text});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(
          Icons.touch_app_outlined,
          size: 64,
          color: Theme.of(context).colorScheme.primary.withAlpha(100),
        ),
        const SizedBox(height: 16),
        Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
