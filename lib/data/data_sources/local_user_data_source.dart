import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class LocalUserDataSource {
  Future<Either<ApiException, Map<String, dynamic>>> getCachedUserData() async {
    try {
      final Box<User> userBox =
          await Hive.openBox<User>(AppStrings.userBoxName);
      final Box<Salon> salonBox =
          await Hive.openBox<Salon>(AppStrings.salonBoxName);

      final User? cachedUser = userBox.get(AppStrings.currentUserKey);
      final Salon? cachedSalon = salonBox.get(AppStrings.currentSalonKey);

      if (cachedUser != null && cachedSalon != null) {
        return Right<ApiException, Map<String, dynamic>>(<String, dynamic>{
          'user': cachedUser,
          'salon': cachedSalon,
        });
      } else {
        return Left<ApiException, Map<String, dynamic>>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: Endpoints.users,
          ),
        );
      }
    } catch (error) {
      return Left<ApiException, Map<String, dynamic>>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.users,
        ),
      );
    }
  }

  Future<bool> cacheUserData({
    required User user,
    required Salon salon,
  }) async {
    try {
      final Box<User> userBox =
          await Hive.openBox<User>(AppStrings.userBoxName);
      final Box<Salon> salonBox =
          await Hive.openBox<Salon>(AppStrings.salonBoxName);

      await Future.wait(<Future<void>>[
        userBox.put(AppStrings.currentUserKey, user),
        salonBox.put(AppStrings.currentSalonKey, salon),
      ]);

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<void> clearCachedUserData() async {
    try {
      final Box<User> userBox =
          await Hive.openBox<User>(AppStrings.userBoxName);
      final Box<Salon> salonBox =
          await Hive.openBox<Salon>(AppStrings.salonBoxName);

      await Future.wait(<Future<void>>[
        userBox.delete(AppStrings.currentUserKey),
        salonBox.delete(AppStrings.currentSalonKey),
      ]);
    } catch (_) {}
  }
}
