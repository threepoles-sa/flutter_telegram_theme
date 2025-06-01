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

  Widget _buildFormattedContent(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String content = section.getContent(context.locale.languageCode);

    // Split content by lines
    final List<String> lines = content.split('\n');
    final List<TextSpan> spans = <TextSpan>[];

    for (int i = 0; i < lines.length; i++) {
      final String line = lines[i];

      // Check if line starts with letter patterns (a., b., أ., ب., etc.)
      final RegExp pattern = RegExp(
          r'^([أ-ي]\.|\u0623\.|\u0628\.|\u062C\.|\u062F\.|[a-z]\.)(.+?):');

      if (pattern.hasMatch(line)) {
        // Bold formatting for lines starting with a., b., أ., ب., etc. until the colon
        final Match match = pattern.firstMatch(line)!;
        final String boldPart = '${match.group(1)!}${match.group(2)!}:';
        final String remainingText = line.substring(match.end);

        spans.add(
          TextSpan(
            text: boldPart,
            style: textTheme.bodyLarge?.copyWith(
              height: 1.5,
              color: kDarkWhiteColor500,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
        spans.add(
          TextSpan(
            text: remainingText,
            style: textTheme.bodyLarge?.copyWith(
              height: 1.5,
              color: kDarkWhiteColor500,
            ),
          ),
        );
      } else {
        // Regular formatting for other lines
        spans.add(
          TextSpan(
            text: line,
            style: textTheme.bodyLarge?.copyWith(
              height: 1.5,
              color: kDarkWhiteColor500,
            ),
          ),
        );
      }

      // Add line break except for the last line
      if (i < lines.length - 1) {
        spans.add(const TextSpan(text: '\n'));
      }
    }

    return RichText(
      textAlign: TextAlign.justify,
      text: TextSpan(children: spans),
    );
  }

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
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: kBlackColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildFormattedContent(context),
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
