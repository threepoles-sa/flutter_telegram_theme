import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

class SimpleShowCase extends StatelessWidget {
  @override
  final GlobalKey key;
  final String? title;
  final String? description;
  final Widget child;

  const SimpleShowCase({
    required this.key,
    required this.child,
    this.title,
    this.description,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) =>
      kEmptyWidget;
      // Showcase(
      //   key: key,
      //   title: title,
      //   description: description,
      //   child: child,
      // );
}
