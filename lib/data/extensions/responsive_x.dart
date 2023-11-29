import 'package:flutter/cupertino.dart';
import 'package:responsive_framework/responsive_breakpoints.dart';
import 'package:responsive_framework/responsive_value.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

extension ResponsiveX on BuildContext {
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
