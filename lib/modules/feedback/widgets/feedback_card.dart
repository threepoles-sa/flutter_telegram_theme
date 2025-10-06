import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/data/models/fider/fider_tag.dart';
import 'package:salon_template/modules/feedback/cubit/feedback_cubit.dart';
import 'package:salon_template/modules/feedback/widgets/like_button.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';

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
    final Color secondaryColor =
        Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey.shade600;

    return Skeletonizer(
      enabled: widget.isShimmering,
      child: Card(
        elevation: 2,
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: widget.isShimmering ? null : () {},
          borderRadius: BorderRadius.circular(8),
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
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Status
                    Skeleton.ignore(child: _buildStatusBadge(context)),
                  ],
                ),

                // Description
                if (widget.post.description.isNotEmpty)
                  Text(
                    widget.post.description,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: secondaryColor),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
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
                              (t) => t.name == tag,
                              orElse: () => FiderTag(
                                id: 0,
                                name: tag,
                                slug: '',
                                color: '#0000FF',
                                isPublic: true,
                              ),
                            );
                        final Color tagColor = Color(
                          int.parse(
                            fiderTag.color.startsWith('#')
                                ? fiderTag.color.replaceFirst('#', '0xff')
                                : '0xff${fiderTag.color}',
                          ),
                        );

                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: tagColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: tagColor.withOpacity(0.5),
                            ),
                          ),
                          child: Text(
                            tag,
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
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: secondaryColor),
                    ),
                    const Spacer(),
                    // Icon(
                    //   Icons.thumb_up_outlined,
                    //   size: 16,
                    //   color: secondaryColor,
                    // ),
                    // const SizedBox(width: 4),
                    // Text(
                    //   '${widget.post.votesCount}',
                    //   style: Theme.of(
                    //     context,
                    //   ).textTheme.bodySmall?.copyWith(color: secondaryColor),
                    // ),
                    // const SizedBox(width: 12),
                    // Icon(
                    //   Icons.comment_outlined,
                    //   size: 16,
                    //   color: secondaryColor,
                    // ),
                    // const SizedBox(width: 4),
                    // Text(
                    //   '${widget.post.commentsCount}',
                    //   style: Theme.of(
                    //     context,
                    //   ).textTheme.bodySmall?.copyWith(color: secondaryColor),
                    // ),
                    Skeleton.ignore(
                      child: AnimatedLikeButton(
                        initiallyLiked: widget.post.hasVoted,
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
}
