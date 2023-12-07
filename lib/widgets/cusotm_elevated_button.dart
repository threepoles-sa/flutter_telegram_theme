import 'package:flutter/material.dart';

import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

@immutable
class CustomElevatedButton extends StatelessWidget {
  final Function() onPressed;
  final String text;
  final Color textColor;
  final double width;
  final double height;

  const CustomElevatedButton({
    required this.onPressed,
    required this.text,
    super.key,
    this.width = double.infinity,
    this.height = 50,
    this.textColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) => ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimaryColor,
          shape: const RoundedRectangleBorder(
            borderRadius: kDefaultRadius,
          ),
          minimumSize: Size(width, height),
        ),
        child: Text(
          text,
          style: context.textTheme.bodyMedium?.copyWith(
            color: textColor,
          ),
        ),
      );
}
