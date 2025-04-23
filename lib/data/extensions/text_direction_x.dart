import 'package:flutter/material.dart';

extension TextDirectionX on TextDirection {
  /// Returns the reversed value of [TextDirection].
  TextDirection get reverse =>
      this == TextDirection.ltr ? TextDirection.rtl : TextDirection.ltr;

  /// Check if [TextDirection] is RTL.
  bool get isRtl => this == TextDirection.rtl;

  /// Check if [TextDirection] is LTR.
  bool get isLtr => this == TextDirection.ltr;
}
