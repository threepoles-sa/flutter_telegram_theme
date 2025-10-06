import 'package:flutter/material.dart';
import 'package:salon_template/data/models/fider/fider_post.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/modules/feedback/widgets/like_button.dart';
import 'package:salon_template/modules/feedback/cubit/feedback_cubit.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

/// A reusable card widget for rendering an Astuto post in the feedback module.
///
/// Matches the style used previously in the features/issues tabs: title,
/// optional description, created date and an optional status badge.
class FeedbackCard extends StatefulWidget {
  const FeedbackCard({
    super.key,
    required this.post,
    this.onTap,
    this.showStatus = true,
  });

  final FiderPost post;
  final VoidCallback? onTap;
  final bool showStatus;

  @override
  State<FeedbackCard> createState() => _FeedbackCardState();
}

class _FeedbackCardState extends State<FeedbackCard> {
  late bool _liked;

  @override
  void initState() {
    super.initState();
    // Initialize liked state from Fider Post's hasVoted flag
    _liked = widget.post.hasVoted;
  }

  Future<void> _onLikeChanged(bool liked) async {
    setState(() => _liked = liked); // optimistic

    final FeedbackCubit cubit = context.read<FeedbackCubit>();

    if (liked) {
      // Fider API uses post 'number'
      final bool ok = await cubit.createVoteForPost(widget.post.number);
      if (!ok) {
        setState(() => _liked = !liked); // revert
        if (context.mounted) {
          // show error
          try {
            context.showErrorSnackBar(message: 'Failed to like the post');
          } catch (_) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to like the post')),
            );
          }
        }
      }
    } else {
      // Fider API: DELETE /api/v1/posts/{number}/votes
      final bool ok = await cubit.removeVoteFromPost(widget.post.number);
      if (!ok) {
        setState(() => _liked = !liked);
        if (context.mounted) {
          try {
            context.showErrorSnackBar(message: 'Failed to unlike the post');
          } catch (_) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to unlike the post')),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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

              // Optional description
              if (widget.post.description.isNotEmpty) ...<Widget>[
                Text(
                  widget.post.description,
                  style: textTheme.bodyMedium?.copyWith(color: kGrayColor),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              Row(
                children: <Widget>[
                  const Icon(Icons.access_time, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    widget.post.createdAt.toLocal().toString(),
                    style: textTheme.bodySmall?.copyWith(color: Colors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),

              // Footer: created date + optional status badge
              Row(
                children: <Widget>[
                  AnimatedLikeButton(
                    initiallyLiked: _liked,
                    onChanged: _onLikeChanged,
                  ),

                  const Spacer(),

                  if (widget.showStatus)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.post.status,
                        style: textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
