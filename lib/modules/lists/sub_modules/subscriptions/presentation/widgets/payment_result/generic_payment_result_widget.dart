import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
import 'package:skeletonizer/skeletonizer.dart';

enum PaymentResultType { success, failure, cancelled, notFound }

class GenericPaymentResultWidget extends StatelessWidget {
  const GenericPaymentResultWidget({
    required this.type,
    required this.onPressed,
    this.message,
    super.key,
  });

  final PaymentResultType type;
  final VoidCallback onPressed;
  final String? message;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: <Widget>[
      // Icon
      _buildIcon(context),
      const SizedBox(height: 32),

      // Title
      Text(
        _getTitle(),
        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: context.appColors.onSurface,
          fontFamily: kAppFont,
        ),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 12),

      // Message
      Text(
        message ?? _getDefaultMessage(),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: context.appColors.onSurfaceVariant,
          fontFamily: kAppFont,
          height: 1.5,
        ),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 48),

      // Single Action
      IndicatorButton(
        onPressed: onPressed,
        isLoading: false,
        text: LocaleKeys.manage_subscription.tr(),
      ).webMax(maxWidth: 400),
    ],
  );

  Widget _buildIcon(BuildContext context) {
    final AppColors appColors = context.appColors;
    Color bgColor;
    Color iconColor;
    IconData iconData;

    switch (type) {
      case PaymentResultType.success:
        bgColor = appColors.successIndicatorContainer;
        iconColor = appColors.primaryVariant;
        iconData = Icons.check;
        break;
      case PaymentResultType.failure:
        bgColor = appColors.errorContainer;
        iconColor = appColors.error;
        iconData = Icons.close;
        break;
      case PaymentResultType.cancelled:
        bgColor = appColors.errorContainer;
        iconColor = appColors.error;
        iconData = Icons.close;
        break;
      case PaymentResultType.notFound:
        bgColor = appColors.warningContainer;
        iconColor = appColors.warning;
        iconData = Icons.priority_high;
        break;
    }

    return Skeleton.shade(
      child: Container(
        height: 100,
        width: 100,
        decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
        child: Icon(iconData, color: iconColor, size: 50),
      ),
    );
  }

  String _getTitle() {
    switch (type) {
      case PaymentResultType.success:
        return LocaleKeys.payment_result_success_title.tr();
      case PaymentResultType.failure:
        return LocaleKeys.payment_result_failure_title.tr();
      case PaymentResultType.cancelled:
        return LocaleKeys.payment_result_cancelled_title.tr();
      case PaymentResultType.notFound:
        return LocaleKeys.payment_result_not_found_title.tr();
    }
  }

  String _getDefaultMessage() {
    switch (type) {
      case PaymentResultType.success:
        return LocaleKeys.payment_result_success_message.tr();
      case PaymentResultType.failure:
        return LocaleKeys.payment_result_failure_message.tr();
      case PaymentResultType.cancelled:
        return LocaleKeys.payment_result_cancelled_message.tr();
      case PaymentResultType.notFound:
        return LocaleKeys.payment_result_not_found_message.tr();
    }
  }
}
