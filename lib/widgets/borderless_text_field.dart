import 'dart:ffi';

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/global.dart';

class BorderlessTextField extends StatelessWidget {
  final TextEditingController? controller;
  final Widget? prefixWidget;
  final Widget? suffixWidget;
  final Widget? labelWidget;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final Function()? onFocus;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool isTextObscure;

  /// If true, the suffix will be hidden when the text field is empty.
  final bool autoHideSuffix;

  /// Is field focused.
  final bool isFocused;

  /// Is field valid.
  final bool isValid;

  /// Error text.
  /// If [isValid] is true, this field will be ignored.
  /// If [isValid] is false, this field will be used.
  final String? errorText;

  final TextDirection? errorTextDirection;

  const BorderlessTextField({
    super.key,
    this.prefixWidget,
    this.suffixWidget,
    this.controller,
    this.labelWidget,
    this.maxLength,
    this.inputFormatters,
    this.keyboardType,
    this.onChanged,
    this.validator,
    this.onFocus,
    this.textInputAction,
    this.focusNode,
    this.isTextObscure = false,
    this.autoHideSuffix = false,
    this.isFocused = false,
    this.isValid = true,
    this.errorText,
    this.errorTextDirection,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSuffixHided = !isFocused && autoHideSuffix;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          decoration: const BoxDecoration(
            color: kLighterGrayColor,
            borderRadius: kDefaultRadius,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Prefix
              if (prefixWidget != null) prefixWidget!,

              Flexible(
                child: Focus(
                  onFocusChange: (bool hasFocus) {
                    onFocus?.call();
                  },
                  child: TextFormField(
                    controller: controller,
                    maxLength: maxLength,
                    keyboardType: keyboardType,
                    inputFormatters: inputFormatters,
                    onChanged: onChanged,
                    validator: (String? value) {
                      final String? error = validator?.call(value);
                      return null;
                    },
                    cursorColor: kSecondaryColor,
                    textInputAction: textInputAction,
                    focusNode: focusNode,
                    obscureText: isTextObscure,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      label: labelWidget,
                      counterText: '',
                    ),
                  ),
                ),
              ),

              // Suffix
              if (suffixWidget != null)
                isSuffixHided ? kEmptyWidget : suffixWidget!,
            ],
          ),
        ),

        // Error text
        if (!isValid && errorText != null)
          Directionality(
            textDirection: errorTextDirection ?? context.direction,
            child: Row(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 4.0, start: 4),
                  child: DefaultTextStyle(
                    style:
                        context.textTheme.bodySmall!.copyWith(color: kRedColor),
                    child: AnimatedTextKit(
                      totalRepeatCount: 1,
                      onFinished: () {},
                      animatedTexts: <AnimatedText>[
                        TypewriterAnimatedText(
                          errorText!,
                          speed: const Duration(milliseconds: 50),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
