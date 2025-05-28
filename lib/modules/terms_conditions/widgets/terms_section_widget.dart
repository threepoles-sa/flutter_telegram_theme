import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/modules/terms_conditions/data/models/terms_section_model.dart';

class TermsSectionWidget extends StatelessWidget {
  final TermsSection section;
  final bool isLast;

  const TermsSectionWidget({
    required this.section,
    super.key,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Icon(
                section.icon,
                color: kPrimaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  section.getTitle(context.locale.languageCode),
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
            section.getContent(context.locale.languageCode),
            style: textTheme.bodyMedium?.copyWith(
              height: 1.5,
              color: kDarkWhiteColor500,
            ),
            textAlign: TextAlign.justify,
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
}
