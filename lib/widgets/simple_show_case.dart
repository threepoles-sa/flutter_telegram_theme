import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';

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
  Widget build(BuildContext context) => Showcase(
        key: key,
        title: title,
        description: description,
        child: child,
      );
}
