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
    this.title,
    this.description,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) => Showcase(
        key: key,
        title: title,
        description: description,
        child: child,
      );
}
