import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class HomeUnreadMessagesCard extends StatelessWidget {
  final int unreadCount;

  const HomeUnreadMessagesCard({required this.unreadCount, super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colors = theme.colorScheme;
    const EdgeInsets textButtonPadding = EdgeInsets.fromLTRB(12, 12, 12, 4);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: colors.outline),
      ),
      child: Column(
        children: <Widget>[
          //Title and icon
          Row(
            spacing: 8,
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              SvgPicture.asset(
                AppStrings.chatNotificationsIcon,
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(colors.tertiary, BlendMode.srcIn),
              ),

              Text(
                LocaleKeys.home_unread_messages.tr(
                  args: <String>[unreadCount.toString()],
                ),
                style: textTheme.bodyLarge,
              ),
            ],
          ),

          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(padding: textButtonPadding),
                child: Text(
                  LocaleKeys.home_hide_messages.tr(),
                  style: TextStyle(color: colors.surfaceBright),
                ),
              ),

              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(padding: textButtonPadding),
                child: Text(LocaleKeys.home_view_messages.tr()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
