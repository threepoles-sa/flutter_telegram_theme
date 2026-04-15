import 'package:dartz/dartz.dart';
import 'package:dynamic_page/dynamic_page.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:salon_template/modules/terms_conditions/data_sources/local_terms_data_source.dart';
import 'package:salon_template/modules/terms_conditions/data_sources/remote_terms_data_source.dart';
import 'package:three_poles_core_app/data.dart';

class TermsRepository {
  final LocalTermsDataSource _localDataSource;
  final RemoteTermsDataSource _remoteDataSource;

  TermsRepository({
    required LocalTermsDataSource localDataSource,
    required RemoteTermsDataSource remoteDataSource,
  }) : _localDataSource = localDataSource,
       _remoteDataSource = remoteDataSource;

  Future<Either<ApiException, List<WidgetData>>>
  fetchTermsAndConditionsItems() async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();

      if (isConnected) {
        return await _fetchOnlineData();
      } else {
        return await _fetchOfflineData();
      }
    } catch (e) {
      return Left(UnknownException(message: e.toString()));
    }
  }

  Future<Either<ApiException, List<WidgetData>>> _fetchOnlineData() async {
    final Either<ApiException, List<WidgetData>> result =
        await _remoteDataSource.getTermsAndConditionsWidgets();

    return result.fold(
      (ApiException error) {
        if (error is NoInternetConnection || error is TimeoutException) {
          return _fetchOfflineData();
        }
        return Left<ApiException, List<WidgetData>>(error);
      },
      (List<WidgetData> widgets) async {
        await _localDataSource.cacheTermsAndConditionsWidgets(widgets);
        return Right<ApiException, List<WidgetData>>(widgets);
      },
    );
  }

  Future<Either<ApiException, List<WidgetData>>> _fetchOfflineData() =>
      _localDataSource.getCachedTermsAndConditionsWidgets();
}
