import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';

class AdvancedShowCase extends StatelessWidget {
  @override
  final GlobalKey key;
  final double? height;
  final double? width;
  final Widget showCaseWidget;
  final Widget child;

  const AdvancedShowCase(
      {required this.key,
      this.height,
      this.width,
      required this.showCaseWidget,
      required this.child})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Showcase.withWidget(
        key: key,
        height: height,
        width: width,
        container: showCaseWidget,
        child: child);
  }
}
