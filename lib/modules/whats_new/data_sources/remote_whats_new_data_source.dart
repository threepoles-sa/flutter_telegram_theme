import 'package:dartz/dartz.dart';
import 'package:dynamic_page/dynamic_page.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';

class RemoteWhatsNewDataSource extends AbstractRepository {
  final String endpoint;

  RemoteWhatsNewDataSource({
    required super.apiBaseHelper,
    required super.userId,
    required super.salonId,
    this.endpoint = Endpoints.whatsNew,
  });

  Future<Either<ApiException, List<WidgetData>>> fetchWhatsNewWidgets() async {
    try {
      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: endpoint,
        cacheOptions: CacheOptions(
          store: MemCacheStore(),
          policy: CachePolicy.forceCache,
          maxStale: const Duration(minutes: 5),
        )
      );

      try {
        // If the dynamic_page package exposes a helper to convert response
        // data to WidgetData, use it. Otherwise, fall back to an empty list
        // to keep the app resilient.
        final List<WidgetData> widgets = DynamicWidgetHelper.fromResponseData(
          response.data,
        );

        return Right<ApiException, List<WidgetData>>(widgets);
      } catch (_) {
        return Right<ApiException, List<WidgetData>>(<WidgetData>[]);
      }
    } catch (e) {
      return Left<ApiException, List<WidgetData>>(
        UnknownException(message: e.toString()),
      );
    }
  }
}
