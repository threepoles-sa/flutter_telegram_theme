/// This file contains the code for the AdvancedShowCase class in Flutter.
/// It is used to create a showcase view with a custom widget and a child widget.
/// The showcase view highlights the custom widget and provides a description of its functionality.
library;

import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

class CustomShowCase extends StatelessWidget {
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
  /// - [key] The global key for the showcase view.
  /// - [showCaseWidget] The custom widget to be showcased.
  /// - [child] The child widget to be displayed.
  /// - [height] The height of the showcase view.
  /// - [width] The width of the showcase view.
  ///
  const CustomShowCase({
    required this.key,
    required this.showCaseWidget,
    required this.child,
    this.height,
    this.width,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) =>
      kEmptyWidget;
      // Showcase.withWidget(
      //   key: key,
      //   height: height,
      //   width: width,
      //   container: showCaseWidget,
      //   child: child,
      // );
}
