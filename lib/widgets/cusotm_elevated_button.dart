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
  final bool isEnabled;

  const CustomElevatedButton({
    required this.onPressed,
    required this.text,
    super.key,
    this.width = double.infinity,
    this.height = 50,
    this.textColor = Colors.white,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width * 0.8;
    return Center(
      child: AnimatedContainer(
        duration: kThemeAnimationDuration,
        width: width,
        constraints: BoxConstraints(
          minHeight: height,
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: context.appTheme.elevatedButtonTheme.style?.copyWith(
            backgroundColor: MaterialStatePropertyAll<Color>(
              isEnabled ? kPrimaryColor : kWhiteColor100,
            ),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w500,
              color: isEnabled ? textColor : kDarkWhiteColor400,
            ),
          ),
        ),
      ),
    );
  }
}
