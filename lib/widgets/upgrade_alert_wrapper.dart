import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/global.dart';
import 'package:upgrader/upgrader.dart';

class UpgradeAlertWrapper extends StatelessWidget {
  final Widget child;

  const UpgradeAlertWrapper({
    required this.child, super.key,
  });

  // Global singleton Upgrader instance with a unique key
  static final Upgrader _globalUpgrader = Upgrader(
    debugLogging: kDebugMode,
    debugDisplayAlways: false,
    durationUntilAlertAgain: kDebugMode
        ? const Duration(seconds: 30)
        : const Duration(hours: 12),
  );

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      print('UpgradeAlertWrapper built at: ${DateTime.now()}');
    }
    
    return UpgradeAlert(
      dialogKey: const GlobalObjectKey('global_upgrade_dialog'),
      navigatorKey: globalAppRouter.navigatorKey,
      upgrader: _globalUpgrader,
      shouldPopScope: () => false,
      barrierDismissible: false,
      child: child,
    );
  }
}
