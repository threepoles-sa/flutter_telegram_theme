import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class OtpPasteUtil {
  OtpPasteUtil._();

  static Future<void> pasteCode({
    required BuildContext context,
    required TextEditingController otpController,
    required int otpLength,
    required Function() onSuccess,
  }) async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null && data!.text!.isNotEmpty) {
      final String code = extractCode(data.text);
      if (code.length == otpLength) {
        // Unfocus to dismiss keyboard
        FocusScope.of(context).unfocus();
        await Future.delayed(const Duration(milliseconds: 100));

        // Retry mechanism to ensure the code is set correctly
        for (int i = 0; i < 3; i++) {
          // Completely clear using value to reset both text and cursor
          otpController.value = const TextEditingValue(
            text: '',
            selection: TextSelection.collapsed(offset: 0),
          );

          // Wait for Pinput to reset
          await Future.delayed(const Duration(milliseconds: 50));

          // Set the full code
          otpController.value = TextEditingValue(
            text: code,
            selection: TextSelection.collapsed(offset: code.length),
          );

          // Wait for Pinput to process
          await Future.delayed(const Duration(milliseconds: 100));

          // Check if successful
          if (otpController.text.length == otpLength) {
            onSuccess();
            return; // Success, exit function
          }

          // If we are here, it failed (length != 6), so we loop again
          debugPrint('Paste attempt ${i + 1} failed. Retrying...');
        }
      } else {
        if (context.mounted) {
          context.showErrorSnackBar(message: LocaleKeys.no_otp_copied_message.tr());
        }
      }
    } else {
      if (context.mounted) {
        context.showErrorSnackBar(message: LocaleKeys.no_otp_copied_message.tr());
      }
    }
  }

  static String extractCode(String? code) {
    final RegExp exp = RegExp(r'(\d{6})');
    return exp.stringMatch(code ?? '') ?? '';
  }
}
