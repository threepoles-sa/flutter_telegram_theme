import 'package:flutter/material.dart';
import 'package:module_config/module_config.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';

/// ShareekMobile implementation of [BottomSheetService]
/// Uses CustomBottomSheet helper
class ShareekBottomSheetService extends BottomSheetService {
  final BuildContext _context;

  ShareekBottomSheetService(this._context);

  @override
  Future<T?> show<T extends Object?>(dynamic widget) async {
    if (widget is! Widget) {
      throw ArgumentError('widget must be a Flutter Widget');
    }

    final result = await CustomBottomSheet.showFullCustomize(
      _context,
      widget: (context) => widget,
    );

    return result as T?;
  }
}
