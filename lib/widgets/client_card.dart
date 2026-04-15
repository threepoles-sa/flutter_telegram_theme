import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:super_animations/super_animations.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:url_launcher/url_launcher.dart';

class ClientCard extends StatefulWidget {
  final Client? client;
  final bool selected;
  final VoidCallback? onTap;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final bool isLoading;

  const ClientCard({
    super.key,
    this.client,
    this.selected = false,
    this.onTap,
    this.titleStyle,
    this.subtitleStyle,
    this.isLoading = false,
  });

  @override
  State<ClientCard> createState() => _ClientCardState();
}

class _ClientCardState extends State<ClientCard> {
  bool phoneCopied = false;
  Timer? _phoneCopiedTimer;
  static const Duration _phoneCopiedDuration = Duration(seconds: 2);
  @override
  Widget build(BuildContext context) {
    // Use a dummy client when requesting loading skeletons so the
    // same ListTile structure is shown by Skeletonizer.
    final Client displayClient =
        widget.client ?? Client(dialCode: '', name: '', phoneNumber: '');
    final String name = (displayClient.name ?? '').trim();
    final String phone = displayClient.fullPhoneNumber.trim();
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

    // Normalize phone values once and reuse across action handlers
    final String rawNumber =
        '${displayClient.dialCode ?? ''}${displayClient.phoneNumber ?? ''}';
    final String digitsOnly = rawNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    final String waNumber = digitsOnly.replaceAll('+', '');
    final bool hasPhone = digitsOnly.isNotEmpty;
    final bool actionsEnabled = !widget.isLoading && hasPhone;

    // Action container style matches GlobalFilterButton
    final ThemeData theme = Theme.of(context);
    final ChipThemeData chipTheme = ChipTheme.of(context);
    final Color enabledIconColor =
        chipTheme.labelStyle?.color ?? theme.colorScheme.onSurface;
    final Color disabledIconColor = enabledIconColor.withOpacity(0.45);
    final Color iconColor = (widget.isLoading || !hasPhone)
        ? disabledIconColor
        : enabledIconColor;
    final Color actionBackgroundColor = widget.isLoading
        ? (chipTheme.disabledColor ??
              chipTheme.backgroundColor ??
              Colors.grey.shade300)
        : (chipTheme.backgroundColor ?? theme.colorScheme.surface);

    return Skeletonizer(
      enabled: widget.isLoading,
      child: ListTile(
        selected: widget.selected,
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
            style: widget.titleStyle ?? const TextStyle(fontSize: 17),
          ),
        ),
        subtitle: subtitle.isNotEmpty
            ? Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  subtitle.formatPhoneNumber,
                  textDirection: TextDirection.ltr,
                  style:
                      widget.subtitleStyle ??
                      const TextStyle(fontSize: 16, color: kDarkWhiteColor),
                ),
              )
            : null,
        trailing: Skeleton.ignore(
          child: Row(
            spacing: 8,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _ActionBox(
                backgroundColor: actionBackgroundColor,
                icon: FaIcon(
                  FontAwesomeIcons.whatsapp,
                  size: 18,
                  color: iconColor,
                ),
                onPressed: actionsEnabled
                    ? () async {
                        if (waNumber.isEmpty) {
                          CustomSnackBar.error(
                            context,
                            message: LocaleKeys.invalid_url.tr(),
                          );
                          return;
                        }
                        final Uri uri = Uri.parse('https://wa.me/$waNumber');
                        try {
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            );
                          } else {
                            CustomSnackBar.error(
                              context,
                              message: LocaleKeys.invalid_url.tr(),
                            );
                          }
                        } catch (_) {
                          CustomSnackBar.error(
                            context,
                            message: LocaleKeys.invalid_url.tr(),
                          );
                        }
                      }
                    : null,
              ),

              _ActionBox(
                backgroundColor: actionBackgroundColor,
                icon: Icon(Icons.call, size: 18, color: iconColor),
                onPressed: actionsEnabled
                    ? () async {
                        if (digitsOnly.isEmpty) {
                          CustomSnackBar.error(
                            context,
                            message: LocaleKeys.invalid_url.tr(),
                          );
                          return;
                        }
                        final Uri uri = Uri(scheme: 'tel', path: digitsOnly);
                        try {
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri);
                          } else {
                            CustomSnackBar.error(
                              context,
                              message: LocaleKeys.invalid_url.tr(),
                            );
                          }
                        } catch (_) {
                          CustomSnackBar.error(
                            context,
                            message: LocaleKeys.invalid_url.tr(),
                          );
                        }
                      }
                    : null,
              ),

              _ActionBox(
                backgroundColor: actionBackgroundColor,
                icon: AnimatedContent<IconData>(
                  state: phoneCopied ? Icons.check : Icons.copy,
                  animations: <SuperAnimationStep>[
                    const SuperAnimationStep.fade(
                      duration: Duration(milliseconds: 160),
                      begin: 0.0,
                      end: 1.0,
                    ),
                    const SuperAnimationStep.scale(
                      duration: Duration(milliseconds: 200),
                      begin: 0.75,
                      end: 1.0,
                    ),
                  ],
                  builder: (BuildContext context, IconData state) =>
                      Icon(state, size: 18, color: iconColor),
                ),
                onPressed: actionsEnabled
                    ? () async {
                        await Clipboard.setData(
                          ClipboardData(text: digitsOnly),
                        );
                        HapticFeedback.lightImpact();
                        setState(() {
                          phoneCopied = true;
                        });
                        _phoneCopiedTimer?.cancel();
                        _phoneCopiedTimer = Timer(_phoneCopiedDuration, () {
                          if (!mounted) return;
                          setState(() {
                            phoneCopied = false;
                          });
                        });
                      }
                    : null,
              ),
            ],
          ),
        ),
        shape: kUnSelectedCardShapeBorder,
        onTap: widget.onTap,
      ),
    );
  }

  @override
  void dispose() {
    _phoneCopiedTimer?.cancel();
    super.dispose();
  }
}

class _ActionBox extends StatelessWidget {
  final Color backgroundColor;
  final Widget icon;
  final VoidCallback? onPressed;

  const _ActionBox({
    required this.backgroundColor,
    required this.icon,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Center(
      child: IconButton(
        splashRadius: 20,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 44, height: 44),
        icon: icon,
        onPressed: onPressed,
      ),
    ),
  );
}
