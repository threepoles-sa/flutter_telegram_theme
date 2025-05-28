import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/widgets/autocomplete_textfield.dart';

class CustomAutoCompleteTextField<T> extends StatelessWidget {
  final TextEditingController? controller;
  final Widget? prefixWidget;
  final Widget? suffixWidget;
  final Widget? labelWidget;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final Function()? onFocus;
  final Function()? onEditingComplete;
  final Function()? onTap;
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

  // final GlobalKey<AutoCompleteTextFieldState<T>> autoCompleteFieldKey;

  final List<T> suggestions;

  final Function(String) textChanged;
  final int Function(T, T) itemSorter;
  final T Function(T)? itemSubmitted;

  /// Item filter
  final bool Function(T, String) itemFilter;

  /// Item builder
  final Widget Function(BuildContext, T) itemBuilder;

  const CustomAutoCompleteTextField({
    // required this.autoCompleteFieldKey,
    required this.textChanged,
    required this.itemSorter,
    required this.itemFilter,
    required this.itemBuilder,
    required this.textInputAction,
    required this.keyboardType,
    super.key,
    this.itemSubmitted,
    this.prefixWidget,
    this.suffixWidget,
    this.controller,
    this.labelWidget,
    this.maxLength,
    this.inputFormatters,
    this.onChanged,
    this.validator,
    this.onEditingComplete,
    this.onTap,
    this.onFocus,
    this.focusNode,
    this.maxLines = 1,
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
    this.suggestions = const <Never>[],
  });

  @override
  Widget build(BuildContext context) {
    final bool isSuffixHided = !isFocused && autoHideSuffix;

    return FormField<String>(
      validator: validator,
      builder: (FormFieldState<String> fieldState) => Column(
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
                      child: AutoCompleteTextField<T>(
                        // key: autoCompleteFieldKey,
                        controller: controller,
                        suggestions: suggestions,
                        clearOnSubmit: false,
                        onTapOutside: (PointerDownEvent event) => WidgetsBinding.instance.addPostFrameCallback((_) => FocusScope.of(context).unfocus()),
                        textChanged: (String value) {
                          logger.d('Text changed: $value');
                          textChanged(value);
                          if (fieldState.mounted) {
                            fieldState.didChange(value);
                          }
                        },
                        focusNode: focusNode,
                        textInputAction: textInputAction,
                        keyboardType: keyboardType,
                        inputFormatters: inputFormatters,
                        itemSorter: itemSorter,
                        itemSubmitted: itemSubmitted,
                        itemFilter: itemFilter,
                        itemBuilder: itemBuilder,
                        autofocus: autofocus,
                        cursorColor: kSecondaryColor,
                        maxLength: maxLength,
                        style: style,
                        decoration: InputDecoration(
                          label: labelWidget != null
                              ? DefaultTextStyle(
                                  style: context.textTheme.labelLarge?.copyWith(
                                        color: kBlackColor900,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w400,
                                      ) ??
                                      const TextStyle(
                                        fontSize: 16,
                                        color: kBlackColor900,
                                        fontWeight: FontWeight.w400,
                                      ),
                                  child: labelWidget!,
                                )
                              : null,
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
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
          AnimatedSwitcher(
            duration: kThemeAnimationDuration,
            child: fieldState.hasError
                ? Padding(
                    padding:
                        const EdgeInsetsDirectional.only(top: 4.0, start: 4),
                    child: Directionality(
                      textDirection: errorTextDirection ?? context.direction,
                      child: Row(
                        children: <Widget>[
                          Text(
                            fieldState.errorText ?? '',
                            maxLines: 3,
                            softWrap: true,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: kRedColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : kEmptyWidget,
          ),
        ],
      ),
    );
  }
}
