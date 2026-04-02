import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/appearance/cubit/appearance_cubit.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';

class AppearanceColorPicker extends StatelessWidget {
  const AppearanceColorPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return BlocBuilder<AppearanceCubit, AppearanceState>(
      buildWhen: (AppearanceState previous, AppearanceState current) =>
          previous.pickerColor != current.pickerColor ||
          previous.suggestedColors != current.suggestedColors ||
          previous.selectedColorSource != current.selectedColorSource ||
          previous.settings.themeColor != current.settings.themeColor ||
          previous.isExtractingColors != current.isExtractingColors,
      builder: (BuildContext context, AppearanceState state) {
        final AppearanceCubit cubit = context.read<AppearanceCubit>();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Row(
            children: <Widget>[
              // Title
              Expanded(
                child: Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        LocaleKeys.select_color.tr(),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: cubit.resetToDefaultColor,
                      icon: const Icon(Icons.refresh, size: 20),
                      tooltip: LocaleKeys.reset.tr(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),

              // Shimmer placeholders while extracting
              if (state.isExtractingColors) ...<Widget>[
                const _ShimmerCircle(),
                const SizedBox(width: 12),
                const _ShimmerCircle(),
              ],

              // Logo Dominant Color #1
              if (!state.isExtractingColors && state.suggestedColors.isNotEmpty)
                _ColorCircle(
                  color: state.suggestedColors[0],
                  isSelected:
                      state.selectedColorSource == ColorSource.suggested1,
                  onTap: () => cubit.selectColorSource(ColorSource.suggested1),
                ),

              // Logo Dominant Color #2
              if (!state.isExtractingColors &&
                  state.suggestedColors.length >= 2) ...<Widget>[
                const SizedBox(width: 12),
                _ColorCircle(
                  color: state.suggestedColors[1],
                  isSelected:
                      state.selectedColorSource == ColorSource.suggested2,
                  onTap: () => cubit.selectColorSource(ColorSource.suggested2),
                ),
              ],

              // Vertical separator between suggested and picker
              if (state.isExtractingColors || state.suggestedColors.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: SizedBox(
                    height: 28,
                    child: VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: Theme.of(context).dividerColor,
                    ),
                  ),
                ),

              // Custom Picker circle (always last)
              _ColorCircle(
                color: state.pickerColor,
                isSelected: state.selectedColorSource == ColorSource.picker,
                showEditIcon: true,
                onTap: () {
                  cubit.selectColorSource(ColorSource.picker);
                  _showColorPicker(context, state.pickerColor);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showColorPicker(BuildContext context, Color initialColor) {
    final AppearanceCubit cubit = context.read<AppearanceCubit>();
    Color selectedColor = initialColor;

    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(LocaleKeys.select_color.tr()),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: selectedColor,
            onColorChanged: (Color color) => selectedColor = color,
            pickerAreaHeightPercent: 0.8,
            hexInputBar: true,
            enableAlpha: false,
            labelTypes: const <ColorLabelType>[],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              cubit.updatePickerColor(selectedColor);
              Navigator.of(context).pop();
            },
            child: Text(LocaleKeys.confirm.tr()),
          ),
        ],
      ),
    );
  }
}

class _ColorCircle extends StatelessWidget {
  const _ColorCircle({
    required this.color,
    required this.isSelected,
    required this.onTap,
    this.showEditIcon = false,
  });

  final Color color;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showEditIcon;

  @override
  Widget build(BuildContext context) {
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;
    final bool useLightForeground = color.computeLuminance() <= 0.5;
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final Color iconColor = useLightForeground
        ? (isDarkMode ? appColors.onSurface : appColors.surface)
        : (isDarkMode ? appColors.surface : appColors.onSurface);

    return Skeleton.leaf(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: appColors.onSurface.withValues(alpha: 0.1),
              width: 1.2,
            ),
          ),
          child: isSelected
              ? Icon(Icons.check, color: iconColor, size: 20)
              : showEditIcon
              ? Icon(
                  Icons.edit,
                  color: iconColor.withValues(alpha: 0.8),
                  size: 16,
                )
              : null,
        ),
      ),
    );
  }
}

class _ShimmerCircle extends StatelessWidget {
  const _ShimmerCircle();

  @override
  Widget build(BuildContext context) {
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;

    return Skeletonizer(
      enabled: true,
      child: Skeleton.leaf(
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: appColors.disabledBackground,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
