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
          // googlePlaceId is already converted to URL format in
          // AppearanceSettings.fromAttributes()
          emit(
            state.copyWith(
              settings: settings,
              originalSettings: settings,
              requestStatus: RequestStatus.success,
              clearErrorMessage: true,
            ),
          );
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

      final Color extractedColor =
          await ImageColorExtractor.extractPrimaryColor(
            imageProvider,
            fallbackColor: const Color(0xFF6E8381),
          );

      updateThemeColor(extractedColor);
    }
  }

  void clearPendingLogoImage() {
    emit(state.copyWith(clearPendingLogoImage: true));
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

  void removeExistingGalleryImage(int attributeId) {
    final List<int> updatedRemovedIds = List<int>.from(state.removedGalleryIds)
      ..add(attributeId);
    emit(state.copyWith(removedGalleryIds: updatedRemovedIds));
  }

  void restoreGalleryImage(int attributeId) {
    final List<int> updatedRemovedIds = List<int>.from(state.removedGalleryIds)
      ..remove(attributeId);
    emit(state.copyWith(removedGalleryIds: updatedRemovedIds));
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

      if (putSettings == null) return;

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

        final bool uploadSuccess = uploadResult.fold(
          (ApiException error) {
            logger.w('Image upload failed but text saved: ${error.message}');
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
              errorMessage: LocaleKeys.error_happened.tr(),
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
          removedGalleryIds: <int>[],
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
