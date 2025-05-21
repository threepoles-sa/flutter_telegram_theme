import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

@RoutePage()
class TermsAndConditionsView extends StatelessWidget {
  const TermsAndConditionsView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          LocaleKeys.terms_and_conditions.tr(),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Main content
            Expanded(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0.5,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          // Introduction
                          _buildTermsSection(
                            textTheme,
                            title: 'Introduction',
                            content:
                                'Welcome to Sharik Salon App. By accessing or using our application, you agree to be bound by these Terms and Conditions, which together with our Privacy Policy govern our relationship with you in relation to this application.',
                            icon: Icons.info_outline,
                          ),

                          // Service Usage
                          _buildTermsSection(
                            textTheme,
                            title: 'Service Usage',
                            content:
                                'Our services are provided on an "as is" and "as available" basis. We reserve the right to modify, suspend, or discontinue any part of the service without prior notice. The Sharik Salon App is intended for use by salon owners and administrators for managing salon operations, appointments, and client relationships.',
                            icon: Icons.design_services,
                          ),

                          // User Accounts
                          _buildTermsSection(
                            textTheme,
                            title: 'User Accounts',
                            content:
                                'You are responsible for maintaining the confidentiality of your account and password, and for restricting access to your device. You agree to accept responsibility for all activities that occur under your account or from your device. You must provide accurate and complete information when creating your account and keep it updated.',
                            icon: Icons.person_outline,
                          ),

                          // Data Privacy
                          _buildTermsSection(
                            textTheme,
                            title: 'Data Privacy',
                            content:
                                'We collect and process personal data in accordance with our Privacy Policy. By using our application, you consent to such processing and you warrant that all data provided by you is accurate. You are responsible for obtaining consent from your clients before entering their personal information into the application.',
                            icon: Icons.privacy_tip_outlined,
                          ),

                          // Intellectual Property
                          _buildTermsSection(
                            textTheme,
                            title: 'Intellectual Property',
                            content:
                                'The app and its original content, features, and functionality are owned by Sharik and are protected by international copyright, trademark, patent, trade secret, and other intellectual property or proprietary rights laws. You may not copy, distribute, or create derivative works from this content.',
                            icon: Icons.copyright,
                          ),

                          // Termination
                          _buildTermsSection(
                            textTheme,
                            title: 'Termination',
                            content:
                                'We may terminate or suspend your account and bar access to the Service immediately, without prior notice or liability, under our sole discretion, for any reason whatsoever, including without limitation if you breach the Terms.',
                            icon: Icons.cancel_outlined,
                          ),

                          // Governing Law
                          _buildTermsSection(
                            textTheme,
                            title: 'Governing Law',
                            content:
                                'These Terms shall be governed and construed in accordance with the laws applicable in your country of residence, without regard to its conflict of law provisions.',
                            icon: Icons.gavel,
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Accept button at the bottom
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  LocaleKeys.ok.tr(),
                  style: textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTermsSection(
    TextTheme textTheme, {
    required String title,
    required String content,
    required IconData icon,
    bool isLast = false,
  }) =>
      Padding(
        padding: EdgeInsets.only(bottom: isLast ? 0 : 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Icon(
                  icon,
                  color: kPrimaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: kBlackColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              content,
              style: textTheme.bodyMedium?.copyWith(
                height: 1.5,
                color: kDarkWhiteColor500,
              ),
            ),
            if (!isLast)
              const Padding(
                padding: EdgeInsets.only(top: 16.0),
                child: Divider(
                  color: kLighterGrayColor,
                  thickness: 1,
                ),
              ),
          ],
        ),
      );
}
