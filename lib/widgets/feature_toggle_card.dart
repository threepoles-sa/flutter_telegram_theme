import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/widgets/animated_switch.dart';

/// A reusable toggle card widget mirroring Smart Pay design
/// but customizable for various features.
class FeatureToggleCard extends StatelessWidget {
  /// Availability notifier:
  /// - null: checking availability
  /// - true: available
  /// - false: unavailable
  final ValueListenable<bool?>? availabilityNotifier;

  /// Contextual enablement (e.g., feature allowed by selection)
  final bool isContextEnabled;

  /// Current toggle value
  final bool value;

  /// Loading state to prevent interactions
  final bool isLoading;

  /// Toggle callback
  final ValueChanged<bool> onChanged;

  /// Title text (optional). Use `titleWidget` to provide a custom header.
  final String? title;

  /// Optional custom title widget. If provided, this widget will be used
  /// instead of the `title` string for the header.
  final Widget? titleWidget;

  /// Optional subtitle resolver based on availability state.
  /// Signature: `(canUse, isAvailable, isChecking)` — kept positional to
  /// match existing call sites in the codebase.
  final String Function(bool canUse, bool isAvailable, bool isChecking)?
  subtitleResolver;

  /// Custom leading icon widget
  final Widget? icon;

  /// Optional icon color override. If provided, will be used for Icon widgets
  /// inside this card (via `IconTheme`). If null, color is derived from
  /// active/disabled state.
  final Color? iconColor;

  /// Optional header suffix widget (e.g., a tooltip icon)
  final Widget? headerSuffix;

  /// Optional tap callback executed before internal toggle
  final VoidCallback? onTap;

  const FeatureToggleCard({
    required this.isContextEnabled,
    required this.value,
    required this.isLoading,
    required this.onChanged,
    this.title,
    super.key,
    this.availabilityNotifier,
    this.subtitleResolver,
    this.icon,
    this.iconColor,
    this.titleWidget,
    this.headerSuffix,
    this.onTap,
  });

  bool get _canUse => isContextEnabled;

  bool _isCheckingAvailability(ValueListenable<bool?>? notifier) =>
      notifier != null && notifier.value == null;

  bool _isAvailable(ValueListenable<bool?>? notifier) =>
      notifier?.value == true;

  bool _isInteractive(ValueListenable<bool?>? notifier) =>
      _canUse && _isAvailable(notifier);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final AppColors appColors = theme.extension<AppColors>()!;

    return ValueListenableBuilder<bool?>(
      valueListenable: availabilityNotifier ?? ValueNotifier<bool?>(true),
      builder: (BuildContext context, bool? isAvailable, Widget? child) {
        final bool checking = _isCheckingAvailability(availabilityNotifier);
        final bool available = _isAvailable(availabilityNotifier);
        final bool interactive = _isInteractive(availabilityNotifier);
        final bool isActive = interactive && value;
        final bool showDisabledState = !_canUse || (!checking && !available);

        return Opacity(
          opacity: showDisabledState ? 0.5 : 1.0,
          child: AnimatedContainer(
            duration: kAnimationDuration,
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              borderRadius: kDefaultRadius,
              border: Border.all(
                color: isActive
                    ? appColors.primary
                    : showDisabledState
                    ? appColors.outline.withValues(alpha: 0.5)
                    : appColors.outline,
                width: isActive ? 2 : 1,
              ),
              color: isActive
                  ? appColors.primary.withValues(alpha: 0.05)
                  : Colors.transparent,
              boxShadow: isActive
                  ? <BoxShadow>[
                      BoxShadow(
                        color: appColors.primary.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: kDefaultRadius,
                onTap: interactive && !showDisabledState && !isLoading
                    ? () {
                        HapticFeedback.lightImpact();
                        onTap?.call();
                        onChanged(!value);
                      }
                    : null,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    spacing: 16,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      _buildIcon(isActive, showDisabledState, appColors),

                      Expanded(
                        child: _buildContent(
                          context,
                          textTheme,
                          isActive,
                          showDisabledState,
                          checking,
                          available,
                          appColors,
                        ),
                      ),

                      _buildToggle(showDisabledState, checking, interactive),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildIcon(bool isActive, bool isDisabled, AppColors appColors) =>
      AnimatedContainer(
        duration: kAnimationDuration,
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive
              ? appColors.primary
              : isDisabled
              ? appColors.disabledBackground.withValues(alpha: 0.3)
              : appColors.surfaceContainerHigh,
          boxShadow: isActive
              ? <BoxShadow>[
                  BoxShadow(
                    color: appColors.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: SizedBox(
          height: 32,
          width: 32,
          child: FittedBox(
            child: IconTheme(
              data: IconThemeData(
                color:
                    iconColor ??
                    (isActive
                        ? appColors.onPrimary
                        : (isDisabled
                              ? appColors.onSurfaceDisabled
                              : appColors.onSurface)),
              ),
              child: icon ?? const Icon(Icons.tune),
            ),
          ),
        ),
      );

  Widget _buildContent(
    BuildContext context,
    TextTheme textTheme,
    bool isActive,
    bool isDisabled,
    bool isChecking,
    bool isAvailable,
    AppColors appColors,
  ) => Column(
    spacing: 4,
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.center,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      // Header: title + optional suffix (e.g., tooltip)
      AnimatedDefaultTextStyle(
        duration: kAnimationDuration,
        style:
            textTheme.titleLarge?.copyWith(
              color: isActive
                  ? appColors.primary
                  : isDisabled
                  ? appColors.onSurfaceDisabled
                  : appColors.onSurface,
              fontWeight: FontWeight.bold,
            ) ??
            const TextStyle(),
        child: Row(
          spacing: 8,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Flexible(
              child:
                  titleWidget ??
                  (title != null ? Text(title!) : const SizedBox.shrink()),
            ),

            if (headerSuffix != null) headerSuffix!,
          ],
        ),
      ),

      // Subtitle
      if (subtitleResolver != null)
        AnimatedDefaultTextStyle(
          duration: kAnimationDuration,
          style:
              textTheme.bodyMedium?.copyWith(
                color: isDisabled
                    ? appColors.onSurfaceSecondary.withValues(alpha: 0.5)
                    : appColors.onSurfaceSecondary,
              ) ??
              const TextStyle(),
          child: Text(
            _getSubtitleText(
              isChecking: isChecking,
              isAvailable: isAvailable,
              canUse: _canUse,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ],
  );

  Widget _buildToggle(bool isDisabled, bool isLoading, bool interactive) =>
      IgnorePointer(
        ignoring: isDisabled || isLoading,
        child: AnimatedOpacity(
          duration: kAnimationDuration,
          opacity: isDisabled ? 0.4 : 1.0,
          child: Transform.scale(
            scale: 1.1,
            child: AnimatedSwitch(
              value: value && interactive,
              loading: isLoading,
              onChanged: interactive && !isDisabled
                  ? (bool val) {
                      HapticFeedback.lightImpact();
                      onChanged(val);
                    }
                  : null,
            ),
          ),
        ),
      );

  String _getSubtitleText({
    required bool isChecking,
    required bool isAvailable,
    required bool canUse,
  }) {
    if (subtitleResolver != null) {
      return subtitleResolver!(canUse, isAvailable, isChecking);
    }
    if (isChecking) {
      return 'Checking availability…';
    }
    if (!isAvailable) {
      return 'Not available on this device';
    }
    if (!canUse) {
      return 'Currently disabled';
    }
    return '';
  }
}
