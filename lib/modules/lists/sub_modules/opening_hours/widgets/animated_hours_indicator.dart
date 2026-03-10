import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class AnimatedHoursIndicator extends StatefulWidget {
  final bool hasChangesFromSalon;
  final bool isLoading;
  final VoidCallback? onResetToSalonDefaults;

  const AnimatedHoursIndicator({
    required this.hasChangesFromSalon,
    required this.isLoading,
    super.key,
    this.onResetToSalonDefaults,
  });

  @override
  State<AnimatedHoursIndicator> createState() => _AnimatedHoursIndicatorState();
}

class _AnimatedHoursIndicatorState extends State<AnimatedHoursIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Color?> _backgroundColorAnimation;
  late Animation<Color?> _textColorAnimation;
  late Animation<Color?> _iconColorAnimation;
  bool _animationsInitialized = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: kAnimationDuration,
      vsync: this,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_animationsInitialized) {
      final Color primaryColor =
          Theme.of(context).elevatedButtonTheme.style?.backgroundColor?.resolve(
            <WidgetState>{WidgetState.pressed},
          ) ??
          Colors.transparent;

      _backgroundColorAnimation =
          ColorTween(
            begin: context.appColors.successContainer,
            end: kTransparent,
          ).animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Curves.easeInOut,
            ),
          );

      _textColorAnimation =
          ColorTween(
            begin: context.appColors.statusSuccess,
            end: primaryColor,
          ).animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Curves.easeInOut,
            ),
          );

      _iconColorAnimation =
          ColorTween(
            begin: context.appColors.statusSuccess,
            end: primaryColor,
          ).animate(
            CurvedAnimation(
              parent: _animationController,
              curve: Curves.easeInOut,
            ),
          );

      _animationsInitialized = true;

      if (widget.hasChangesFromSalon) {
        _animationController.forward();
      }
    }
  }

  @override
  void didUpdateWidget(AnimatedHoursIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hasChangesFromSalon != widget.hasChangesFromSalon) {
      if (widget.hasChangesFromSalon) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (BuildContext context, Widget? child) => Container(
        decoration: BoxDecoration(
          color: _backgroundColorAnimation.value,
          borderRadius: BorderRadius.circular(20),
        ),
        child: AnimatedSwitcher(
          duration: kAnimationDuration,
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (Widget child, Animation<double> animation) =>
              FadeTransition(opacity: animation, child: child),
          child: widget.hasChangesFromSalon
              ? _buildResetButton(theme, textTheme)
              : _buildSalonBadge(textTheme),
        ),
      ),
    );
  }

  Widget _buildResetButton(ThemeData theme, TextTheme textTheme) =>
      ConstrainedBox(
        key: const Key('reset_button'),
        constraints: const BoxConstraints(minWidth: 0),
        child: ElevatedButton.icon(
          onPressed: widget.isLoading ? null : widget.onResetToSalonDefaults,
          style: ElevatedButton.styleFrom(
            backgroundColor: _textColorAnimation.value?.withOpacity(0.9),
            // foregroundColor: theme.colorScheme.onPrimary,
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          icon: AnimatedBuilder(
            animation: _animationController,
            builder: (BuildContext context, Widget? child) => Transform.rotate(
              angle: widget.isLoading ? _animationController.value * 2 * pi : 0,
              child: const Icon(Icons.refresh_rounded, size: 18),
            ),
          ),
          label: Text(
            LocaleKeys.reset.tr(),
            style: textTheme.bodyMedium!.copyWith(
              color: theme.elevatedButtonTheme.style?.foregroundColor?.resolve(
                <WidgetState>{},
              ),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      );

  Widget _buildSalonBadge(TextTheme textTheme) => Container(
    key: const Key('salon_badge'),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          Icons.check_circle_outline,
          size: 16,
          color: _iconColorAnimation.value,
        ),
        const SizedBox(width: 6),
        Text(
          LocaleKeys.as_salon.tr(),
          style: textTheme.labelMedium!.copyWith(
            color: _textColorAnimation.value,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    ),
  );
}
