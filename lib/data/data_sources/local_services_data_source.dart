import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class LocalServicesDataSource {
  LocalServicesDataSource();

  Future<bool> cacheServices(List<Service> services) async {
    try {
      final Box<Service> servicesBox =
          await Hive.openBox<Service>(AppStrings.servicesBoxName);
      await servicesBox
          .putAll(<dynamic, Service>{for (Service v in services) v.id: v});
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Either<ApiException, List<Service>>> getCachedServices() async {
    try {
      final Box<Service> servicesBox =
          await Hive.openBox<Service>(AppStrings.servicesBoxName);
      final List<Service> servicesData = servicesBox.values
          .whereType<Service>()
          .map((Service element) => element)
          .toList();

      if (servicesData.isEmpty) {
        return Left<ApiException, List<Service>>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: 'local_cache',
          ),
        );
      }
      return Right<ApiException, List<Service>>(servicesData);
    } catch (e) {
      return Left<ApiException, List<Service>>(
        UnknownException(
          message: e.toString(),
          url: 'local_cache',
        ),
      );
    }
  }

  Future<bool> cacheServicesPackages(
    List<ServicesPackage> servicesPackages,
  ) async {
    try {
      final Box<ServicesPackage> servicesPackagesBox =
          await Hive.openBox<ServicesPackage>(
        AppStrings.servicesPackagesBoxName,
      );

      await servicesPackagesBox.putAll(<dynamic, ServicesPackage>{
        for (ServicesPackage v in servicesPackages) v.id: v,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Either<ApiException, List<ServicesPackage>>>
      getCachedServicesPackages() async {
    try {
      final Box<ServicesPackage> servicesPackagesBox =
          await Hive.openBox<ServicesPackage>(
        AppStrings.servicesPackagesBoxName,
      );
      final List<ServicesPackage> servicesPackagesData = servicesPackagesBox
          .values
          .whereType<ServicesPackage>()
          .map((ServicesPackage element) => element)
          .toList();

      if (servicesPackagesData.isEmpty) {
        return Left<ApiException, List<ServicesPackage>>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: 'local_cache',
          ),
        );
      }
      return Right<ApiException, List<ServicesPackage>>(servicesPackagesData);
    } catch (e) {
      return Left<ApiException, List<ServicesPackage>>(
        UnknownException(
          message: e.toString(),
          url: 'local_cache',
        ),
      );
    }
  }
}
