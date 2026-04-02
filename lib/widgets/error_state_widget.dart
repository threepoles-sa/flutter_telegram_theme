import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

/// A beautiful, reusable error state widget that displays error information
/// with enhanced animations, gradients, and customizable messages.
/// Features smooth animations, modern design, and optional retry functionality.
class ErrorStateWidget extends StatelessWidget {
  /// The error message to display. If null, uses the localized default error message.
  final String? errorMessage;

  /// The title for the error. If null, uses the localized default error title.
  final String? errorTitle;

  /// Callback function for retry action. If provided, shows a beautifully animated retry button.
  final VoidCallback? onRetry;

  /// Custom icon to display. If null, uses the default warning icon.
  final IconData? customIcon;

  /// Custom color for the error elements. If null, uses the app's error color.
  final Color? customColor;

  /// Text for the action button. If null, uses the localized "Try Again" text.
  final String? actionButtonText;

  const ErrorStateWidget({
    super.key,
    this.errorMessage,
    this.errorTitle,
    this.onRetry,
    this.customIcon,
    this.customColor,
    this.actionButtonText,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final Color errorColor = customColor ?? context.appColors.error;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(kDefaultPadding * 1.5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          // Animated Error Icon with enhanced styling
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 1200),
            tween: Tween<double>(begin: 0.0, end: 1.0),
            curve: Curves.elasticOut,
            builder: (BuildContext context, double value, Widget? child) =>
                Transform.scale(
              scale: value,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    colors: <Color>[
                      errorColor.withValues(alpha: 0.05),
                      errorColor.withValues(alpha: 0.15),
                      errorColor.withValues(alpha: 0.08),
                    ],
                    stops: const <double>[0.0, 0.7, 1.0],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.appColors.errorContainer,
                    width: 2,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: context.appColors.errorContainer,
                      blurRadius: 20,
                      spreadRadius: 0,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  customIcon ?? Icons.warning_amber_rounded,
                  size: 60,
                  color: errorColor,
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Enhanced Error Title with slide animation
          TweenAnimationBuilder<Offset>(
            duration: const Duration(milliseconds: 800),
            tween: Tween<Offset>(
              begin: const Offset(0, 0.5),
              end: Offset.zero,
            ),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, Offset offset, Widget? child) =>
                Transform.translate(
              offset: offset * 20,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 600),
                opacity: 1.0,
                child: Text(
                  errorTitle ?? LocaleKeys.error_title.tr(),
                  style: textTheme.headlineSmall?.copyWith(
                    color: context.appColors.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    letterSpacing: -0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Enhanced Error Message without container
          TweenAnimationBuilder<Offset>(
            duration: const Duration(milliseconds: 1000),
            tween: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, Offset offset, Widget? child) =>
                Transform.translate(
              offset: offset * 30,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 800),
                opacity: 1.0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    errorMessage ?? LocaleKeys.error_message.tr(),
                    style: textTheme.bodyLarge?.copyWith(
                      color: context.appColors.onSurface,
                      fontSize: 16,
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Enhanced Action Button with beautiful styling
          if (onRetry != null)
            TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 1200),
              tween: Tween<double>(begin: 0.0, end: 1.0),
              curve: Curves.easeOutBack,
              builder: (BuildContext context, double value, Widget? child) =>
                  Transform.scale(
                scale: value,
                child: Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(kRadius * 1.5),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: context.appColors.primary.withValues(alpha: 0.3),
                        blurRadius: 12,
                        spreadRadius: 0,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.appColors.primary,
                      foregroundColor: context.appColors.onPrimary,
                      elevation: 0,
                      shadowColor: kTransparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(kRadius * 1.5),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                    icon: TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 2000),
                      tween: Tween<double>(begin: 0.0, end: 1.0),
                      curve: Curves.elasticOut,
                      builder: (BuildContext context, double rotation, Widget? child) => Transform.rotate(
                        angle: rotation * 6.28, // Full rotation
                        child: const Icon(
                          Icons.refresh_rounded,
                          size: 20,
                        ),
                      ),
                    ),
                    label: Text(
                      actionButtonText ?? LocaleKeys.retry.tr(),
                      style: textTheme.labelLarge?.copyWith(
                        color: context.appColors.onPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        letterSpacing: 0.5,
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
}
