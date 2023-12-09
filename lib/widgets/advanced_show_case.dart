/// This file contains the code for the AdvancedShowCase class in Flutter.
/// It is used to create a showcase view with a custom widget and a child widget.
/// The showcase view highlights the custom widget and provides a description of its functionality.
library;

import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';

class AdvancedShowCase extends StatelessWidget {
  @override
  final GlobalKey key;

  /// The height of the showcase view.
  final double? height;

  /// The width of the showcase view.
  final double? width;

  /// The custom widget to be showcased.
  final Widget showCaseWidget;

  /// The child widget to be displayed.
  final Widget child;

  /// Constructs an AdvancedShowCase instance.
  ///
  /// @param key The global key for the showcase view.
  /// @param height The height of the showcase view.
  /// @param width The width of the showcase view.
  /// @param showCaseWidget The custom widget to be showcased.
  /// @param child The child widget to be displayed.
  const AdvancedShowCase({
    required this.key,
    required this.showCaseWidget,
    required this.child,
    this.height,
    this.width,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) => Showcase.withWidget(
        key: key,
        height: height,
        width: width,
        container: showCaseWidget,
        child: child,
      );
}
