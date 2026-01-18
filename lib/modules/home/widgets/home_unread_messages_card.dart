import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class HomeUnreadMessagesCard extends StatelessWidget {
  final int unreadCount;

  const HomeUnreadMessagesCard({required this.unreadCount, super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outline.withOpacity(0.3)),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.chat_bubble_outline, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              LocaleKeys.home_unread_messages.tr(),
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (unreadCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                unreadCount.toString(),
                style: textTheme.bodySmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          TextButton(
            onPressed: () {},
            child: Text(
              LocaleKeys.home_view_messages.tr(),
              style: textTheme.bodySmall?.copyWith(color: colors.primary),
            ),
          ),
          TextButton(
            onPressed: () {},
            child: Text(
              LocaleKeys.home_hide_messages.tr(),
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurface.withOpacity(0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
