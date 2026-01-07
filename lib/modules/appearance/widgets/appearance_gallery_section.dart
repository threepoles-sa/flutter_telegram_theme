import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/appearance/cubit/appearance_cubit.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:salon_template/widgets/indicator_button.dart';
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
          previous.galleryImages != current.galleryImages,
      builder: (BuildContext context, AppearanceState state) {
        final List<String> displayImages = settings.galleryImages;
        final List<PlatformFile> pickedImages = state.galleryImages;

        final bool hasAnyImages =
            displayImages.isNotEmpty || pickedImages.isNotEmpty;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Header row
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      LocaleKeys.gallery.tr(),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 90,
                    child: IndicatorButton(
                      onPressed: () => _pickImages(context),
                      isLoading: false,
                      text: LocaleKeys.add.tr(),
                      height: 40,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Gallery Content
              if (hasAnyImages)
                SizedBox(
                  height: 120,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: (displayImages.length + pickedImages.length),
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (BuildContext context, int index) {
                      if (index < displayImages.length) {
                        return _buildImageTile(
                          context,
                          imageUrl: displayImages[index],
                        );
                      }
                      final int pickedIndex = index - displayImages.length;
                      return _buildImageTile(
                        context,
                        file: pickedImages[pickedIndex],
                        onRemove: () => context
                            .read<AppearanceCubit>()
                            .removeGalleryImage(pickedIndex),
                      );
                    },
                  ),
                )
              else
                // Redesigned Empty State (Premium Look)
                GestureDetector(
                  onTap: () => _pickImages(context),
                  child: Container(
                    width: double.infinity,
                    height: 140,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: kWhiteColor,
                      border: Border.all(color: kWhiteColor200, width: 1.5),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: kPrimaryColor.withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.add_photo_alternate_rounded,
                              size: 36,
                              color: kPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            LocaleKeys.no_images_added.tr(),
                            style: textTheme.bodyLarge?.copyWith(
                              color: kBlackColor.withValues(alpha: 0.6),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            LocaleKeys.tap_to_add_images.tr(),
                            style: textTheme.bodySmall?.copyWith(
                              color: kGrayColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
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

              if (onRemove != null)
                Positioned(
                  top: 6,
                  right: 6,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 14,
                        color: kRedColor,
                      ),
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
          context.read<AppearanceCubit>().addGalleryImages(
                pickerResult.files,
              );
        }
      },
    );
  }
}
