import 'dart:ui';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/repositories/appearance_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/global.dart';

part 'appearance_state.dart';

class AppearanceCubit extends Cubit<AppearanceState> {
  AppearanceCubit(this._repository) : super(const AppearanceState());

  final AppearanceRepository _repository;

  /// Initialize by loading appearance settings from backend
  Future<void> init() async {
    emit(state.copyWith(
      requestStatus: RequestStatus.loading,
      clearErrorMessage: true,
    ));

    try {
      final Either<ApiException, AppearanceSettings> result =
          await _repository.getAppearanceSettings();

      result.fold(
        (ApiException error) {
          emit(state.copyWith(
            requestStatus: RequestStatus.failure,
            errorMessage: error.message,
          ));
        },
        (AppearanceSettings settings) {
          emit(state.copyWith(
            settings: settings,
            requestStatus: RequestStatus.success,
            clearErrorMessage: true,
          ));
        },
      );
    } catch (e, s) {
      logger.e('Error loading appearance settings', error: e, stackTrace: s);
      emit(state.copyWith(
        requestStatus: RequestStatus.failure,
        errorMessage: LocaleKeys.error_happened.tr(),
      ));
    }
  }

  /// Update logo image
  void updateLogoImage(PlatformFile? image) {
    emit(state.copyWith(logoImage: image));
  }

  /// Update theme color
  void updateThemeColor(Color? color) {
    emit(state.copyWith(
      settings: state.settings.copyWith(themeColor: color),
    ));
  }

  /// Update welcome text
  void updateWelcomeText(String? text) {
    emit(state.copyWith(
      settings: state.settings.copyWith(welcomeText: text),
    ));
  }

  /// Add images to gallery
  void addGalleryImages(List<PlatformFile> images) {
    final List<PlatformFile> updatedList =
        List<PlatformFile>.from(state.galleryImages)..addAll(images);
    emit(state.copyWith(galleryImages: updatedList));
  }

  /// Remove image from gallery
  void removeGalleryImage(int index) {
    if (index >= 0 && index < state.galleryImages.length) {
      final List<PlatformFile> updatedList = List<PlatformFile>.from(state.galleryImages)
        ..removeAt(index);
      emit(state.copyWith(galleryImages: updatedList));
    }
  }

  /// Save changes to backend
  Future<void> saveChanges() async {
    emit(state.copyWith(saveStatus: RequestStatus.loading));

    try {
      final Either<ApiException, AppearanceSettings> result =
          await _repository.updateAppearanceSettings(
        logo: state.logoImage,
        themeColor: state.settings.themeColor,
        welcomeText: state.settings.welcomeText,
        galleryImages: state.galleryImages,
      );

      result.fold(
        (ApiException error) {
          emit(state.copyWith(
            saveStatus: RequestStatus.failure,
            errorMessage: error.message,
          ));
        },
        (AppearanceSettings settings) {
          emit(state.copyWith(
            settings: settings,
            saveStatus: RequestStatus.success,
            clearLogoImage: true,
            galleryImages: <PlatformFile>[],
          ));
        },
      );
    } catch (e, s) {
      logger.e('Error saving appearance settings', error: e, stackTrace: s);
      emit(state.copyWith(
        saveStatus: RequestStatus.failure,
        errorMessage: LocaleKeys.error_happened.tr(),
      ));
    }
  }
}
