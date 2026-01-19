import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/indicator_button.dart';

class ConfirmRefundDialog extends StatefulWidget {
  const ConfirmRefundDialog({
    required this.isLoading,
    required this.onConfirm,
    super.key,
  });

  final bool isLoading;
  final Function(String? reason) onConfirm;

  @override
  State<ConfirmRefundDialog> createState() => _ConfirmRefundDialogState();
}

class _ConfirmRefundDialogState extends State<ConfirmRefundDialog> {
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double screenWidth = MediaQuery.of(context).size.width;
    final double dialogWidth = (screenWidth * 0.4).clamp(0.0, 600.0);

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: dialogWidth),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Text(
                LocaleKeys.confirm_refund.tr(),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                LocaleKeys.refund_confirmation_subtitle.tr(),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 32),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  LocaleKeys.refund_reason.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _reasonController,
                maxLines: 3,
                style: theme.textTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: LocaleKeys.refund_reason_hint.tr(),
                  hintStyle: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.grey.shade400,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius / 2),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius / 2),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius / 2),
                    borderSide: BorderSide(color: theme.primaryColor),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: <Widget>[
                  Expanded(
                    child: IndicatorButton(
                      onPressed: () => Navigator.pop(context),
                      isLoading: false,
                      text: LocaleKeys.cancel.tr(),
                      bgColor: Colors.transparent,
                      textColor: kBlackColor,
                      borderColor: kBlackColor,
                      alignment: Alignment.center,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: IndicatorButton(
                      onPressed: () =>
                          widget.onConfirm(_reasonController.text.trim()),
                      isLoading: widget.isLoading,
                      text: LocaleKeys.request_refund.tr(),
                      bgColor: kBlackColor,
                      textColor: kWhiteColor,
                      alignment: Alignment.center,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
