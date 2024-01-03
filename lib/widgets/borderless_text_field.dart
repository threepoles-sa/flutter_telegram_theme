import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:salon_template/constants/app_constants.dart';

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
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;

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
  });

  @override
  Widget build(BuildContext context) => Container(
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
              child: TextFormField(
                controller: controller,
                maxLength: maxLength,
                keyboardType: keyboardType,
                inputFormatters: inputFormatters,
                onChanged: onChanged,
                validator: validator,
                cursorColor: kSecondaryColor,
                textInputAction: textInputAction,
                focusNode: focusNode,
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

            // Suffix
            if (suffixWidget != null) suffixWidget!,
          ],
        ),
      );
}
