import 'package:dynamic_page/dynamic_page.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';

class RemoteTermsDataSource extends AbstractRepository {
  RemoteTermsDataSource({
    required super.apiBaseHelper,
    required super.userId,
    required super.salonId,
  });

  Future<Either<ApiException, List<WidgetData>>>
      getTermsAndConditionsWidgets() async {
    try {
      final Response<dynamic> response =
          await apiBaseHelper.get(endpoint: Endpoints.termsPage);

      final List<WidgetData> widgets =
          (response.data?['data'][0]['attributes']['items'] as List)
              .map((map) => DynamicWidgetHelper.fromMap(map))
              .toList();

      return Right<ApiException, List<WidgetData>>(
        widgets,
      );
    } catch (e) {
      return Left<ApiException, List<WidgetData>>(
        UnknownException(message: e.toString()),
      );
    }
  }
}
