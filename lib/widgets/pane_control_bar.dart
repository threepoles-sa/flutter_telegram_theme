import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/models/pane_display_mode.dart';

/// A control bar displayed at the top of each pane in a split view.
/// Shows as a simple horizontal bar/handle that opens a popup menu when clicked.
class PaneControlBar extends StatelessWidget {
  /// Type of pane this control bar belongs to (master or detail)
  final PaneType paneType;

  /// Current display mode of the split view
  final PaneDisplayMode currentMode;

  /// Title to display in the control bar (not used in current design)
  final String? title;

  /// Border radius for rounded top corners
  final double borderRadius;

  /// Callback when user selects "Expand" from menu
  final VoidCallback? onExpand;

  /// Callback when user selects "Maximize" from menu
  final VoidCallback? onMaximize;

  /// Callback when user selects "Close" from menu (detail pane only)
  final VoidCallback? onClose;

  /// Callback when user selects "Split" from menu (return to 50/50)
  final VoidCallback? onSplit;

  const PaneControlBar({
    required this.paneType,
    required this.currentMode,
    super.key,
    this.title,
    this.borderRadius = 16.0,
    this.onExpand,
    this.onMaximize,
    this.onClose,
    this.onSplit,
  });

  // Static cache for menu widths to prevent redundant text measurement during animations
  static final Map<String, double> _widthCache = <String, double>{};

  double _calculateMenuWidth(BuildContext context) {
    final List<String> texts = <String>[];
    if (onExpand != null) texts.add(LocaleKeys.expand.tr());
    if (onMaximize != null) texts.add(LocaleKeys.maximize.tr());
    if (onSplit != null) texts.add(LocaleKeys.split.tr());
    if (onClose != null && paneType == PaneType.detail) {
      texts.add(LocaleKeys.close.tr());
    }

    if (texts.isEmpty) return 150.0;

    final ThemeData theme = Theme.of(context);
    final TextStyle style = theme.textTheme.bodyLarge ?? const TextStyle();

    // Create a cache key from the combined texts and font style
    final String cacheKey = '${texts.join('|')}_${style.fontSize}_${style.fontWeight}_${style.fontFamily}';
    if (_widthCache.containsKey(cacheKey)) {
      return _widthCache[cacheKey]!;
    }

    double maxTextWidth = 0;
    for (final String text in texts) {
      final TextPainter textPainter = TextPainter(
        text: TextSpan(text: text, style: style),
        maxLines: 1,
        textDirection: Directionality.of(context),
      )..layout();
      if (textPainter.width > maxTextWidth) maxTextWidth = textPainter.width;
    }

    // 16(padding) + 16(icon) + 12(gap) + text + 16(padding) + 20(safety)
    final double width = (maxTextWidth + 80).clamp(150.0, 300.0);
    
    // Cache the result (limit cache size to prevent memory leaks)
    if (_widthCache.length > 50) _widthCache.clear();
    _widthCache[cacheKey] = width;
    
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double menuWidth = _calculateMenuWidth(context);

    return SizedBox(
      height: 36,
      child: Center(
        child: SizedBox(
          width: menuWidth,
          child: PopupMenuButton<String>(
            onSelected: (String value) {
              switch (value) {
                case 'expand':
                  onExpand?.call();
                case 'maximize':
                  onMaximize?.call();
                case 'close':
                  onClose?.call();
                case 'split':
                  onSplit?.call();
              }
            },
            itemBuilder: (BuildContext context) => _buildMenuItems(context),
            // Use an anchor that is the exact same width as the menu
            // with the handle centered inside it. This forces perfect
            // center-to-center alignment regardless of screen position.
            constraints: BoxConstraints(
              minWidth: menuWidth,
              maxWidth: menuWidth,
            ),
            position: PopupMenuPosition.under,
            padding: EdgeInsets.zero,
            child: Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<PopupMenuEntry<String>> _buildMenuItems(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<PopupMenuEntry<String>> menuItems = <PopupMenuEntry<String>>[];

    // Expand option
    if (onExpand != null) {
      menuItems.add(
        PopupMenuItem<String>(
          value: 'expand',
          child: Row(
            children: <Widget>[
              Icon(
                FontAwesomeIcons.maximize,
                size: 16,
                color: theme.colorScheme.onSurface,
              ),
              const SizedBox(width: 12),
              Text(LocaleKeys.expand.tr()),
            ],
          ),
        ),
      );
    }

    // Maximize option
    if (onMaximize != null) {
      menuItems.add(
        PopupMenuItem<String>(
          value: 'maximize',
          child: Row(
            children: <Widget>[
              Icon(
                FontAwesomeIcons.expand,
                size: 16,
                color: theme.colorScheme.onSurface,
              ),
              const SizedBox(width: 12),
              Text(LocaleKeys.maximize.tr()),
            ],
          ),
        ),
      );
    }

    // Split option (show when not in balanced mode)
    if (onSplit != null) {
      menuItems.add(
        PopupMenuItem<String>(
          value: 'split',
          child: Row(
            children: <Widget>[
              Icon(
                Icons.vertical_split,
                size: 16,
                color: theme.colorScheme.onSurface,
              ),
              const SizedBox(width: 12),
              Text(LocaleKeys.split.tr()),
            ],
          ),
        ),
      );
    }

    // Close option (detail pane only) - Now at the end
    if (onClose != null && paneType == PaneType.detail) {
      menuItems.add(
        PopupMenuItem<String>(
          value: 'close',
          child: Row(
            children: <Widget>[
              Icon(
                FontAwesomeIcons.xmark,
                size: 16,
                color: theme.colorScheme.onSurface,
              ),
              const SizedBox(width: 12),
              Text(LocaleKeys.close.tr()),
            ],
          ),
        ),
      );
    }

    return menuItems;
  }
}
