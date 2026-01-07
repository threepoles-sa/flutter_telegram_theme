import 'dart:ui';

import 'package:dartz/dartz.dart';
import 'package:file_picker/file_picker.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class AppearanceRepository {
  AppearanceRepository();

  /// Get appearance settings from backend.
  /// Returns dummy data since backend is not ready yet.
  Future<Either<ApiException, AppearanceSettings>>
  getAppearanceSettings() async {
    // Simulate network delay
    await Future<void>.delayed(const Duration(milliseconds: 800));

    // Return dummy data
    return const Right<ApiException, AppearanceSettings>(
      AppearanceSettings(
        logoUrl: null,
        themeColor: kPrimaryColor, // Teal
        welcomeText: 'Welcome to our salon!',
        galleryImages: <String>[],
      ),
    );
  }

  /// Update appearance settings on backend.
  /// Currently a stub since backend is not ready.
  Future<Either<ApiException, AppearanceSettings>> updateAppearanceSettings({
    PlatformFile? logo,
    Color? themeColor,
    String? welcomeText,
    List<PlatformFile>? galleryImages,
  }) async {
    // Simulate network delay
    await Future<void>.delayed(const Duration(milliseconds: 1000));

    // TODO: Implement actual API call when backend is ready
    return Right<ApiException, AppearanceSettings>(
      AppearanceSettings(
        logoUrl: null,
        themeColor: themeColor,
        welcomeText: welcomeText,
        galleryImages: <String>[],
      ),
    );
  }
}
