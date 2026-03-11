import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/campaign/cubit/campaign_cubit.dart';
import 'package:salon_template/modules/campaign/widgets/gradient_linear_progress.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_text_styles.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';

class CampaignProgressBar extends StatelessWidget {
  const CampaignProgressBar({super.key});

  String _formatDuration(Duration d) {
    final int days = d.inDays;
    final int hours = d.inHours.remainder(24);
    final int minutes = d.inMinutes.remainder(60);

    if (days > 0) {
      final String andWord = LocaleKeys.campaign_and.tr();
      return '$hours ${LocaleKeys.campaign_campaign_hours.tr()} $andWord $days ${LocaleKeys.campaign_campaign_days.tr()}';
    } else if (hours > 0) {
      final String andWord = LocaleKeys.campaign_and.tr();
      return '$minutes ${LocaleKeys.campaign_campaign_minutes.tr()} $andWord $hours ${LocaleKeys.campaign_campaign_hours.tr()}';
    } else {
      return '$minutes ${LocaleKeys.campaign_campaign_minutes.tr()}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colorScheme = theme.colorScheme;
    final AppColors appColors = theme.extension<AppColors>()!;
    final AppTextStyles appTextStyles = theme.extension<AppTextStyles>()!;

    return Column(
      children: <Widget>[
        BlocBuilder<CampaignCubit, CampaignState>(
          buildWhen: (CampaignState previous, CampaignState current) =>
              previous.availableCampaigns != current.availableCampaigns ||
              previous.remainingTime != current.remainingTime,
          builder: (BuildContext context, CampaignState state) {
            final AvailableCampaign? avail =
                state.availableCampaigns?.isNotEmpty == true
                ? state.availableCampaigns!.first
                : null;

            if (avail == null) {
              return kEmptyWidget;
            }

            Duration totalDur = Duration.zero;
            Duration remaining = Duration.zero;
            if (avail.startsAt != null && avail.endsAt != null) {
              final DateTime now = DateTime.now();
              totalDur = avail.endsAt!.difference(avail.startsAt!);
              remaining = avail.endsAt!.difference(now);
              if (remaining.isNegative) remaining = Duration.zero;
            }

            final double progress = totalDur.inSeconds > 0
                ? 1 - remaining.inSeconds / totalDur.inSeconds
                : 0.0;
            final String formattedDuration = _formatDuration(remaining);

            return Column(
              spacing: 6,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  spacing: 16,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      LocaleKeys.campaign_duration.tr(),
                      style: appTextStyles.title.copyWith(
                        fontSize: 25,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Flexible(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: RichText(
                          softWrap: true,
                          text: TextSpan(
                            children: <TextSpan>[
                              TextSpan(
                                text: '${LocaleKeys.campaign_time_left.tr()} ',
                                style: textTheme.bodyLarge?.copyWith(
                                  color: appColors.secondary,
                                ),
                              ),
                              TextSpan(
                                text: formattedDuration,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: colorScheme.tertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                GradientLinearProgress(progress: progress),
              ],
            );
          },
        ),
        kGap20,
      ],
    );
  }
}
