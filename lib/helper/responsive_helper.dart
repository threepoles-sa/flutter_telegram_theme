import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

final class ResponsiveHelper {
  ResponsiveHelper._();

  // Text fonts sizes
  static double getSmallTitleSize(BuildContext context) {
    final double defaultValue =
        Theme.of(context).textTheme.titleSmall?.fontSize ?? 20;
    return ResponsiveValue(
          context,
          defaultValue: defaultValue,
          conditionalValues: <Condition<double>>[
            Condition.smallerThan(
              name: MOBILE,
              value: defaultValue,
            ),
            Condition.largerThan(
              name: TABLET,
              value: defaultValue + 10,
            ),
          ],
        ).value ??
        defaultValue;
  }
}
