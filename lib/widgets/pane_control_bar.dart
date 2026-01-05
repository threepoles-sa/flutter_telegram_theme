import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/models/pane_display_mode.dart';

/// A control bar displayed at the top of each pane in a split view.
/// Shows as a simple horizontal bar/handle that opens a custom overlay menu when clicked.
class PaneControlBar extends StatefulWidget {
  /// Type of pane this control bar belongs to (master or detail)
  final PaneType paneType;

  /// Current display mode of the split view
  final PaneDisplayMode currentMode;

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
    this.borderRadius = 16.0,
    this.onExpand,
    this.onMaximize,
    this.onClose,
    this.onSplit,
  });

  @override
  State<PaneControlBar> createState() => _PaneControlBarState();
}

class _PaneControlBarState extends State<PaneControlBar>
    with SingleTickerProviderStateMixin {
  OverlayEntry? _overlayEntry;
  late AnimationController _menuAnimationController;
  final LayerLink _layerLink = LayerLink();

  @override
  void initState() {
    super.initState();
    _menuAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  void dispose() {
    _removeOverlay();
    _menuAnimationController.dispose();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _showMenu() {
    if (_overlayEntry != null) return;

    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    _menuAnimationController.forward();
  }

  Future<void> _hideMenu() async {
    await _menuAnimationController.reverse();
    _removeOverlay();
  }

  OverlayEntry _createOverlayEntry() {
    final double menuWidth = _calculateMenuWidth(context);

    // Calculate alignment offset to center menu under the handle
    // The handle is width 40, centered in the control bar.
    // Menu is menuWidth. Handle center is size.width / 2.
    // To center menu, we need menu.center = handle.center.
    // Offset is added to the start of the CompositedTransformTarget.
    // Target is only the 40px handle. Target center is 20.
    // Menu center is menuWidth / 2.
    // Offset x = 20 - (menuWidth / 2).
    final double offsetX = 20 - (menuWidth / 2);

    return OverlayEntry(
      builder: (BuildContext context) => Stack(
        children: <Widget>[
          // Transparent barrier to close on tap outside
          GestureDetector(
            onTap: _hideMenu,
            behavior: HitTestBehavior.opaque,
            child: Container(
              color: Colors.transparent,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: Offset(offsetX, 0),
            child: FadeTransition(
              opacity: _menuAnimationController,
              child: ScaleTransition(
                scale: CurvedAnimation(
                  parent: _menuAnimationController,
                  curve: Curves.easeOutBack,
                ),
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Material(
                    elevation: 12,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    color: Theme.of(context).cardColor,
                    child: Container(
                      width: menuWidth,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context).dividerColor.withOpacity(0.05),
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          // Dots Header (Clickable to close)
                          InkWell(
                            onTap: _hideMenu,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: _buildHandleDots(context, active: true),
                            ),
                          ),
                          Divider(
                            height: 1,
                            color: Theme.of(context).dividerColor.withOpacity(0.1),
                          ),
                          // Actions
                          if (widget.onExpand != null)
                            _buildActionItem(
                              context,
                              icon: FontAwesomeIcons.maximize,
                              text: LocaleKeys.expand.tr(),
                              onTap: () {
                                _hideMenu();
                                widget.onExpand?.call();
                              },
                            ),
                          if (widget.onMaximize != null)
                            _buildActionItem(
                              context,
                              icon: FontAwesomeIcons.expand,
                              text: LocaleKeys.maximize.tr(),
                              onTap: () {
                                _hideMenu();
                                widget.onMaximize?.call();
                              },
                            ),
                          if (widget.onSplit != null)
                            _buildActionItem(
                              context,
                              icon: Icons.vertical_split,
                              text: LocaleKeys.split.tr(),
                              onTap: () {
                                _hideMenu();
                                widget.onSplit?.call();
                              },
                            ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(
    BuildContext context, {
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    final ThemeData theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: <Widget>[
            Icon(
              icon,
              size: 16,
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            const SizedBox(width: 12),
            Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHandleDots(BuildContext context, {bool active = false}) {
    final ThemeData theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(
        3,
        (int index) => Container(
          width: 4,
          height: 4,
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface.withOpacity(active ? 0.6 : 0.3),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  double _calculateMenuWidth(BuildContext context) {
    final List<String> texts = <String>[];
    if (widget.onExpand != null) texts.add(LocaleKeys.expand.tr());
    if (widget.onMaximize != null) texts.add(LocaleKeys.maximize.tr());
    if (widget.onSplit != null) texts.add(LocaleKeys.split.tr());

    if (texts.isEmpty) return 180.0;

    final ThemeData theme = Theme.of(context);
    final TextStyle style = theme.textTheme.bodyMedium ?? const TextStyle();

    double maxTextWidth = 0;
    for (final String text in texts) {
      final TextPainter textPainter = TextPainter(
        text: TextSpan(text: text, style: style),
        maxLines: 1,
        textDirection: Directionality.of(context),
      )..layout();
      if (textPainter.width > maxTextWidth) maxTextWidth = textPainter.width;
    }

    // icon(16) + gap(12) + text + horizontal_padding(32) + safety(20)
    return (maxTextWidth + 80).clamp(180.0, 300.0);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return SizedBox(
      height: 36,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: <Widget>[
            // Close icon at the start (detail pane only)
            if (widget.paneType == PaneType.detail && widget.onClose != null)
              IconButton(
                onPressed: widget.onClose,
                icon: const Icon(FontAwesomeIcons.xmark),
                iconSize: 18,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                color: theme.colorScheme.onSurface.withOpacity(0.5),
                tooltip: LocaleKeys.close.tr(),
              ),

            // Spacer to center the handle
            const Spacer(),

            // 3-dot horizontal handle/menu trigger
            CompositedTransformTarget(
              link: _layerLink,
              child: GestureDetector(
                onTap: _showMenu,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 40,
                  height: 36,
                  alignment: Alignment.center,
                  child: _buildHandleDots(context),
                ),
              ),
            ),

            // Spacer for symmetrical balancing if close button is present
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
