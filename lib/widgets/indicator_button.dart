import 'package:flutter/material.dart';
import 'package:progress_state_button/progress_button.dart';

import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

@immutable
class IndicatorButton extends StatelessWidget {
  final Function() onPressed;
  final bool isLoading;
  final String text;
  final String onLoadingText;
  final Alignment alignment;

  /// If true, the button will change button color
  final bool isEnabled;
  final double buttonRadius;

  final bool disableProgressIndicator;
  final double maxWidth;
  final Color bgColor;

  IndicatorButton({
    required this.onPressed,
    required this.isLoading,
    required this.text,
    super.key,
    this.alignment = Alignment.bottomCenter,
    this.isEnabled = true,
    this.buttonRadius = kBorderRadius,
    this.onLoadingText = '',
    this.maxWidth = double.maxFinite,
    this.bgColor = kLightGreenColor,
  }) : disableProgressIndicator = onLoadingText.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final TextStyle textStyle = context.textTheme.titleMedium!.copyWith(
      color: kWhiteColor,
      fontWeight: FontWeight.w500,
    );

    return Align(
      alignment: alignment,
      child: Theme(
        data: ThemeData(
          shadowColor: Colors.transparent,
          splashColor: Colors.transparent,
        ),
        child: ProgressButton(
          progressIndicatorAlignment: MainAxisAlignment.center,
          progressIndicator:
              const CircularProgressIndicator(color: Colors.white),
          stateWidgets: <ButtonState, Widget>{
            ButtonState.idle: Text(
              text,
              textAlign: TextAlign.center,
              style: textStyle.copyWith(
                color: kWhiteColor,
              ),
            ),
            ButtonState.loading: const SizedBox(),
            ButtonState.fail: Text(
              text,
              textAlign: TextAlign.center,
              style: textStyle.copyWith(
                color: kGrayColor,
              ),
            ),
            ButtonState.success: Text(
              onLoadingText,
              textAlign: TextAlign.center,
              style: textStyle,
            ),
          },
          stateColors: <ButtonState, Color>{
            ButtonState.idle: bgColor,
            ButtonState.loading: bgColor,
            ButtonState.fail: kWhiteColor100,
            ButtonState.success: bgColor,
          },
          maxWidth: isLoading && !disableProgressIndicator ? 50 : maxWidth,
          minWidth: 50,
          height: kButtonHeight,
          animationDuration: const Duration(milliseconds: 150),
          radius: isLoading && !disableProgressIndicator ? 100 : buttonRadius,
          onPressed: onPressed,
          // if the button is enabled and the loading is true, the button will be in loading state
          // if the button is enabled and the loading is false, the button will be in idle state
          // if the button is disabled, the button will be in fail state
          state: isEnabled
              ? (isLoading
                  ? disableProgressIndicator
                      ? ButtonState.success
                      : ButtonState.loading
                  : ButtonState.idle)
              : ButtonState.fail,
        ),
      ),
    );
  }
}
