import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/global.dart';

class BorderlessTextField extends StatefulWidget {
  final TextEditingController? controller;

  final Widget? prefixWidget;
  final Widget? suffixWidget;
  final Widget? labelWidget;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool isTextObscure;

  /// If true, the suffix will be hidden when the text field is empty.
  final bool autoHideSuffix;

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
    this.textInputAction,
    this.focusNode,
    this.isTextObscure = false,
    this.autoHideSuffix = false,
  });

  @override
  State<BorderlessTextField> createState() => _BorderlessTextFieldState();
}

class _BorderlessTextFieldState extends State<BorderlessTextField> {
  @override
  Widget build(BuildContext context) {
    final bool isFocused = widget.focusNode?.hasFocus ?? false;
    final bool isSuffixHided = !isFocused && widget.autoHideSuffix;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      decoration: const BoxDecoration(
        color: kLighterGrayColor,
        borderRadius: kDefaultRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Prefix
          if (widget.prefixWidget != null) widget.prefixWidget!,

          Flexible(
            child: TextFormField(
              controller: widget.controller,
              maxLength: widget.maxLength,
              keyboardType: widget.keyboardType,
              inputFormatters: widget.inputFormatters,
              onChanged: widget.onChanged,
              validator: widget.validator,
              cursorColor: kSecondaryColor,
              textInputAction: widget.textInputAction,
              focusNode: widget.focusNode,
              obscureText: widget.isTextObscure,
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                label: widget.labelWidget,
                counterText: '',
              ),
            ),
          ),

          // Suffix
          if (widget.suffixWidget != null)
            isSuffixHided ? const SizedBox() : widget.suffixWidget!,
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    if (widget.suffixWidget != null) {
      widget.focusNode?.addListener(() {
        logger.i('rebuild');
        if (widget.autoHideSuffix) {
          setState(() {});
        }
      });
    }
  }
}
