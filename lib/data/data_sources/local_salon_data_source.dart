import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class LocalSalonDataSource {
  Future<Either<ApiException, SalonSettings>> getCachedSalonSettings() async {
    try {
      final Box<SalonSettings> salonSettingsBox =
          await Hive.openBox<SalonSettings>(AppStrings.salonSettingsBoxName);

      final SalonSettings? cachedSalonSettings =
          salonSettingsBox.get(AppStrings.currentSalonSettingsKey);

      if (cachedSalonSettings != null) {
        return Right<ApiException, SalonSettings>(cachedSalonSettings);
      } else {
        return Left<ApiException, SalonSettings>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: Endpoints.settings,
          ),
        );
      }
    } catch (error) {
      return Left<ApiException, SalonSettings>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.settings,
        ),
      );
    }
  }

  Future<bool> cacheSalonSettings(SalonSettings salonSettings) async {
    try {
      final Box<SalonSettings> salonSettingsBox =
          await Hive.openBox<SalonSettings>(AppStrings.salonSettingsBoxName);

      await salonSettingsBox.put(
        AppStrings.currentSalonSettingsKey,
        salonSettings,
      );

      return true;
    } catch (error) {
      return false;
    }
  }


  Future<bool> clearCachedSalonSettings() async {
    try {
      final Box<SalonSettings> salonSettingsBox =
          await Hive.openBox<SalonSettings>(AppStrings.salonSettingsBoxName);

      await salonSettingsBox.delete(AppStrings.currentSalonSettingsKey);
      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, List<WeekDay>>>
      getCachedWorkingHours() async {
    try {
      final Box<WeekDay> workingHoursBox =
          await Hive.openBox<WeekDay>(AppStrings.workingHoursBoxName);

      final List<WeekDay> cachedWorkingHours = workingHoursBox.values
          .whereType<WeekDay>()
          .map((WeekDay element) => element)
          .toList();
      return Right<ApiException, List<WeekDay>>(cachedWorkingHours);
    } catch (error) {
      return Left<ApiException, List<WeekDay>>(
        UnknownException(
          message: error.toString(),
          url: 'local_cache',
        ),
      );
    }
  }

  Future<bool> cacheWorkingHours(List<WeekDay> workingHours) async {
    try {
      final Box<WeekDay> workingHoursBox =
          await Hive.openBox<WeekDay>(AppStrings.workingHoursBoxName);
      await workingHoursBox.clear();
      await workingHoursBox.addAll(workingHours);
      return true;
    } catch (error) {
      return false;
    }
  }
}
