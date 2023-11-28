import 'package:flutter/material.dart';
import 'package:progress_state_button/progress_button.dart';

import 'package:salon_template/constants/app_constants.dart';

@immutable
class IndicatorButton extends StatelessWidget {
  final Function() onPressed;
  final bool isLoading;
  final String text;
  final Alignment? alignment;
  final bool isEnabled;

  final double buttonRadius;

  const IndicatorButton({
    super.key,
    required this.onPressed,
    required this.isLoading,
    required this.text,
    this.alignment,
    this.isEnabled = true,
    this.buttonRadius = 10,
  });

  @override
  Widget build(BuildContext context) => Align(
        alignment: alignment ?? Alignment.center,
        child: Theme(
          data: ThemeData(
            shadowColor: Colors.transparent,
          ),
          child: ProgressButton(
            progressIndicatorAlignment: MainAxisAlignment.center,
            progressIndicator:
                const CircularProgressIndicator(color: Colors.white),
            stateWidgets: <ButtonState, Widget>{
              ButtonState.idle: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              ButtonState.loading: const SizedBox(),
              ButtonState.fail: Text(
                text,
                style: const TextStyle(
                  color: kGrayColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              ButtonState.success: const CircularProgressIndicator(
                color: Colors.white,
              ),
            },
            stateColors: <ButtonState, Color>{
              ButtonState.idle: kPrimaryColor,
              ButtonState.loading: kPrimaryColor,
              ButtonState.fail: kPrimaryColorBrighter,
              ButtonState.success: Colors.blue.shade400,
            },
            maxWidth: isLoading ? 50 : 400,
            minWidth: 50,
            height: 50,
            animationDuration: const Duration(milliseconds: 150),
            radius: isLoading ? 100 : buttonRadius,
            onPressed: !isEnabled || isLoading ? () {} : onPressed,
            state: isEnabled
                ? (isLoading ? ButtonState.loading : ButtonState.idle)
                : ButtonState.fail,
          ),
        ),
      );
}
