import 'package:flutter/material.dart';
import 'package:module_config/module_config.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';

/// ShareekMobile implementation of [SnackbarService]
/// Uses CustomSnackBar from sharik_app_core
class ShareekSnackbarService extends SnackbarService {
  final BuildContext _context;

  ShareekSnackbarService(this._context);

  @override
  void show(SnackbarType type, String message) {
    switch (type) {
      case SnackbarType.success:
        CustomSnackBar.successful(_context, message: message);
        break;
      case SnackbarType.error:
        CustomSnackBar.error(_context, message: message);
        break;
      case SnackbarType.warning:
        CustomSnackBar.warning(_context, message: message);
        break;
      case SnackbarType.info:
        CustomSnackBar.successful(
          _context,
          message: message,
        ); // Using successful for info
        break;
    }
  }
}
