import 'package:dartz/dartz.dart';
import 'package:dynamic_page/dynamic_page.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class LocalHelpCenterDataSource {
  Future<bool> cacheHelpCenterWidgets(List<WidgetData> widgets, String? query) async {
    try {
      final String boxName = _getBoxName(query);
      final Box<dynamic> widgetBox = await Hive.openBox<dynamic>(boxName);
      
      // Clear existing data and store new widgets
      await widgetBox.clear();
      for (int i = 0; i < widgets.length; i++) {
        await widgetBox.put(i, widgets[i]);
      }
      
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Either<ApiException, List<WidgetData>>> getCachedHelpCenterWidgets(
    String? query,
  ) async {
    try {
      final String boxName = _getBoxName(query);
      final Box<dynamic> widgetBox = await Hive.openBox<dynamic>(boxName);
      
      if (widgetBox.isEmpty) {
        return Left<ApiException, List<WidgetData>>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: 'local_cache',
          ),
        );
      }

      // Retrieve all cached widgets and reconstruct their proper types
      final List<WidgetData> cachedWidgets = widgetBox.values
          .whereType<WidgetData>()
          .toList();
      
      final List<WidgetData> reconstructedWidgets = 
          DynamicWidgetHelper.fromCachedWidgetList(cachedWidgets);
      
      return Right<ApiException, List<WidgetData>>(reconstructedWidgets);
    } catch (e) {
      return Left<ApiException, List<WidgetData>>(
        UnknownException(
          message: e.toString(),
          url: 'local_cache',
        ),
      );
    }
  }

  String _getBoxName(String? query) => query != null
        ? '${AppStrings.helpCenterBoxName}_$query'
        : AppStrings.helpCenterBoxName;
}
