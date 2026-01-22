import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ClientCard extends StatelessWidget {
  final Client? client;
  final bool selected;
  final VoidCallback? onTap;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final bool isLoading;

  const ClientCard({
    Key? key,
    this.client,
    this.selected = false,
    this.onTap,
    this.titleStyle,
    this.subtitleStyle,
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Use a dummy client when requesting loading skeletons so the
    // same ListTile structure is shown by Skeletonizer.
    final Client displayClient =
        client ?? Client(dialCode: '', name: '', phoneNumber: '');
    final String name = (displayClient.name ?? '').trim();
    final String phone =
        '${displayClient.dialCode ?? ''} ${displayClient.phoneNumber ?? ''}'
            .trim();
    final String title = name.isNotEmpty
        ? name
        : (phone.isNotEmpty ? phone.formatPhoneNumber : 'Clients');
    final String subtitle = name.isNotEmpty && phone.isNotEmpty ? phone : '';
    final String? avatarUrl = displayClient.avatarUrl;

    final String initials = name.isNotEmpty
        ? name
              .split(RegExp(r'\s+'))
              .where((String part) => part.isNotEmpty)
              .take(2)
              .map((String part) => part.characters.first)
              .join()
              .toUpperCase()
        : (phone.isNotEmpty ? phone.characters.first : '?');

    return Skeletonizer(
      enabled: isLoading,
      child: ListTile(
        selected: selected,
        leading: Skeleton.shade(
          child: CircleAvatar(
            backgroundImage: avatarUrl?.isURL ?? false
                ? CachedNetworkImageProvider(avatarUrl ?? '')
                : null,
            child: displayClient.avatarUrl?.isURL ?? false
                ? null
                : Text(initials, style: const TextStyle(height: .5)),
          ),
        ),
        title: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            title,
            textDirection: TextDirection.ltr,
            style: titleStyle ?? const TextStyle(fontSize: 17),
          ),
        ),
        subtitle: subtitle.isNotEmpty
            ? Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  subtitle.formatPhoneNumber,
                  textDirection: TextDirection.ltr,
                  style:
                      subtitleStyle ??
                      const TextStyle(fontSize: 16, color: kDarkWhiteColor),
                ),
              )
            : null,
        trailing: const Skeleton.ignore(
          child: Icon(Icons.chevron_right, color: kDarkWhiteColor500),
        ),
        shape: kUnSelectedCardShapeBorder,
        onTap: onTap,
      ),
    );
  }
}
