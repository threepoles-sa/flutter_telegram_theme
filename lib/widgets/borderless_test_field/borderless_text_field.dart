import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/widgets/borderless_test_field/cubit/borderless_text_field_cubit.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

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
  final Function()? onEditingComplete;
  final Function()? onTap;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool isTextObscure;
  final int maxLines;
  final int minLines;

  /// If true, the suffix will be hidden when the text field is empty.
  final bool autoHideSuffix;

  /// Is field focused.
  final bool isFocused;

  /// Is field valid.
  final bool? autoValidate;

  /// Error text.
  /// If [autoValidate] is true, this field will be ignored.
  /// If [autoValidate] is false, this field will be used.
  final String? errorText;

  final TextDirection? errorTextDirection;

  final bool enabled;
  final bool readOnly;
  final String? initialValue;
  final TextStyle? style;

  final bool autofocus;
  final double? height;

  final InputDecoration? inputDecoration;

  final TextDirection? textDirection;
  final TextAlign textAlign;

  /// Use onboarding theme colors (dark background compatible)
  final bool useOnboardingTheme;
  final String? hintText;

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
    this.onEditingComplete,
    this.onTap,
    this.onFocus,
    this.textInputAction,
    this.maxLines = 1,
    this.minLines = 1,
    this.focusNode,
    this.isTextObscure = false,
    this.autoHideSuffix = false,
    this.isFocused = false,
    this.autoValidate,
    this.errorText,
    this.errorTextDirection,
    this.enabled = true,
    this.readOnly = false,
    this.initialValue,
    this.style,
    this.autofocus = false,
    this.height,
    this.inputDecoration,
    this.textDirection,
    this.textAlign = TextAlign.start,
    this.useOnboardingTheme = false,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSuffixHided = !isFocused && autoHideSuffix;
    Timer? debounce;

    void autoValidation(BuildContext context, String? value) {
      if (debounce?.isActive ?? false) {
        debounce!.cancel();
      }
      final String? error = validator?.call(value);

      // If the error is empty, the error message will be cleared directly.
      if (error.isBlank) {
        context.read<BorderlessTextFieldCubit>().setErrorMessage(error);
      } else {
        // Close old debounce timer and start a new one.
        debounce?.cancel();
        debounce = Timer(
          const Duration(seconds: 2),
          () => context.read<BorderlessTextFieldCubit>().setErrorMessage(error),
        );
      }
    }

    return BlocProvider<BorderlessTextFieldCubit>(
      create: (BuildContext context) => BorderlessTextFieldCubit(),
      child: BlocBuilder<BorderlessTextFieldCubit, BorderlessTextFieldState>(
        builder: (BuildContext context, BorderlessTextFieldState state) =>
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                GestureDetector(
                  onTap: onTap,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    height: height,
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    decoration: BoxDecoration(
                      color: useOnboardingTheme
                          ? const Color(
                              0x14FFFFFF,
                            ) // OnboardingStyles.cardColor
                          : kInputBackgroundColor,
                      borderRadius: kDefaultRadius,
                      border: Border.all(
                        color: useOnboardingTheme
                            ? const Color(
                                0x1FFFFFFF,
                              ) // OnboardingStyles.cardStroke
                            : kWhiteColor200,
                      ),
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
                              textAlign: textAlign,
                              textDirection: textDirection,
                              key: initialValue == null
                                  ? null
                                  : Key(initialValue!),
                              autofocus: autofocus,
                              maxLength: maxLength,
                              keyboardType: keyboardType,
                              inputFormatters: inputFormatters,
                              onChanged: (String value) {
                                onChanged?.call(value);

                                if (autoValidate == true) {
                                  autoValidation(context, value);
                                }
                              },
                              enabled: enabled,
                              readOnly: readOnly,
                              minLines: minLines,
                              maxLines: maxLines,
                              initialValue: initialValue,
                              onTap: onTap,
                              validator: (String? value) {
                                final String? error = validator?.call(value);
                                context
                                    .read<BorderlessTextFieldCubit>()
                                    .setErrorMessage(error);
                                return error.isBlank ? null : '';
                              },
                              cursorColor: kSecondaryColor,
                              textInputAction: textInputAction,
                              focusNode: focusNode,
                              obscureText: isTextObscure,
                              onEditingComplete: onEditingComplete,
                              onTapOutside: (PointerDownEvent details) =>
                                  FocusScope.of(context).unfocus(),
                              style:
                                  style ??
                                  (useOnboardingTheme
                                      ? context.textTheme.bodyLarge?.copyWith(
                                          color: Colors.white,
                                        )
                                      : null),
                              decoration:
                                  inputDecoration ??
                                  InputDecoration(
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    focusedErrorBorder: InputBorder.none,
                                    disabledBorder: InputBorder.none,
                                    errorStyle: const TextStyle(
                                      height: 0,
                                      fontSize: 0,
                                    ),
                                    label: labelWidget != null
                                        ? DefaultTextStyle(
                                            style:
                                                context.textTheme.labelLarge
                                                    ?.copyWith(
                                                      color: kBlackColor,
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ) ??
                                                const TextStyle(
                                                  fontSize: 16,
                                                  color: kBlackColor,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                            child: labelWidget!,
                                          )
                                        : null,
                                    hint: hintText != null
                                        ? DefaultTextStyle(
                                            style:
                                                context.textTheme.labelLarge
                                                    ?.copyWith(
                                                      color: kBlackColor,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w200,
                                                    ) ??
                                                const TextStyle(
                                                  fontSize: 14,
                                                  color: kBlackColor,
                                                  fontWeight: FontWeight.w200,
                                                ),
                                            child: Text(hintText!),
                                          )
                                        : null,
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
                ),

                // Error text
                // if (!state.errorMessage.isBlank)
                AnimatedSwitcher(
                  duration: kThemeAnimationDuration,
                  child: state.errorMessage.isBlank
                      ? kEmptyWidget
                      : Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: 4.0,
                            start: 4,
                          ),
                          child: Directionality(
                            textDirection:
                                errorTextDirection ?? context.direction,
                            child: Row(
                              children: <Widget>[
                                Flexible(
                                  child: Text(
                                    state.errorMessage ?? '',
                                    maxLines: 3,
                                    softWrap: true,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.bodySmall
                                        ?.copyWith(color: kRedColor),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ],
            ),
      ),
    );
  }
}
