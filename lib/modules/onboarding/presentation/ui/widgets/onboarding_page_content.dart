import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_page_data_model.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';

class OnboardingPageContent extends StatelessWidget {
  final OnboardingPageDataModel data;

  const OnboardingPageContent({required this.data, super.key});

  @override
  Widget build(BuildContext context) {
    final String languageCode = context.locale.languageCode;
    final String title = data.title[languageCode] ?? data.title['en']!;
    final String subtitle = data.subtitle[languageCode] ?? data.subtitle['en']!;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Icon(data.icon, size: 120, color: kDarkGreenColor),
        ),
        const SizedBox(height: 40),
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: context.textTheme.titleMedium,
        ),
      ],
    );
  }
}