import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

class ClearWidget extends StatelessWidget {
  final double iconSize;
  final double iconPadding;

  const ClearWidget({
    super.key,
    this.iconSize = 16,
    this.iconPadding = 4,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.all(iconPadding),
        margin: EdgeInsets.zero,
        child: Icon(
          Icons.clear,
          color: kDarkWhiteColor500,
          size: iconSize,
        ),
      );
}
