import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/benefit_category.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/categorized_benefits_section.dart';

class BenefitsCard extends StatelessWidget {
  final Widget? header;
  final List<BenefitCategory> categories;
  const BenefitsCard({required this.categories, this.header, super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        children: <Widget>[
          if (header != null) ...<Widget>[header!] else ...<Widget>[
            const Gap(16),
            Center(
              child: Text(
                LocaleKeys.premium_benefits_header.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.tertiary,
                  fontSize: 17,
                ),
              ),
            ),
          ],
          const Gap(12),
          CategorizedBenefitsSection(
            categories: categories,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ],
      ),
    );
  }
}
