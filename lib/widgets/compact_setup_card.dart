import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

/// Reusable compact setup/progress card used across the app.
///
/// - [progress] is a normalized value in range [0..1].
/// - You may optionally provide individual segment states (specialists/services/workingHours)
///   or provide [completedSegments] with [segmentsCount] (defaults to 3).
class CompactSetupCard extends StatelessWidget {
  final double progress;
  final VoidCallback? onTap;
  final bool? isSpecialistsCompleted;
  final bool? isServicesCompleted;
  final bool? isWorkingHoursCompleted;
  final int? completedSegments;
  final int segmentsCount;
  final bool showSegmentsRow;
  final bool showLabelsBelow;
  final String? titleKey;
  final String? badgeText;
  final EdgeInsetsGeometry margin;

  const CompactSetupCard({
    this.progress = 0.0,
    this.onTap,
    this.isSpecialistsCompleted,
    this.isServicesCompleted,
    this.isWorkingHoursCompleted,
    this.completedSegments,
    this.segmentsCount = 3,
    this.showSegmentsRow = false,
    this.showLabelsBelow = false,
    this.titleKey,
    this.badgeText,
    this.margin = const EdgeInsets.all(16),
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;

    final String title = (titleKey ?? LocaleKeys.complete_your_data).tr();
    final double effectiveProgress =
        completedSegments != null && segmentsCount > 0
        ? (completedSegments! / segmentsCount)
        : progress;
    final double clampedProgress = effectiveProgress.clamp(0.0, 1.0);
    final String percentLabel = '${(clampedProgress * 100).round()}%';

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        margin: margin,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.outline.withOpacity(0.5), width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              spacing: 8,
              children: <Widget>[
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w400,
                      fontSize: 19,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: onTap,
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: colors.primary,
                  ),
                  label: Text(
                    LocaleKeys.complete.tr(),
                    style: textTheme.bodyLarge?.copyWith(color: colors.primary),
                  ),
                ),
              ],
            ),

            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                LocaleKeys.complete_your_data_to_improve_your_experience.tr(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                  color: colors.onSurface.withOpacity(0.7),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              spacing: 10,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Text(
                  badgeText ?? percentLabel,
                  textAlign: TextAlign.end,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w400,
                    fontSize: 17,
                    color: colors.onSurface,
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: kPrimaryColor200
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FractionallySizedBox(
                          widthFactor: clampedProgress,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: colors.primaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            if (showSegmentsRow) ...<Widget>[
              const SizedBox(height: 10),
              SetupSegmentsRow(
                segmentStates: List<bool>.generate(segmentsCount, (int i) {
                  if (isSpecialistsCompleted != null && i == 0) {
                    return isSpecialistsCompleted!;
                  }
                  if (isServicesCompleted != null && i == 1) {
                    return isServicesCompleted!;
                  }
                  if (isWorkingHoursCompleted != null && i == 2) {
                    return isWorkingHoursCompleted!;
                  }
                  return i < (completedSegments ?? 0);
                }),
                showLabelsBelow: showLabelsBelow,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Segmented progress row used by [CompactSetupCard].
class SetupSegmentsRow extends StatelessWidget {
  final List<bool> segmentStates;
  final bool showLabelsBelow;
  final List<String>? labels;

  const SetupSegmentsRow({
    required this.segmentStates,
    this.showLabelsBelow = false,
    this.labels,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool isRtl = context.isRtl;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final BorderRadius baseRadius = BorderRadius.circular(12);

    final List<_SegmentMeta> metas =
        List<_SegmentMeta>.generate(
          segmentStates.length,
          (int i) => _SegmentMeta(
            labels?[i] ?? _defaultLabelFor(i, context),
            segmentStates[i],
          ),
        )..sort((a, b) {
          if (a.done == b.done) return 0;
          return a.done ? -1 : 1;
        });

    return Column(
      spacing: 6,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double totalWidth = constraints.maxWidth;
            const double gap = 2;
            final double adjustedWidth =
                (totalWidth - gap * (metas.length - 1)) / metas.length;
            return Container(
              height: 14,
              color: Colors.transparent,
              child: Stack(
                children: <Widget>[
                  for (int i = 0; i < metas.length; i++)
                    AnimatedPositioned(
                      key: ValueKey<String>('seg_$i-${metas[i].done}'),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      left: isRtl ? null : i * (adjustedWidth + gap),
                      right: isRtl ? i * (adjustedWidth + gap) : null,
                      width: adjustedWidth,
                      top: 0,
                      height: 14,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        decoration: BoxDecoration(
                          color: metas[i].done
                              ? colors.secondary
                              : colors.error.withOpacity(0.2),
                          borderRadius: baseRadius,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        if (showLabelsBelow)
          Row(
            children: <Widget>[
              for (final _SegmentMeta m in metas)
                Expanded(
                  child: Text(
                    m.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: m.done
                          ? colors.secondary
                          : colors.error.withOpacity(0.9),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  static String _defaultLabelFor(int index, BuildContext context) {
    switch (index) {
      case 0:
        return LocaleKeys.team.tr();
      case 1:
        return LocaleKeys.services.tr();
      case 2:
        return LocaleKeys.working_hours.tr();
      default:
        return '';
    }
  }
}

class _SegmentMeta {
  const _SegmentMeta(this.label, this.done);
  final String label;
  final bool done;
}
