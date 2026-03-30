import 'package:dartz/dartz.dart';
import 'package:dynamic_page/dynamic_page.dart';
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
  }) : _localDataSource = localDataSource,
       _remoteDataSource = remoteDataSource;

  Future<Either<ApiException, List<WidgetData>>> fetchHelpCenterItems(
    String? query,
  ) async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();

      if (isConnected) {
        return await _fetchOnlineData(query);
      } else {
        return await _fetchOfflineData(query);
      }
    } catch (e) {
      return Left(UnknownException(message: e.toString()));
    }
  }

  Future<Either<ApiException, List<WidgetData>>> _fetchOnlineData(
    String? query,
  ) async {
    final Either<ApiException, List<WidgetData>> result =
        await _remoteDataSource.getHelpCenterWidgets(query);

    return result.fold(
      (ApiException error) {
        if (error is NoInternetConnection || error is TimeoutException) {
          return _fetchOfflineData(query);
        }
        return Left<ApiException, List<WidgetData>>(error);
      },
      (List<WidgetData> widgets) async {
        await _localDataSource.cacheHelpCenterWidgets(widgets, query);
        return Right<ApiException, List<WidgetData>>(widgets);
      },
    );
  }

  Future<Either<ApiException, List<WidgetData>>> _fetchOfflineData(
    String? query,
  ) => _localDataSource.getCachedHelpCenterWidgets(query);
}
