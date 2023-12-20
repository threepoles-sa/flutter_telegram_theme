import 'package:flutter/cupertino.dart';
import 'package:responsive_framework/responsive_breakpoints.dart';
import 'package:responsive_framework/responsive_value.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

extension ResponsiveX on BuildContext {
  /// Returns the [ResponsiveBreakpointsData] of the current context.
  ResponsiveBreakpointsData get responsiveBreakpoints =>
      ResponsiveBreakpoints.of(this);

  /// Is the current device a mobile?
  bool get isMobile => ResponsiveBreakpoints.of(this).isMobile;

  /// Is the current device a tablet?
  bool get isTablet => ResponsiveBreakpoints.of(this).isTablet;

  /// Is the current device a desktop?
  bool get isDesktop => ResponsiveBreakpoints.of(this).isDesktop;

  double get smallTitleSize {
    final double defaultValue = textTheme.bodySmall?.fontSize ?? 15;
    return ResponsiveValue<double>(
          this,
          defaultValue: defaultValue,
          conditionalValues: <Condition<double>>[
            Condition<double>.smallerThan(
              name: MOBILE,
              value: defaultValue,
            ),
            Condition<double>.largerThan(
              name: TABLET,
              value: defaultValue + 10,
            ),
          ],
        ).value ??
        defaultValue;
  }

  double get mediumTitleSize {
    final double defaultValue = textTheme.bodyMedium?.fontSize ?? 20;
    return ResponsiveValue<double>(
          this,
          defaultValue: defaultValue,
          conditionalValues: <Condition<double>>[
            Condition<double>.smallerThan(
              name: MOBILE,
              value: defaultValue,
            ),
            Condition<double>.largerThan(
              name: TABLET,
              value: defaultValue + 10,
            ),
          ],
        ).value ??
        defaultValue;
  }

  double get largeTitleSize {
    final double defaultValue = textTheme.bodyLarge?.fontSize ?? 25;
    return ResponsiveValue<double>(
          this,
          defaultValue: defaultValue,
          conditionalValues: <Condition<double>>[
            Condition<double>.smallerThan(
              name: MOBILE,
              value: defaultValue,
            ),
            Condition<double>.largerThan(
              name: TABLET,
              value: defaultValue + 10,
            ),
          ],
        ).value ??
        defaultValue;
  }
}
