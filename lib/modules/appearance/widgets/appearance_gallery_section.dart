import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/core/services/image_compression_service.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/injections/injection.dart';
import 'package:salon_template/modules/appearance/cubit/appearance_cubit.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:salon_template/modules/appearance/model/salon_attribute.dart';
import 'package:salon_template/modules/appearance/widgets/appearance_image_order_sheet.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';

class AppearanceGallerySection extends StatelessWidget {
  const AppearanceGallerySection({required this.settings, super.key});

  final AppearanceSettings settings;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;

    return BlocBuilder<AppearanceCubit, AppearanceState>(
      buildWhen: (AppearanceState previous, AppearanceState current) =>
          previous.pendingGalleryImages != current.pendingGalleryImages ||
          previous.removedGalleryIds != current.removedGalleryIds ||
          previous.settings.galleryAttributes !=
              current.settings.galleryAttributes,
      builder: (BuildContext context, AppearanceState state) {
        // Get existing gallery images (excluding removed ones)
        final List<SalonAttribute> existingImages =
            state.activeGalleryAttributes;
        final List<PlatformFile> pendingImages = state.pendingGalleryImages;

        final bool hasAnyImages =
            existingImages.isNotEmpty || pendingImages.isNotEmpty;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Header row
              Text(
                LocaleKeys.uploadSiteImages.tr(),
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 16),

              // Upload Area (Premium Look)
              GestureDetector(
                onTap: () => _pickImages(context),
                child: Skeleton.shade(
                  child: DottedBorder(
                    options: RoundedRectDottedBorderOptions(
                      radius: const Radius.circular(8),
                      strokeWidth: 1.5,
                      color: appColors.outline,
                      dashPattern: <double>[8, 8],
                    ),
                    child: Container(
                      width: double.infinity,
                      height: 140,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: appColors.surfaceContainer,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Skeleton.leaf(
                            child: Container(
                              width: 30,
                              height: 30,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: appColors.surface,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: SvgPicture.asset(
                                AppStrings.uploadIcon,
                                colorFilter: ColorFilter.mode(
                                  appColors.onSurface,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            LocaleKeys.chooseOrDragImage.tr(),
                            style: textTheme.bodyLarge?.copyWith(
                              color: appColors.onSurface.withValues(alpha: 0.6),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            LocaleKeys.maxUploadSize.tr(),
                            style: textTheme.bodySmall?.copyWith(
                              color: appColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Gallery Content
              if (hasAnyImages)
                Column(
                  children: <Widget>[
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 120,
                      child: Row(
                        children: <Widget>[
                          if (existingImages.length + pendingImages.length >=
                              2) ...<Widget>[
                            _buildOrderCard(
                              context,
                              existingImages: existingImages,
                              pendingImages: pendingImages,
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              itemCount:
                                  existingImages.length + pendingImages.length,
                              separatorBuilder:
                                  (BuildContext context, int index) =>
                                      const SizedBox(width: 12),
                              itemBuilder: (BuildContext context, int index) {
                                // Show existing images first
                                if (index < existingImages.length) {
                                  final SalonAttribute attr =
                                      existingImages[index];
                                  return _buildImageTile(
                                    context,
                                    imageUrl: attr.attributeValue,
                                    onRemove: attr.id != null
                                        ? () => context
                                              .read<AppearanceCubit>()
                                              .removeExistingGalleryImage(
                                                attr.id!,
                                              )
                                        : null,
                                  );
                                }

                                // Then show pending images
                                final int pendingIndex =
                                    index - existingImages.length;
                                return _buildImageTile(
                                  context,
                                  file: pendingImages[pendingIndex],
                                  onRemove: () => context
                                      .read<AppearanceCubit>()
                                      .removePendingGalleryImage(pendingIndex),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildImageTile(
    BuildContext context, {
    String? imageUrl,
    PlatformFile? file,
    VoidCallback? onRemove,
  }) {
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;
    ImageProvider? imageProvider;

    if (file != null) {
      if (kIsWeb && file.bytes != null) {
        imageProvider = MemoryImage(file.bytes!);
      } else if (file.path != null) {
        imageProvider = FileImage(File(file.path!));
      }
    } else if (imageUrl != null && imageUrl.isNotEmpty) {
      imageProvider = CachedNetworkImageProvider(imageUrl);
    }

    return Container(
      width: 110,
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: appColors.outline, width: 1),
      ),
      child: Skeleton.replace(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              if (imageProvider != null)
                Image(image: imageProvider, fit: BoxFit.cover)
              else
                Container(
                  color: appColors.outline,
                  child: Icon(Icons.image, color: appColors.onSurfaceTertiary),
                ),

              // Delete icon at top-end
              if (onRemove != null)
                PositionedDirectional(
                  top: 4,
                  end: 4,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: appColors.successIndicatorContainer,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: appColors.onSurface),
                      ),
                      child: const Icon(Icons.close, size: 16),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context, {
    required List<SalonAttribute> existingImages,
    required List<PlatformFile> pendingImages,
  }) {
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;

    return GestureDetector(
      onTap: () => AppearanceImageOrderSheet.show(
        context,
        existingImages: existingImages,
        pendingImages: pendingImages,
      ),
      child: Container(
        height: 120,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: appColors.primaryVariant, width: 1),
          color: appColors.surfaceContainer,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SvgPicture.asset(
              AppStrings.orderIcon,
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(
                context.textTheme.bodyLarge?.color ?? appColors.onSurface,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              LocaleKeys.gallery_order.tr(),
              style: context.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImages(BuildContext context) async {
    final Either<String, FilePickerResult?> result =
        await DeviceHelper.pickImage(allowMultiple: true);

    result.fold(
      (String error) => CustomSnackBar.error(context, message: error),
      (FilePickerResult? pickerResult) async {
        if (pickerResult != null && pickerResult.files.isNotEmpty) {
          final List<PlatformFile> compressedFiles = await Future.wait(
            pickerResult.files.map((PlatformFile file) async {
              final PlatformFile? compressed =
                  await getIt<ImageCompressionService>().compressImage(
                    platformFile: file,
                    quality: 70,
                  );
              return compressed ?? file;
            }),
          );

          if (context.mounted) {
            context.read<AppearanceCubit>().addGalleryImages(compressedFiles);
          }
        }
      },
    );
  }
}
