import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/core/services/google_places_service.dart';
import 'package:salon_template/core/utils/google_place_url_utils.dart';
import 'package:salon_template/core/utils/image_color_extractor.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/appearance_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:salon_template/modules/appearance/model/salon_attribute.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/global.dart';

part 'appearance_state.dart';

class AppearanceCubit extends Cubit<AppearanceState> {
  AppearanceCubit(this._repository) : super(const AppearanceState());

  final AppearanceRepository _repository;

  Future<void> init() async {
    emit(
      state.copyWith(
        requestStatus: RequestStatus.loading,
        clearErrorMessage: true,
      ),
    );

    try {
      final Either<ApiException, AppearanceSettings> result = await _repository
          .getAppearanceSettings();

      result.fold(
        (ApiException error) {
          emit(
            state.copyWith(
              requestStatus: RequestStatus.failure,
              errorMessage: error.message,
            ),
          );
        },
        (AppearanceSettings settings) {
          // Detect which color source matches the saved theme color
          // We do this BEFORE extraction so the user sees their saved color immediately
          const Color defaultPickerColor = Color(0xFF6E8381);
          final Color themeColor = settings.themeColor ?? defaultPickerColor;

          // Initially, if we have a saved color but no suggestions yet,
          // it must be coming from the picker source (default).
          final ColorSource initialSource = ColorSource.picker;

          emit(
            state.copyWith(
              settings: settings,
              originalSettings: settings,
              requestStatus: RequestStatus.success,
              clearErrorMessage: true,
              pickerColor: themeColor,
              selectedColorSource: initialSource,
              suggestedColors: const <Color>[],
            ),
          );

          // Extract dominant colors in the background after showing data
          if (settings.logoUrl != null && settings.logoUrl!.isNotEmpty) {
            _extractColorsFromProvider(
              NetworkImage(settings.logoUrl!),
              checkForSourceMatch: true,
            );
          }
        },
      );
    } catch (e, s) {
      logger.e('Error loading appearance settings', error: e, stackTrace: s);
      emit(
        state.copyWith(
          requestStatus: RequestStatus.failure,
          errorMessage: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  Future<void> _extractColorsFromProvider(
    ImageProvider provider, {
    bool checkForSourceMatch = false,
  }) async {
    emit(state.copyWith(isExtractingColors: true));

    final List<Color> dominantColors =
        await ImageColorExtractor.getDominantColors(provider, maxColors: 2);

    if (checkForSourceMatch) {
      // We have suggestions now, but the user wants to stay on the picker circle
      // if it was initialized there from the backend.
      // So we just update the suggestions without changing the selection.
      emit(
        state.copyWith(
          suggestedColors: dominantColors,
          isExtractingColors: false,
        ),
      );
    } else {
      emit(
        state.copyWith(
          suggestedColors: dominantColors,
          isExtractingColors: false,
        ),
      );
    }
  }

  Future<void> updateLogoImage(PlatformFile? image) async {
    emit(state.copyWith(pendingLogoImage: image));

    if (image != null) {
      final ImageProvider imageProvider;
      if (kIsWeb && image.bytes != null) {
        imageProvider = MemoryImage(image.bytes!);
      } else if (image.path != null) {
        imageProvider = FileImage(File(image.path!));
      } else {
        return;
      }

      await _extractColorsFromProvider(
        imageProvider,
        checkForSourceMatch: false,
      );
    } else {
      emit(
        state.copyWith(
          suggestedColors: const <Color>[],
          isExtractingColors: false,
        ),
      );
    }
  }

  void clearPendingLogoImage() {
    emit(state.copyWith(clearPendingLogoImage: true));
  }

  /// Selects a color source (picker, suggested1, or suggested2)
  /// and updates the theme color accordingly.
  void selectColorSource(ColorSource source) {
    final Color color;
    switch (source) {
      case ColorSource.picker:
        color = state.pickerColor;
      case ColorSource.suggested1:
        if (state.suggestedColors.isEmpty) {
          return;
        }
        color = state.suggestedColors[0];
      case ColorSource.suggested2:
        if (state.suggestedColors.length < 2) {
          return;
        }
        color = state.suggestedColors[1];
    }

    emit(
      state.copyWith(
        selectedColorSource: source,
        settings: state.settings.copyWith(themeColor: color),
      ),
    );
  }

  /// Updates the picker color (from the color picker dialog)
  /// and sets the picker as the active source.
  void updatePickerColor(Color color) {
    emit(
      state.copyWith(
        pickerColor: color,
        selectedColorSource: ColorSource.picker,
        settings: state.settings.copyWith(themeColor: color),
      ),
    );
  }

  /// Resets the theme color to the default value (#6E8381)
  /// and selects the picker as the source.
  void resetToDefaultColor() {
    const Color defaultColor = Color(0xFF6E8381);
    emit(
      state.copyWith(
        pickerColor: defaultColor,
        selectedColorSource: ColorSource.picker,
        settings: state.settings.copyWith(themeColor: defaultColor),
      ),
    );
  }

  void updateThemeColor(Color? color) {
    emit(state.copyWith(settings: state.settings.copyWith(themeColor: color)));
  }

  void updateWelcomeText(String? text) {
    emit(state.copyWith(settings: state.settings.copyWith(welcomeText: text)));
  }

  void updateGooglePlaceUrl(String? url) {
    emit(
      state.copyWith(
        settings: state.settings.copyWith(
          googlePlaceId: url,
          clearGooglePlaceId: url == null,
        ),
      ),
    );
  }

  void clearPlaceValidation() {
    emit(
      state.copyWith(
        placeValidationStatus: PlaceValidationStatus.initial,
        clearPlaceError: true,
      ),
    );
  }

  Future<void> validateGooglePlaceUrl(String url) async {
    if (url.isEmpty) {
      emit(
        state.copyWith(
          placeValidationStatus: PlaceValidationStatus.invalid,
          placeError: LocaleKeys.place_id_empty.tr(),
        ),
      );
      return;
    }

    emit(state.copyWith(placeValidationStatus: PlaceValidationStatus.loading));

    try {
      final AppServices? appServices = GetIt.I.getSafe<AppServices>();
      final String? salonName = appServices?.salon?.name;
      final GooglePlacesService placesService = GooglePlacesService();

      // Universal parse
      final Map<String, String>? result = await GooglePlaceUrlUtils.parseUrl(
        url,
      );
      if (result == null) {
        emit(
          state.copyWith(
            placeValidationStatus: PlaceValidationStatus.invalid,
            placeError: LocaleKeys.invalid_google_maps_url.tr(),
          ),
        );
        return;
      }

      String? validPlaceId;
      String? placeName;
      bool found = false;

      // 1. Place ID (ChIJ...)
      if (result['type'] == 'place_id') {
        final Map<String, dynamic>? data = await placesService.getPlaceDetails(
          result['value']!,
        );
        if (data != null) {
          validPlaceId = data['id'];
          placeName = data['displayName']?['text'];
          found = true;
        } else {}
      }

      // 2. CID (try magic searchText, then fallback)
      if (!found && result['type'] == 'cid') {
        final Map<String, dynamic>? data = await placesService.searchPlace(
          result['value']!,
        );
        if (data != null) {
          validPlaceId = data['id'];
          placeName = data['displayName']?['text'];
          found = true;
        } else {}
      }

      // 3. Fallback: Name search
      if (!found) {
        final String? nameFallback = result['type'] == 'name'
            ? result['value']
            : GooglePlaceUrlUtils.extractName(url);
        if (nameFallback != null) {
          final Map<String, dynamic>? data = await placesService.searchPlace(
            nameFallback,
          );
          if (data != null) {
            validPlaceId = data['id'];
            placeName = data['displayName']?['text'];
            found = true;
          } else {}
        } else {}
      }

      if (!found) {
        emit(
          state.copyWith(
            placeValidationStatus: PlaceValidationStatus.invalid,
            placeError: LocaleKeys.could_not_fetch_place.tr(),
          ),
        );
        return;
      }

      // Validate name match if we have a salon name
      if (salonName != null && salonName.isNotEmpty && placeName != null) {
        final bool namesMatch = GooglePlaceUrlUtils.namesMatch(
          salonName,
          placeName,
        );
        if (!namesMatch) {
          emit(
            state.copyWith(
              placeValidationStatus: PlaceValidationStatus.invalid,
              placeError: LocaleKeys.place_name_mismatch.tr(
                namedArgs: <String, String>{
                  'salonName': salonName,
                  'placeName': placeName,
                },
              ),
            ),
          );
          return;
        }
      }

      // Convert Place ID to URL format for consistent comparison with originalSettings
      final String placeUrl = GooglePlaceUrlUtils.placeIdToUrl(validPlaceId!);

      emit(
        state.copyWith(
          placeValidationStatus: PlaceValidationStatus.valid,
          settings: state.settings.copyWith(googlePlaceId: placeUrl),
          validatedPlaceName: placeName,
          clearPlaceError: true,
        ),
      );
    } catch (e, s) {
      logger.e('Error validating place URL', error: e, stackTrace: s);
      emit(
        state.copyWith(
          placeValidationStatus: PlaceValidationStatus.error,
          placeError: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  void addGalleryImages(List<PlatformFile> images) {
    final List<PlatformFile> updatedList = List<PlatformFile>.from(
      state.pendingGalleryImages,
    )..addAll(images);
    emit(state.copyWith(pendingGalleryImages: updatedList));
  }

  void removePendingGalleryImage(int index) {
    if (index >= 0 && index < state.pendingGalleryImages.length) {
      final List<PlatformFile> updatedList = List<PlatformFile>.from(
        state.pendingGalleryImages,
      )..removeAt(index);
      emit(state.copyWith(pendingGalleryImages: updatedList));
    }
  }

  void removeExistingGalleryImage(String attributeId) {
    final List<String> updatedRemovedIds = List<String>.from(
      state.removedGalleryIds,
    )..add(attributeId);
    emit(state.copyWith(removedGalleryIds: updatedRemovedIds));
  }

  void restoreGalleryImage(String attributeId) {
    final List<String> updatedRemovedIds = List<String>.from(
      state.removedGalleryIds,
    )..remove(attributeId);
    emit(state.copyWith(removedGalleryIds: updatedRemovedIds));
  }

  void reorderGalleryImages({
    required List<SalonAttribute> reorderedExisting,
    required List<PlatformFile> reorderedPending,
  }) {
    if (reorderedExisting.length != state.settings.galleryAttributes.length) {
      return;
    }
    if (reorderedPending.length != state.pendingGalleryImages.length) {
      return;
    }
    emit(
      state.copyWith(
        settings: state.settings.copyWith(galleryAttributes: reorderedExisting),
        pendingGalleryImages: reorderedPending,
        removedGalleryIds: <String>[],
      ),
    );
  }

  Future<void> saveChanges() async {
    emit(state.copyWith(saveStatus: RequestStatus.loading));

    try {
      final List<SalonAttribute> attributesToKeep = <SalonAttribute>[];

      final String? welcomeText = state.settings.welcomeText;
      if (welcomeText != null && welcomeText.isNotEmpty) {
        attributesToKeep.add(
          SalonAttribute(
            attributeName: SalonAttribute.slugKey,
            attributeValue: welcomeText,
          ),
        );
      }

      final Color? themeColor = state.settings.themeColor;
      if (themeColor != null) {
        attributesToKeep.add(
          SalonAttribute(
            attributeName: SalonAttribute.primaryColorKey,
            attributeValue: SalonAttribute.colorToHex(themeColor),
          ),
        );
      }

      if (state.pendingLogoImage == null &&
          state.settings.logoAttribute != null) {
        attributesToKeep.add(state.settings.logoAttribute!);
      }

      for (final SalonAttribute galleryAttr
          in state.settings.galleryAttributes) {
        if (galleryAttr.id != null &&
            !state.removedGalleryIds.contains(galleryAttr.id)) {
          attributesToKeep.add(galleryAttr);
        }
      }

      // Add Google Place ID if exists.
      // State stores URL format for display/comparison; extract raw Place ID for backend.
      final String? googlePlaceValue = state.settings.googlePlaceId;
      if (googlePlaceValue != null && googlePlaceValue.isNotEmpty) {
        final String rawPlaceId = GooglePlaceUrlUtils.urlToPlaceId(
          googlePlaceValue,
        );
        attributesToKeep.add(
          SalonAttribute(
            attributeName: SalonAttribute.googlePlaceIdKey,
            attributeValue: rawPlaceId,
          ),
        );
      }

      final Either<ApiException, AppearanceSettings> putResult =
          await _repository.replaceAppearanceSettings(
            attributes: attributesToKeep,
          );

      final AppearanceSettings? putSettings = putResult.fold((
        ApiException error,
      ) {
        emit(
          state.copyWith(
            saveStatus: RequestStatus.failure,
            errorMessage: error.message,
          ),
        );
        return null;
      }, (AppearanceSettings settings) => settings);

      if (putSettings == null) {
        return;
      }

      AppearanceSettings finalSettings = putSettings;

      if (state.pendingLogoImage != null ||
          state.pendingGalleryImages.isNotEmpty) {
        final Either<ApiException, List<SalonAttribute>> uploadResult =
            await _repository.uploadAttributeImages(
              logo: state.pendingLogoImage,
              galleryImages: state.pendingGalleryImages.isNotEmpty
                  ? state.pendingGalleryImages
                  : null,
            );
        String? uploadErrorMessage;
        final bool uploadSuccess = uploadResult.fold(
          (ApiException error) {
            logger.w('Image upload failed but text saved: ${error.message}');
            uploadErrorMessage = error.message;
            return false;
          },
          (List<SalonAttribute> newAttributes) {
            final SalonAttribute? newLogo = newAttributes.logo;
            final List<SalonAttribute> newGallery = newAttributes.gallery;

            finalSettings = finalSettings.copyWith(
              logoAttribute: newLogo ?? finalSettings.logoAttribute,
              galleryAttributes: <SalonAttribute>[
                ...finalSettings.galleryAttributes,
                ...newGallery,
              ],
            );
            return true;
          },
        );

        if (!uploadSuccess) {
          await init();
          emit(
            state.copyWith(
              saveStatus: RequestStatus.failure,
              errorMessage:
                  uploadErrorMessage ?? LocaleKeys.error_happened.tr(),
            ),
          );
          return;
        }
      }

      emit(
        state.copyWith(
          settings: finalSettings,
          originalSettings: finalSettings,
          saveStatus: RequestStatus.success,
          clearPendingLogoImage: true,
          pendingGalleryImages: <PlatformFile>[],
          removedGalleryIds: <String>[],
        ),
      );
    } catch (e, s) {
      logger.e('Error saving appearance settings', error: e, stackTrace: s);
      emit(
        state.copyWith(
          saveStatus: RequestStatus.failure,
          errorMessage: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }
}
