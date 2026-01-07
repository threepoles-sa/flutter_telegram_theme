import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/appearance/cubit/appearance_cubit.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';

class AppearanceColorPicker extends StatelessWidget {
  const AppearanceColorPicker({required this.settings, super.key});

  final AppearanceSettings settings;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          // Brand Color Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  LocaleKeys.select_color.tr(),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // Color Indicator & Picker Action
          Skeleton.leaf(
            child: GestureDetector(
              onTap: () => _showColorPicker(context),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: settings.themeColor ?? kPrimaryColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: kWhiteColor200, width: 2),
                ),
                child: const Icon(
                  Icons.colorize_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showColorPicker(BuildContext context) {
    final AppearanceCubit cubit = context.read<AppearanceCubit>();
    Color selectedColor = settings.themeColor ?? kPrimaryColor;

    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(LocaleKeys.select_color.tr()),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: selectedColor,
            onColorChanged: (Color color) => selectedColor = color,
            pickerAreaHeightPercent: 0.8,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              cubit.updateThemeColor(selectedColor);
              Navigator.of(context).pop();
            },
            child: Text(LocaleKeys.confirm.tr()),
          ),
        ],
      ),
    );
  }
}
