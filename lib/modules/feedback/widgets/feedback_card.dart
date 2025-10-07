import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/models/fider/fider_tag.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/feedback/cubit/feedback_cubit.dart';
import 'package:salon_template/modules/feedback/widgets/like_button.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

class FeedbackCard extends StatefulWidget {
  const FeedbackCard({
    required this.post,
    this.isShimmering = false,
    super.key,
  });

  final FiderPost post;
  final bool isShimmering;

  @override
  State<FeedbackCard> createState() => _FeedbackCardState();
}

class _FeedbackCardState extends State<FeedbackCard> {
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final Color secondaryColor =
        textTheme.bodySmall?.color ?? Colors.grey.shade600;

    return Skeletonizer(
      enabled: widget.isShimmering,
      child: Container(
        // elevation: 2,
        // margin: EdgeInsets.zero,
        decoration: kContainerDecoration,
        child: InkWell(
          onTap: widget.isShimmering ? null : () {},
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              spacing: 12,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  spacing: 16,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    // Title
                    Text(
                      widget.post.title,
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
                if (widget.post.description.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _stripMarkdown(widget.post.description),
                      style: textTheme.bodyMedium?.copyWith(
                        color: secondaryColor,
                        height: 1,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                if (widget.post.tags.isNotEmpty && !widget.isShimmering)
                  Skeleton.ignore(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: widget.post.tags.map((String tag) {
                        final FiderTag fiderTag = context
                            .read<FeedbackCubit>()
                            .state
                            .tags
                            .firstWhere(
                              (t) => t.slug == tag,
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
                            color: tagColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(1000),
                            border: Border.all(color: tagColor),
                          ),
                          child: Text(
                            tag.capitalize,
                            style: TextStyle(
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
                      _formatDate(widget.post.createdAt),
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
                        initiallyLiked: widget.post.hasVoted,
                        votesCount: widget.post.votesCount,
                        onChanged: widget.isShimmering
                            ? null
                            : (bool liked) async {
                                if (liked) {
                                  await context
                                      .read<FeedbackCubit>()
                                      .createVoteForPost(widget.post.number);
                                } else {
                                  await context
                                      .read<FeedbackCubit>()
                                      .removeVoteFromPost(widget.post.number);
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
    Color badgeColor;
    String statusText;
    switch (widget.post.status.toLowerCase()) {
      case 'open':
        badgeColor = kBlueColor;
        statusText = LocaleKeys.status_open.tr();
        break;
      case 'planned':
        badgeColor = kOrangeColor;
        statusText = LocaleKeys.status_planned.tr();
        break;
      case 'started':
        badgeColor = kPurpleColor;
        statusText = LocaleKeys.status_started.tr();
        break;
      case 'completed':
        badgeColor = kGreenColor;
        statusText = LocaleKeys.status_completed.tr();
        break;
      case 'declined':
        badgeColor = kRedColor;
        statusText = LocaleKeys.status_declined.tr();
        break;
      default:
        badgeColor = kBlackColor800;
        statusText = widget.post.status;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        border: Border.all(color: badgeColor.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        statusText,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: badgeColor,
        ),
      ),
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
