import 'package:flutter/material.dart';

class DirectionHelper {
  static TextDirection getTextDirection(BuildContext context) =>
      Directionality.of(context);
}
