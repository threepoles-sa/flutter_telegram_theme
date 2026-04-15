import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/models/fider/fider_tag.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/feedback/cubit/feedback_cubit.dart';
import 'package:salon_template/modules/feedback/widgets/like_button.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';

class FeedbackCard extends StatelessWidget {
  final VoidCallback? onTap;

  const FeedbackCard({
    required this.post,
    this.onTap,
    this.isShimmering = false,
    super.key,
  });

  final FiderPost post;
  final bool isShimmering;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final Color secondaryColor =
        textTheme.bodySmall?.color ?? context.appColors.onSurfaceVariant;

    final String languageCode = context.locale.languageCode;

    return Skeletonizer(
      enabled: isShimmering,
      child: Container(
        // elevation: 2,
        // margin: EdgeInsets.zero,
        decoration: containerDecoration(context),
        child: InkWell(
          onTap: isShimmering ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              spacing: 6,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  spacing: 16,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    // Title
                    Text(
                      post.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Status
                    Skeleton.ignore(child: _buildStatusBadge(context)),
                  ],
                ),

                // Description: render plain text only (strip markdown characters)
                if (post.description.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _stripMarkdown(post.description),
                      style: textTheme.bodyMedium?.copyWith(
                        color: secondaryColor,
                        height: 1,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                if (post.tags.isNotEmpty && !isShimmering)
                  Skeleton.ignore(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: post.tags.map((String tag) {
                        final FiderTag fiderTag = context
                            .read<FeedbackCubit>()
                            .state
                            .tags
                            .firstWhere(
                              (FiderTag t) => t.slug == tag,
                              orElse: () => FiderTag(
                                id: 0,
                                name: tag,
                                slug: '',
                                color: '#AFD3CE',
                                isPublic: true,
                              ),
                            );
                        final Color tagColor = Color(
                          int.parse(
                            fiderTag.color.startsWith('#')
                                ? fiderTag.color.replaceFirst('#', 'FF')
                                : 'FF${fiderTag.color}',
                            radix: 16,
                          ),
                        );

                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: tagColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: tagColor),
                          ),
                          child: Text(
                            AppStrings.translateFeedbackTag(
                              fiderTag.slug,
                              languageCode,
                            ),
                            style: context.appTextStyles.labelSmall.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: tagColor,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: secondaryColor,
                    ),
                    kGap5,
                    Text(
                      _formatDate(post.createdAt),
                      style: textTheme.bodyMedium?.copyWith(
                        color: secondaryColor,
                      ),
                    ),
                    kGap10,

                    // Icon(
                    //   Icons.comment_outlined,
                    //   size: 16,
                    //   color: secondaryColor,
                    // ),
                    // kGap5,
                    // Text(
                    //   '${widget.post.commentsCount}',
                    //   style: Theme.of(
                    //     context,
                    //   ).textTheme.bodyMedium?.copyWith(color: secondaryColor),
                    // ),
                    const Spacer(),

                    Skeleton.ignore(
                      child: AnimatedLikeButton(
                        initiallyLiked: post.hasVoted,
                        votesCount: post.votesCount,
                        onChanged: isShimmering
                            ? null
                            : (bool liked) async {
                                if (liked) {
                                  await context
                                      .read<FeedbackCubit>()
                                      .createVoteForPost(post.number);
                                } else {
                                  await context
                                      .read<FeedbackCubit>()
                                      .removeVoteFromPost(post.number);
                                }
                              },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context) {
    final AppColors appColors = context.appColors;
    Color badgeColor;
    String statusText;
    switch (post.status.toLowerCase()) {
      case 'open':
        badgeColor = appColors.info;
        statusText = LocaleKeys.status_open.tr();
        break;
      case 'planned':
        badgeColor = appColors.warning;
        statusText = LocaleKeys.status_planned.tr();
        break;
      case 'started':
        badgeColor = appColors.statusInProgress;
        statusText = LocaleKeys.status_started.tr();
        break;
      case 'completed':
        badgeColor = appColors.statusSuccess;
        statusText = LocaleKeys.status_completed.tr();
        break;
      case 'declined':
        badgeColor = appColors.error;
        statusText = LocaleKeys.status_declined.tr();
        break;
      default:
        badgeColor = appColors.onSurfaceTertiary;
        statusText = post.status;
    }

    return Row(
      spacing: 8,
      children: <Widget>[
        // Status text
        Text(
          statusText,
          textAlign: TextAlign.center,
          style: context.textTheme.titleSmall,
        ),

        // Colored dot
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: badgeColor, shape: BoxShape.circle),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) => date.passedTime;

  String _stripMarkdown(String input) {
    // Very small sanitization: remove common markdown characters while keeping text
    String out = input
        .replaceAll(RegExp(r'\*\*'), '')
        .replaceAll(RegExp(r'\*'), '')
        .replaceAll(RegExp(r'\_\_'), '')
        .replaceAll(RegExp(r'\_'), '')
        .replaceAll(RegExp(r'\`'), '')
        .replaceAll(RegExp(r'\!\[.*?\]\(.*?\)'), '')
        .replaceAll(RegExp(r'\[([^\]]+)\]\(([^)]+)\)'), r'$1')
        .replaceAll(RegExp(r'\>\s?'), '')
        .replaceAll(RegExp(r'\#{1,6}\s?'), '');

    // Remove new lines and collapse multiple whitespace into a single space.
    // out = out.replaceAll(RegExp(r'\s+'), ' ').trim();
    return out;
  }
}
