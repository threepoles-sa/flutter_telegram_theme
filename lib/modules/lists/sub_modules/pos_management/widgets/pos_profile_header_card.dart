import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/pos_profile.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data.dart';
import 'package:url_launcher/url_launcher.dart';

class PosProfileHeaderCard extends StatelessWidget {
  final PosProfile? profile;
  final bool showEditButton;
  final String contactNumber;
  final String salonName;
  final bool isShimmering;
  final bool supportsNearPay;
  final bool hasNFC;
  final bool hasLocationPermission;
  final bool showRegisterButton;

  const PosProfileHeaderCard({
    required this.contactNumber,
    required this.salonName,
    required this.supportsNearPay,
    required this.hasNFC,
    required this.hasLocationPermission,
    required this.showRegisterButton,
    this.profile,
    this.showEditButton = true,
    this.isShimmering = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Skeletonizer(
      enabled: isShimmering,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (profile == null)
              // No profile configured
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: kBlackColor500,
                  borderRadius: BorderRadius.circular(kRadius),
                  border: Border.all(
                    color: kGrayColor500.withAlpha(76),
                  ), // Replaced withAlpha
                ),
                child: Column(
                  spacing: 8,
                  children: <Widget>[
                    const Icon(
                      Icons.point_of_sale_outlined,
                      size: 48,
                      color: kGrayColor500,
                    ),
                    Text(
                      LocaleKeys.no_activated_profile.tr(),
                      style: textTheme.titleMedium?.copyWith(
                        color: kGrayColor500,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      LocaleKeys.contact_us_for_enable_pos.tr(),
                      style: textTheme.bodyMedium?.copyWith(
                        color: kGrayColor500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    kGap10,
                    ElevatedButton(
                      onPressed: () => launchUrl(
                        Uri.parse(contactNumber),
                        mode: LaunchMode.externalApplication,
                      ),
                      child: Row(
                        spacing: 8,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.send,
                            size: 16,
                            color: Colors.white,
                          ),
                          Text(
                            LocaleKeys.submit_request.tr(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              // Profile configured
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    spacing: 12,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // Salon name
                      Row(
                        spacing: 8,
                        children: <Widget>[
                          const Icon(
                            Icons.storefront,
                            color: kPrimaryColor,
                          ),
                          Expanded(
                            child: Text(
                              salonName,
                              softWrap: true,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          // Status indicator
                          Skeleton.shade(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(profile!.status)
                                    .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _getStatusColor(profile!.status),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                spacing: 8,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  LoadingAnimationWidget.beat(
                                    color: _getStatusColor(profile!.status),
                                    size: 14,
                                  ),
                                  Text(
                                    _getStatusText(profile!.status),
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: _getStatusColor(profile!.status),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      // // Profile info
                      // if (profile!.description?.isNotEmpty == true)
                      //   _buildInfoItem(
                      //     context,
                      //     LocaleKeys.description.tr(),
                      //     profile!.description!,
                      //   ),

                      // Phone number
                      if (profile!.phoneNumber?.isNotEmpty == true)
                        Row(
                          spacing: 8,
                          children: <Widget>[
                            const Icon(
                              Icons.mobile_friendly,
                              color: kPrimaryColor,
                            ),
                            Flexible(
                              child: RichText(
                                softWrap: true,
                                text: TextSpan(
                                  children: <InlineSpan>[
                                    WidgetSpan(
                                      child: Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: Text(
                                          profile!
                                              .phoneNumber!.formatPhoneNumber,
                                          style: textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                    
                                    TextSpan(
                                      text:
                                          '  (${LocaleKeys.used_for_authenticating_pos.tr()})',
                                      style: textTheme.bodySmall?.copyWith(
                                        fontStyle: FontStyle.italic,
                                        color: kGrayColor500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                      if (profile != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              spacing: 8,
                              children: <Widget>[
                                const Icon(
                                  Icons.info_outline,
                                  color: kPrimaryColor,
                                ),
                                Expanded(
                                  child: Text(
                                    supportsNearPay
                                        ? LocaleKeys.this_device_supports_pos
                                            .tr()
                                        : LocaleKeys
                                            .this_device_not_supports_pos
                                            .tr(),
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: supportsNearPay
                                          ? kGreenColor
                                          : kRedColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (!supportsNearPay)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      LocaleKeys.missing_requirements.tr(),
                                      style: textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: kGrayColor500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    if (!hasNFC)
                                      Row(
                                        children: <Widget>[
                                          const Icon(
                                            Icons.nfc,
                                            color: kRedColor,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            LocaleKeys.nfc_required.tr(),
                                            style:
                                                textTheme.bodySmall?.copyWith(
                                              color: kGrayColor500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    if (!hasLocationPermission)
                                      Row(
                                        children: <Widget>[
                                          const Icon(
                                            Icons.location_on,
                                            color: kRedColor,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            LocaleKeys
                                                .location_permission_required
                                                .tr(),
                                            style:
                                                textTheme.bodySmall?.copyWith(
                                              color: kGrayColor500,
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                            // if (showRegisterButton)
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: ElevatedButton(
                                onPressed: () {},
                                child: Text(
                                  LocaleKeys.register_current_device.tr(),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String title, String value) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: textTheme.bodySmall?.copyWith(
                  color: kGrayColor500,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getStatusText(ElementStatus? status) {
    switch (status) {
      case ElementStatus.active:
        return LocaleKeys.active.tr();
      case ElementStatus.inactive:
        return LocaleKeys.inactive.tr();
      case ElementStatus.completed:
        return LocaleKeys.completed.tr();
      case ElementStatus.canceled:
        return LocaleKeys.cancelled.tr();
      case ElementStatus.deleted:
        return LocaleKeys.deleted.tr();
      case null:
        return LocaleKeys.undefined.tr();
    }
  }

  Color _getStatusColor(ElementStatus? status) {
    switch (status) {
      case ElementStatus.active:
        return kGreenColor;
      case ElementStatus.inactive:
        return kOrangeColor;
      case ElementStatus.completed:
        return kGreenColor;
      case ElementStatus.canceled:
        return kRedColor;
      case ElementStatus.deleted:
        return kRedColor;
      case null:
        return kGrayColor500;
    }
  }
}
