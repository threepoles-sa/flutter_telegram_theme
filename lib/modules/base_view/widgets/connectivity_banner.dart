import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/base_view/cubit/base_view_state.dart';

class ConnectivityBanner extends StatelessWidget {
  final bool isConnected;
  final ConnectivityDisplayMode displayMode;
  final VoidCallback onToggleMode;
  final bool showOnlineToast;

  const ConnectivityBanner({
    required this.isConnected,
    required this.onToggleMode,
    super.key,
    this.displayMode = ConnectivityDisplayMode.toast,
    this.showOnlineToast = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!isConnected && displayMode == ConnectivityDisplayMode.toast) {
      return _buildOfflineToast(context);
    }

    if (!isConnected && displayMode == ConnectivityDisplayMode.banner) {
      return _buildOfflineBanner();
    }

    return const SizedBox.shrink();
  }

  Widget _buildOfflineToast(BuildContext context) => Center(
        child: Dismissible(
          key: const Key('offline_toast'),
          direction: DismissDirection.vertical,
          onDismissed: (_) => onToggleMode(),
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(12),
            color: kPrimaryColor,
            child: InkWell(
              onTap: onToggleMode,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.85,
                  minWidth: 200,
                ),
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.wifi_off, color: kWhiteColor, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        LocaleKeys.no_internet_connection.tr(),
                        style: const TextStyle(
                          color: kWhiteColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    LoadingAnimationWidget.staggeredDotsWave(
                      color: kWhiteColor,
                      size: 24,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildOfflineBanner() => Container(
        height: 32,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 5),
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: kPrimaryColor,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.wifi_off, color: kWhiteColor, size: 16),
            const SizedBox(width: 8),
            Text(
              LocaleKeys.no_internet_connection.tr(),
              style: const TextStyle(
                color: kWhiteColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 10),
            LoadingAnimationWidget.staggeredDotsWave(
              color: kWhiteColor,
              size: 24,
            ),
          ],
        ),
      );
}
