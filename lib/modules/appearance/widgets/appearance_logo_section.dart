import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/core/services/image_compression_service.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/injections/injection.dart';
import 'package:salon_template/modules/appearance/cubit/appearance_cubit.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';

class AppearanceLogoSection extends StatelessWidget {
  const AppearanceLogoSection({required this.settings, super.key});

  final AppearanceSettings settings;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;

    return BlocBuilder<AppearanceCubit, AppearanceState>(
      buildWhen: (AppearanceState previous, AppearanceState current) =>
          previous.pendingLogoImage != current.pendingLogoImage ||
          previous.settings.logoAttribute != current.settings.logoAttribute,
      builder: (BuildContext context, AppearanceState state) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            // Logo Display (Square with radius 10)
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: appColors.outline, width: 1.5),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: _getLogoWidget(context, state),
              ),
            ),
            const SizedBox(width: 16),

            // Logo Title
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    LocaleKeys.logo.tr(),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Change button (Using IndicatorButton)
            SizedBox(
              width: 90,
              child: IndicatorButton(
                onPressed: () => _pickImage(context),
                isLoading: false,
                text: LocaleKeys.change.tr(),
                height: 40,
                bgColor: appColors.primaryVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getLogoWidget(BuildContext context, AppearanceState state) {
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;

    // Priority 1: Show pending logo image (user just picked)
    if (state.pendingLogoImage != null) {
      if (kIsWeb && state.pendingLogoImage!.bytes != null) {
        return Image.memory(state.pendingLogoImage!.bytes!, fit: BoxFit.cover);
      } else if (state.pendingLogoImage!.path != null) {
        return Image.file(
          File(state.pendingLogoImage!.path!),
          fit: BoxFit.cover,
        );
      }
    }

    // Priority 2: Show existing logo from backend
    final String? logoUrl = state.settings.logoUrl;
    if (logoUrl != null && logoUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: logoUrl,
        fit: BoxFit.cover,
        placeholder: (BuildContext context, String url) =>
            Container(color: appColors.outline),
        errorWidget: (BuildContext context, String url, Object error) =>
            Icon(Icons.error_outline, color: appColors.error, size: 24),
      );
    }

    // Priority 3: Show placeholder
    return Container(
      color: appColors.surfaceContainer,
      child: Icon(
        Icons.storefront_outlined,
        color: appColors.unselectedIndicatorColor,
        size: 24,
      ),
    );
  }

  Future<void> _pickImage(BuildContext context) async {
    final Either<String, FilePickerResult?> result =
        await DeviceHelper.pickImage();

    result.fold(
      (String error) {
        if (context.mounted) {
          CustomSnackBar.error(context, message: error);
        }
      },
      (FilePickerResult? pickerResult) async {
        if (!context.mounted) {
          return;
        }
        if (pickerResult != null && pickerResult.files.isNotEmpty) {
          PlatformFile pickedFile = pickerResult.files.first;

          final PlatformFile? compressed =
              await getIt<ImageCompressionService>().compressImage(
                platformFile: pickedFile,
                quality: 60,
              );

          if (compressed != null) {
            pickedFile = compressed;
          }

          if (context.mounted) {
            context.read<AppearanceCubit>().updateLogoImage(pickedFile);
          }
        }
      },
    );
  }
}
