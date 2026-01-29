import 'package:flutter/material.dart';

class FilterSection {
  final String id;
  final String title;
  final bool showTitle;
  final Widget Function() builder;

  const FilterSection({
    required this.id,
    required this.title,
    required this.builder,
    bool? showTitle,
  }) : showTitle = showTitle ?? true;
}
