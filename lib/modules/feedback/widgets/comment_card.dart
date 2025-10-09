import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/fider/fider_comment.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';

class CommentCard extends StatelessWidget {
  const CommentCard({
    required this.comment,
    this.isShimmering = false,
    super.key,
  });

  final FiderComment comment;
  final bool isShimmering;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final Color secondaryColor =
        textTheme.bodySmall?.color ?? Colors.grey.shade600;

    return Skeletonizer(
      enabled: isShimmering,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // User info and date
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 16,
                  backgroundColor: kPrimaryColor.withOpacity(0.2),
                  child: Text(
                    comment.user.name.isNotEmpty
                        ? comment.user.name[0].toUpperCase()
                        : '?',
                    style: textTheme.bodyMedium?.copyWith(
                      color: kPrimaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        comment.user.name,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        comment.createdAt.passedTime,
                        style: textTheme.bodySmall?.copyWith(
                          color: secondaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                if (comment.editedAt != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: secondaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Edited', // TODO: localize
                      style: textTheme.bodySmall?.copyWith(
                        color: secondaryColor,
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // Comment content
            Text(comment.content, style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
