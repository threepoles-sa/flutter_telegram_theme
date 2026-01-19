import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/modules/home/widgets/home_section_header.dart';

class HomeSummarySection extends StatelessWidget {
  final List<HomeSummaryItem> items;

  const HomeSummarySection({required this.items, super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      spacing: 12,
      children: <Widget>[
        HomeSectionHeader(title: LocaleKeys.summary_for_salon.tr()),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(kRadius),
            border: Border.all(color: colors.outline),
          ),
          child: Column(
            spacing: 12,
            children: <Widget>[
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  const double gap = 12;
                  final double itemWidth = (constraints.maxWidth - gap) / 2;

                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: items
                        .map(
                          (HomeSummaryItem e) => SizedBox(
                            width: itemWidth,
                            child: _SummaryTile(item: e),
                          ),
                        )
                        .toList(),
                  );
                },
              ),

              // Show more button
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: () {
                    // TODO: navigate to detailed reports
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: colors.onSurface,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: context.isLtr
                        ? <Widget>[
                            const Icon(
                              Icons.chevron_left,
                              size: 20,
                            ),

                            Text(
                              LocaleKeys.more_reports.tr(),
                              style: theme.textTheme.bodyMedium,
                            ),
                          ]
                        : <Widget>[
                            Text(
                              LocaleKeys.more_reports.tr(),
                              style: theme.textTheme.bodyMedium,
                            ),

                            const Icon(
                              Icons.chevron_right,
                              size: 20,
                            ),
                          ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final HomeSummaryItem item;

  const _SummaryTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
      child: Row(
        spacing: 12,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(8),
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: colors.onTertiary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgPicture.asset(
              item.icon,
              width: 18,
              height: 18,
              colorFilter: const ColorFilter.mode(
                Colors.black,
                BlendMode.srcIn,
              ),
            ),
          ),

          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                item.value,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),

              Text(
                item.titleKey.tr(),
                style: textTheme.bodySmall?.copyWith(
                  color: colors.tertiary,
                  height: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
