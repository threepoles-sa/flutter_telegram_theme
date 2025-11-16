import 'package:flutter/material.dart';
import 'package:module_config/module_config.dart';

/// ShareekMobile implementation of [DialogService]
/// Uses DialogHelper
class ShareekDialogService extends DialogService {
  final BuildContext _context;

  ShareekDialogService(this._context);

  @override
  Future<T?> show<T extends Object?>(dynamic widget) async {
    if (widget is! Widget) {
      throw ArgumentError('widget must be a Flutter Widget');
    }

    final result = await showDialog<T>(
      context: _context,
      builder: (context) => widget,
    );

    return result;
  }
}
