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
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/appearance/cubit/appearance_cubit.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:salon_template/modules/appearance/model/salon_attribute.dart';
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
                    options: const RoundedRectDottedBorderOptions(
                      radius: Radius.circular(8),
                      strokeWidth: 1.5,
                      color: kBlueColor,
                      dashPattern: <double>[8, 8],
                    ),
                    child: Container(
                      width: double.infinity,
                      height: 140,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: kInputBackgroundColor,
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
                                color: kWhiteColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: SvgPicture.asset(AppStrings.uploadIcon),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            LocaleKeys.chooseOrDragImage.tr(),
                            style: textTheme.bodyLarge?.copyWith(
                              color: kBlackColor.withValues(alpha: 0.6),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            LocaleKeys.maxUploadSize.tr(),
                            style: textTheme.bodySmall?.copyWith(
                              color: kGrayColor,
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
                      child: LayoutBuilder(
                        builder:
                            (BuildContext context, BoxConstraints constraints) {
                              final int totalItems =
                                  existingImages.length + pendingImages.length;
                              final double estimatedWidth =
                                  totalItems *
                                  122.0; // 110 width + 12 separator
                              final bool shouldCenter =
                                  estimatedWidth < constraints.maxWidth;

                              if (shouldCenter) {
                                return Center(
                                  child: Wrap(
                                    spacing: 12,
                                    alignment: WrapAlignment.center,
                                    children: _buildGalleryItems(
                                      context,
                                      existingImages: existingImages,
                                      pendingImages: pendingImages,
                                    ),
                                  ),
                                );
                              }

                              return ListView.separated(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                itemCount: totalItems,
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
                                        .removePendingGalleryImage(
                                          pendingIndex,
                                        ),
                                  );
                                },
                              );
                            },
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

  List<Widget> _buildGalleryItems(
    BuildContext context, {
    required List<SalonAttribute> existingImages,
    required List<PlatformFile> pendingImages,
  }) {
    final List<Widget> items = <Widget>[];

    // Add existing images
    for (final SalonAttribute attr in existingImages) {
      items.add(
        _buildImageTile(
          context,
          imageUrl: attr.attributeValue,
          onRemove: attr.id != null
              ? () => context
                    .read<AppearanceCubit>()
                    .removeExistingGalleryImage(attr.id!)
              : null,
        ),
      );
    }

    // Add pending images
    for (int i = 0; i < pendingImages.length; i++) {
      items.add(
        _buildImageTile(
          context,
          file: pendingImages[i],
          onRemove: () =>
              context.read<AppearanceCubit>().removePendingGalleryImage(i),
        ),
      );
    }

    return items;
  }

  Widget _buildImageTile(
    BuildContext context, {
    String? imageUrl,
    PlatformFile? file,
    VoidCallback? onRemove,
  }) {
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
        border: Border.all(color: kWhiteColor200, width: 1),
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
                  color: kWhiteColor200,
                  child: const Icon(Icons.image, color: kBlackColor800),
                ),

              // Delete overlay (always show for removable items)
              if (onRemove != null)
                Positioned.fill(
                  child: Container(color: kWhiteColor.withValues(alpha: 0.5)),
                ),

              if (onRemove != null)
                Align(
                  alignment: Alignment.center,
                  child: Skeleton.leaf(
                    child: GestureDetector(
                      onTap: onRemove,
                      child: SvgPicture.asset(AppStrings.deleteIcon),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImages(BuildContext context) async {
    final Either<String, FilePickerResult?> result =
        await DeviceHelper.pickImage(allowMultiple: true);

    result.fold(
      (String error) => CustomSnackBar.error(context, message: error),
      (FilePickerResult? pickerResult) {
        if (pickerResult != null && pickerResult.files.isNotEmpty) {
          context.read<AppearanceCubit>().addGalleryImages(pickerResult.files);
        }
      },
    );
  }
}
