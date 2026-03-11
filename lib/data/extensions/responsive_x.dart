import 'package:flutter/cupertino.dart';
import 'package:responsive_framework/responsive_framework.dart';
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

  /// Is the current device larger than tablet? (desktop, 4K, etc.)
  bool get isLargerThanTablet =>
      ResponsiveBreakpoints.of(this).largerThan(TABLET);

  /// Is the current device larger than mobile
  bool get isLargerThanMobile =>
      ResponsiveBreakpoints.of(this).largerThan(MOBILE);

  /// Is the current device 4K or larger? (>1920px)
  bool get is4K => ResponsiveBreakpoints.of(this).largerThan(DESKTOP);

  double get smallTitleSize {
    final double defaultValue = textTheme.bodySmall?.fontSize ?? 15;
    return ResponsiveValue<double>(
      this,
      defaultValue: defaultValue,
      conditionalValues: <Condition<double>>[
        Condition<double>.smallerThan(name: MOBILE, value: defaultValue),
        Condition<double>.largerThan(name: TABLET, value: defaultValue + 10),
      ],
    ).value;
  }

  double get mediumTitleSize {
    final double defaultValue = textTheme.bodyMedium?.fontSize ?? 20;
    return ResponsiveValue<double>(
      this,
      defaultValue: defaultValue,
      conditionalValues: <Condition<double>>[
        Condition<double>.smallerThan(name: MOBILE, value: defaultValue),
        Condition<double>.largerThan(name: TABLET, value: defaultValue + 10),
      ],
    ).value;
  }

  double get largeTitleSize {
    final double defaultValue = textTheme.bodyLarge?.fontSize ?? 25;
    return ResponsiveValue<double>(
      this,
      defaultValue: defaultValue,
      conditionalValues: <Condition<double>>[
        Condition<double>.smallerThan(name: MOBILE, value: defaultValue),
        Condition<double>.largerThan(name: TABLET, value: defaultValue + 10),
      ],
    ).value;
  }
}
