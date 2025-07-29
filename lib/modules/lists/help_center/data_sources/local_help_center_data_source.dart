import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class LocalHelpCenterDataSource {
  Future<bool> cacheHelpCenterJson(List<Map<String, dynamic>> jsonData, String? query) async {
    try {
      final String boxName = query != null
          ? '${AppStrings.helpCenterBoxName}_$query'
          : AppStrings.helpCenterBoxName;
      
      final Box<List<dynamic>> jsonBox = await Hive.openBox<List<dynamic>>(boxName);
      await jsonBox.put('help_center_json', jsonData);
      
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Either<ApiException, List<Map<String, dynamic>>>> getCachedHelpCenterJson(
    String? query,
  ) async {
    try {
      final String boxName = query != null
          ? '${AppStrings.helpCenterBoxName}_$query'
          : AppStrings.helpCenterBoxName;
      
      final Box<List<dynamic>> jsonBox = await Hive.openBox<List<dynamic>>(boxName);
      
      if (!jsonBox.isOpen) {
        return Left<ApiException, List<Map<String, dynamic>>>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: 'local_cache',
          ),
        );
      }

      final List<dynamic>? cachedData = jsonBox.get('help_center_json');
      
      if (cachedData == null || cachedData.isEmpty) {
        return Left<ApiException, List<Map<String, dynamic>>>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: 'local_cache',
          ),
        );
      }
      
      final List<Map<String, dynamic>> jsonList = cachedData
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      
      return Right<ApiException, List<Map<String, dynamic>>>(jsonList);
    } catch (e) {
      return Left<ApiException, List<Map<String, dynamic>>>(
        UnknownException(
          message: e.toString(),
          url: 'local_cache',
        ),
      );
    }
  }
}
