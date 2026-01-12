import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

/// Input widget for coupon code validation.
class CouponInputField extends StatelessWidget {
  const CouponInputField({
    required this.controller,
    required this.onValidate,
    required this.onClear,
    this.isLoading = false,
    this.isValid,
    this.message,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onValidate;
  final VoidCallback onClear;
  final bool isLoading;
  final bool? isValid;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          LocaleKeys.coupon.tr(),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: controller,
                enabled: !isLoading && isValid != true,
                decoration: InputDecoration(
                  hintText: LocaleKeys.coupon_placeholder.tr(),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius),
                    borderSide: BorderSide(
                      color: isValid == true
                          ? Colors.green.shade400
                          : Colors.grey.shade300,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius),
                    borderSide: BorderSide(
                      color: theme.colorScheme.primary,
                      width: 2,
                    ),
                  ),
                  prefixIcon: isValid == true
                      ? Icon(Icons.check_circle, color: Colors.green.shade600)
                      : const Icon(Icons.local_offer_outlined),
                  suffixIcon: isValid == true
                      ? IconButton(
                          onPressed: onClear,
                          icon: Icon(
                            Icons.close,
                            color: Colors.grey.shade600,
                          ),
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(width: 12),
            IntrinsicWidth(
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed:
                      isLoading || controller.text.isEmpty || isValid == true
                          ? null
                          : onValidate,
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          isValid == true
                              ? LocaleKeys.coupon_applied.tr()
                              : LocaleKeys.apply_coupon.tr(),
                        ),
                ),
              ),
            ),
          ],
        ),
        if (message != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            message!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isValid == true
                  ? Colors.green.shade600
                  : theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}
