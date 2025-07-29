import 'package:dartz/dartz.dart';
import 'package:dynamic_page/dynamic_page.dart';
import 'package:salon_template/data/repositories/error_handler/faliures.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:salon_template/modules/lists/help_center/data_sources/local_help_center_data_source.dart';
import 'package:salon_template/modules/lists/help_center/data_sources/remote_help_center_data_source.dart';
import 'package:three_poles_core_app/data.dart';

class HelpCenterRepository {
  final LocalHelpCenterDataSource _localDataSource;
  final RemoteHelpCenterDataSource _remoteDataSource;

  HelpCenterRepository({
    required LocalHelpCenterDataSource localDataSource,
    required RemoteHelpCenterDataSource remoteDataSource,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource;

  Future<Either<ApiException, List<WidgetData>>> fetchHelpCenterItems(
      String? query) async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();

      if (!isConnected) {
        // Get cached JSON data
        final Either<ApiException, List<Map<String, dynamic>>> cachedJsonResult = 
            await _localDataSource.getCachedHelpCenterJson(query);
        
        return cachedJsonResult.fold(
          (ApiException error) => Left<ApiException, List<WidgetData>>(error),
          (List<Map<String, dynamic>> jsonList) {
            try {
              // Convert JSON to WidgetData using DynamicWidgetHelper
              final List<WidgetData> widgets = jsonList
                  .map((Map<String, dynamic> json) => DynamicWidgetHelper.fromMap(json))
                  .toList();
              
              return Right<ApiException, List<WidgetData>>(widgets);
            } catch (e) {
              return Left<ApiException, List<WidgetData>>(
                UnknownException(message: 'Error converting cached data: $e'),
              );
            }
          },
        );
      }
      
      // Get JSON data from remote
      final Either<ApiException, List<Map<String, dynamic>>> remoteJsonResult =
          await _remoteDataSource.getHelpCenterJson(query);
      
      return remoteJsonResult.fold(
        (ApiException error) => Left<ApiException, List<WidgetData>>(error),
        (List<Map<String, dynamic>> jsonList) {
          try {
            // Convert JSON to WidgetData using DynamicWidgetHelper
            final List<WidgetData> widgets = jsonList
                .map((Map<String, dynamic> json) => DynamicWidgetHelper.fromMap(json))
                .toList();
            
            // Cache the JSON data (not the widgets)
            _localDataSource.cacheHelpCenterJson(jsonList, query);
            
            return Right<ApiException, List<WidgetData>>(widgets);
          } catch (e) {
            return Left<ApiException, List<WidgetData>>(
              UnknownException(message: 'Error converting remote data: $e'),
            );
          }
        },
      );
    } catch (e) {
      return Left(UnknownException(message: e.toString()));
    }
  }
}
