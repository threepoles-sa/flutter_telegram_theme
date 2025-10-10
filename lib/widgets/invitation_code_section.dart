import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

/// A section widget that displays invitation code input with benefits description.
/// Designed to look like a distinct section with dark background similar to share app tile.
class InvitationCodeSection extends StatefulWidget {
  const InvitationCodeSection({required this.child, super.key});

  /// The child widget (typically the invitation code input field)
  final Widget child;

  @override
  State<InvitationCodeSection> createState() => _InvitationCodeSectionState();
}

class _InvitationCodeSectionState extends State<InvitationCodeSection> {
  String _benefitDescription = '';
  bool _isLoading = true;
  bool _didLoadBenefit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didLoadBenefit) {
      _didLoadBenefit = true;
      _loadBenefit();
    }
  }

  Future<void> _loadBenefit() async {
    try {
      final FirebaseRemoteConfig remoteConfig = FirebaseRemoteConfig.instance;
      final String languageCode = context.locale.languageCode;

      // Parse: {"invitation_benefits": {"add_invitation_code": {"en": "...", "ar": "..."}}}
      final String jsonString = remoteConfig.getString(
        RemoteConfigKeys.invitationBenefits,
      );

      String benefit = '';
      if (jsonString.isNotEmpty) {
        try {
          final dynamic decoded = json.decode(jsonString);
          if (decoded is Map<String, dynamic>) {
            // Navigate to add_invitation_code sub-object
            final dynamic addInvitationCode = decoded['add_invitation_code'];
            if (addInvitationCode is Map<String, dynamic>) {
              final dynamic value = addInvitationCode[languageCode];
              if (value is String && value.isNotEmpty) {
                benefit = value;
              }
            }
          }
        } catch (_) {
          // Fallback to default if JSON parsing fails
        }
      }

      // Use fallback if no benefit found
      if (benefit.isEmpty) {
        benefit =
            _getFallbackBenefit()[languageCode] ?? _getFallbackBenefit()['en']!;
      }

      if (mounted) {
        setState(() {
          _benefitDescription = benefit;
          _isLoading = false;
        });
      }
    } catch (e) {
      // On error, use fallback
      if (mounted) {
        setState(() {
          _benefitDescription =
              _getFallbackBenefit()[context.locale.languageCode] ??
              _getFallbackBenefit()['en']!;
          _isLoading = false;
        });
      }
    }
  }

  Map<String, String> _getFallbackBenefit() => <String, String>{
    'en':
        'An additional month free on the Plus package when you subscribe if you enter a referral code from a friend',
    'ar':
        'شهر اضافي مجانا على باقة بلس عند الاشتراك اذا ادخلت رمز احالة من صديق',
  };

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    // Show loading state with placeholder
    if (_isLoading) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kBlackColor,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: kWhiteColor,
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: const Icon(
                    Icons.card_giftcard_rounded,
                    color: kBlackColor,
                    size: 24.0,
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    LocaleKeys.invitation_code.tr(),
                    style: textTheme.titleMedium?.copyWith(
                      color: kWhiteColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),
            // Placeholder for loading
            Container(
              height: 40,
              decoration: BoxDecoration(
                color: kWhiteColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kBlackColor,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Header with icon and title
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  color: kWhiteColor,
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: const Icon(
                  Icons.card_giftcard_rounded,
                  color: kBlackColor,
                  size: 24.0,
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Text(
                  LocaleKeys.invitation_code.tr(),
                  style: textTheme.titleMedium?.copyWith(
                    color: kWhiteColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),

          // Description
          Text(
            _benefitDescription,
            style: textTheme.bodyMedium?.copyWith(
              color: kWhiteColor.withOpacity(0.9),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16.0),

          // Input field (passed as child)
          widget.child,
        ],
      ),
    );
  }
}
