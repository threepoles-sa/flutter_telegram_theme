import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Card widget for displaying user account information.
class AccountInfoCard extends StatelessWidget {
  const AccountInfoCard({
    required this.referralCode,
    this.onAddSubscription,
    super.key,
  });

  final String? referralCode;
  final VoidCallback? onAddSubscription;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppServices appServices = GetIt.I<AppServices>();
    final String? userName = appServices.user?.name;
    final String? userPhone =
        appServices.user?.fullPhoneNumber ?? appServices.user?.phoneNumber;
    final String? userEmail = appServices.user?.email;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(kBorderRadius),
        border: Border.all(color: context.appColors.outline),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: context.appColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            LocaleKeys.account_information.tr(),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          _InfoRow(label: LocaleKeys.name.tr(), value: userName ?? '-'),
          _InfoRow(label: LocaleKeys.phone.tr(), value: userPhone ?? '-'),
          _InfoRow(label: LocaleKeys.email.tr(), value: userEmail ?? '-'),
          if (referralCode != null && referralCode!.isNotEmpty) ...<Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        LocaleKeys.referral_code.tr(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: context.appColors.onSurfaceVariant,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        referralCode!,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.appColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Skeleton.shade(
                  child: OutlinedButton(
                    onPressed: () => _copyToClipboard(context, referralCode!),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(kBorderRadius),
                      ),
                    ),
                    child: Text(LocaleKeys.copy_code.tr()),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          if (onAddSubscription != null)
            IndicatorButton(
              onPressed: onAddSubscription!,
              isLoading: false,
              text: LocaleKeys.create_new_subscription.tr(),
            ),
        ],
      ),
    );
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    CustomSnackBar.successful(context, message: LocaleKeys.code_copied.tr());
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: context.appColors.onSurfaceVariant,
              fontSize: 14,
            ),
          ),
          Text(
            value ?? '-',
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
