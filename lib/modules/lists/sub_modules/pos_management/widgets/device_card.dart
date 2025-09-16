import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/constants/app_constants.dart';
import 'package:sharik_app_core/data/models/device_model.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:slide_countdown/slide_countdown.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

class DeviceCard extends StatelessWidget {
  final DeviceModel device;
  final bool isConnected;
  final RequestStatus? connectionStatus;
  final VoidCallback? onConnect;
  final VoidCallback? onDisconnect;
  final bool isSelectable;
  final bool isShimmering;
  final bool isCurrentDevice;
  final bool isInUse;
  final Duration? remaining;

  const DeviceCard({
    required this.device,
    required this.isConnected,
    this.connectionStatus,
    this.onConnect,
    this.onDisconnect,
    this.isSelectable = false,
    this.isShimmering = false,
    this.isCurrentDevice = false,
    this.isInUse = false,
    this.remaining,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isLoading = connectionStatus == RequestStatus.loading;

    return Skeletonizer(
      enabled: isShimmering,
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(horizontal: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: isSelectable
              ? (isLoading ? null : (isConnected ? onDisconnect : onConnect))
              : null,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              spacing: 20,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Device Icon and Status
                Row(
                  spacing: 12,
                  children: <Widget>[
                    // Device Icon
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.phone_android_rounded,
                        color: theme.primaryColor,
                        size: 24,
                      ),
                    ),

                    // Device Name and Model
                    Expanded(
                      child: Column(
                        spacing: 4,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            device.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          // Use LayoutBuilder + Wrap so the model text and badges can
                          // wrap to new lines instead of overflowing horizontally.
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            crossAxisAlignment: WrapCrossAlignment.start,
                            children: <Widget>[
                              if (device.model.isNotBlank)
                                Text(
                                  device.model ?? '',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: kGrayColor,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  softWrap: true,
                                  maxLines: 3,
                                ),
                              if (isCurrentDevice)
                                Skeleton.ignore(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: kGreenColor.withAlpha(25),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: kGreenColor),
                                    ),
                                    child: Text(
                                      LocaleKeys.current_device.tr(),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: kGreenColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ),
                              if (isInUse)
                                Skeleton.ignore(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: kOrangeColor.withAlpha(25),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: kOrangeColor),
                                    ),
                                    child: Row(
                                      spacing: 8,
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: <Widget>[
                                        LoadingAnimationWidget.beat(
                                          color: kOrangeColor,
                                          size: 14,
                                        ),
                                        Text(
                                          LocaleKeys.in_use.tr(),
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: kOrangeColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isSelectable) _buildStatusIndicator(theme),
                  ],
                ),

                // Connection Button
                if (isSelectable)
                  ElevatedButton(
                    onPressed: isLoading
                        ? () {}
                        : (isConnected ? onDisconnect : onConnect),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isConnected
                          ? kRedColor
                          : theme.primaryColor,
                      foregroundColor: kWhiteColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(kRadius),
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: kAnimationDuration,
                      transitionBuilder:
                          (Widget child, Animation<double> animation) =>
                              FadeTransition(opacity: animation, child: child),
                      child: isLoading
                          ? Row(
                              key: const ValueKey('loading'),
                              spacing: 8,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                LoadingAnimationWidget.staggeredDotsWave(
                                  color: kWhiteColor,
                                  size: 24,
                                ),
                                Text(
                                  isConnected
                                      ? LocaleKeys.disconnecting.tr()
                                      : LocaleKeys.connecting.tr(),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              key: const ValueKey('text'),
                              mainAxisSize: MainAxisSize.min,
                              spacing: 8,
                              children: <Widget>[
                                Icon(isConnected ? Icons.link_off : Icons.link),
                                Text(
                                  isConnected
                                      ? LocaleKeys.disconnect.tr()
                                      : LocaleKeys.connect.tr(),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (isInUse && remaining != null)
                                  Skeleton.ignore(
                                    child: Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          const Text('('),
                                          SlideCountdown(
                                            key: UniqueKey(),
                                            duration: remaining!,
                                            slideDirection: SlideDirection.down,
                                            padding: EdgeInsets.zero,
                                            // separatorPadding: EdgeInsets.zero,
                                            decoration: const BoxDecoration(),
                                          ),
                                          const Text(')'),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(ThemeData theme) {
    Color statusColor;
    IconData statusIcon;

    switch (connectionStatus) {
      case RequestStatus.success:
        statusColor = kGreenColor;
        statusIcon = Icons.check_circle;
        break;
      case RequestStatus.loading:
        statusColor = kOrangeColor;
        statusIcon = Icons.sync;
        break;
      case RequestStatus.failure:
        statusColor = kRedColor;
        statusIcon = Icons.error;
        break;
      default:
        statusColor = kGrayColor;
        statusIcon = Icons.radio_button_unchecked;
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: statusColor.withAlpha(25),
        shape: BoxShape.circle,
      ),
      child: Icon(statusIcon, color: statusColor, size: 16),
    );
  }
}
