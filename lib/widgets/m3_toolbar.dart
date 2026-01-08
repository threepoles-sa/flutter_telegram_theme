import 'package:flutter/material.dart';

class M3ToolbarAction {
  const M3ToolbarAction({
    required this.child,
    required this.tooltip,
    this.title,
    this.constraints,
    this.padding = const EdgeInsets.all(8),
  });

  /// Any widget (Icon, SvgPicture, CircleAvatar, etc.)
  final Widget child;

  final String tooltip;

  /// Optional title displayed under the action (small label)
  final String? title;

  /// Optional size constraints for the action's child.
  final BoxConstraints? constraints;

  /// Keeps spacing similar to IconButton.
  final EdgeInsetsGeometry padding;
}

class M3FloatingToolbar extends StatelessWidget {
  const M3FloatingToolbar({
    required this.actions,
    super.key,
    this.primaryAction,
    this.overflowItems = const <PopupMenuEntry<Object>>[],
    this.onOverflowSelected,
    this.visible = true,
    this.vibrant = true,
    this.maxWidth = 560,
    this.horizontalPadding = 16,
    this.bottomPadding = 12,
    this.alignment = MainAxisAlignment.center,
  });

  final List<M3ToolbarAction> actions;

  /// The separate circular button on the right (like reply).
  final Widget? primaryAction;

  /// Optional overflow menu items (3-dot menu).
  final List<PopupMenuEntry<Object>> overflowItems;
  final ValueChanged<Object>? onOverflowSelected;

  /// Show/hide with a subtle motion.
  final bool visible;

  /// Vibrant: use primaryContainer; Standard: use surfaceContainer-like color.
  final bool vibrant;

  final double maxWidth;
  final double horizontalPadding;
  final double bottomPadding;
  final MainAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme cs = theme.colorScheme;

    // Use container colors for expressive “contained” look.
    final Color bg = vibrant ? cs.primaryContainer : cs.surfaceContainerHigh;
    final Color fg = vibrant ? cs.onPrimaryContainer : cs.onSurfaceVariant;

    final Material pill = actions.isEmpty
        ? const Material()
        : Material(
            color: bg,
            elevation: 6,
            surfaceTintColor: cs.surfaceTint,
            shadowColor: Colors.black.withValues(alpha: 0.25),
            shape: const StadiumBorder(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (final M3ToolbarAction a in actions)
                    Tooltip(
                      message: a.tooltip,
                      child: Padding(
                        padding: a.padding,
                        child: Builder(
                          builder: (BuildContext _) {
                            final String label = (a.title?.isNotEmpty ?? false)
                                ? a.title!
                                : a.tooltip;

                            return ConstrainedBox(
                              constraints:
                                  a.constraints ?? const BoxConstraints(),
                              child: Column(
                                spacing: 4,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  IconTheme.merge(
                                    data: IconThemeData(color: fg),
                                    child: a.child,
                                  ),
                                  if (label.isNotEmpty)
                                    Text(
                                      label,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(color: fg),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  if (overflowItems.isNotEmpty) ...<Widget>[
                    const SizedBox(width: 4),
                    PopupMenuButton<Object>(
                      tooltip: 'More',
                      onSelected: onOverflowSelected,
                      itemBuilder: (_) => overflowItems,
                      icon: Icon(Icons.more_vert, color: fg),
                    ),
                  ],
                ],
              ),
            ),
          );

    // Layout matches the screenshot: pill + separate circular action.
    final SafeArea content = SafeArea(
      minimum: EdgeInsets.fromLTRB(
        horizontalPadding,
        0,
        horizontalPadding,
        bottomPadding,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Row(
            spacing: 12,
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: alignment,
            children: <Widget>[
              Flexible(child: pill),
              if (primaryAction != null) primaryAction!,
            ],
          ),
        ),
      ),
    );

    return AnimatedSlide(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      offset: visible ? Offset.zero : const Offset(0, 0.25),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: visible ? 1 : 0,
        child: content,
      ),
    );
  }
}
