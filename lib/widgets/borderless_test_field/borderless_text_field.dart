import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/widgets/borderless_test_field/cubit/borderless_text_field_cubit.dart';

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

  final bool enabled;
  final bool readOnly;
  final String? initialValue;
  final TextStyle? style;

  final bool autofocus;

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
    this.focusNode,
    this.isTextObscure = false,
    this.autoHideSuffix = false,
    this.isFocused = false,
    this.isValid = true,
    this.errorText,
    this.errorTextDirection,
    this.enabled = true,
    this.readOnly = false,
    this.initialValue,
    this.style,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSuffixHided = !isFocused && autoHideSuffix;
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
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                decoration: BoxDecoration(
                  color: kInputBackgroundColor,
                  borderRadius: kDefaultRadius,
                  border: Border.all(
                    color: kWhiteColor200,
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
                          key: initialValue == null
                              ? null
                              : Key(
                                  initialValue!,
                                ),
                          autofocus: autofocus,
                          maxLength: maxLength,
                          keyboardType: keyboardType,
                          inputFormatters: inputFormatters,
                          onChanged: onChanged,
                          enabled: enabled,
                          readOnly: readOnly,
                          maxLines: maxLines,
                          initialValue: initialValue,
                          onTap: onTap,
                          validator: (String? value) {
                            final String? error = validator?.call(value);
                            context
                                .read<BorderlessTextFieldCubit>()
                                .setErrorMessage(error);
                            return null;
                          },
                          cursorColor: kSecondaryColor,
                          textInputAction: textInputAction,
                          focusNode: focusNode,
                          obscureText: isTextObscure,
                          onEditingComplete: onEditingComplete,
                          style: style,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            label: labelWidget != null
                                ? DefaultTextStyle(
                                    style:
                                        context.textTheme.labelLarge?.copyWith(
                                              color: kDarkWhiteColor400,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w400,
                                            ) ??
                                            const TextStyle(
                                              fontSize: 16,
                                              color: kDarkWhiteColor400,
                                              fontWeight: FontWeight.w400,
                                            ),
                                    child: labelWidget!,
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
                            top: 4.0, start: 4),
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
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: kRedColor,
                                  ),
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
