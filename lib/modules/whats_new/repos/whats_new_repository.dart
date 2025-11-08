import 'package:dartz/dartz.dart';
import 'package:dynamic_page/dynamic_page.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/modules/whats_new/data_sources/remote_whats_new_data_source.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class WhatsNewRepository {
  final RemoteWhatsNewDataSource _remote;

  WhatsNewRepository({
    RemoteWhatsNewDataSource? remote,
    ApiBaseHelper? apiBaseHelper,
    String? userId,
    String? salonId,
  }) : _remote =
           remote ??
           RemoteWhatsNewDataSource(
             apiBaseHelper: apiBaseHelper ?? GetIt.I<ApiBaseHelper>(),
             userId: userId,
             salonId: salonId,
           );

  Future<Either<Exception, List<WidgetData>>> getWhatsNewWidgets() async {
    try {
      final Either<ApiException, List<WidgetData>> remoteResult = await _remote
          .fetchWhatsNewWidgets();

      return remoteResult.fold(
        (ApiException l) =>
            Left<Exception, List<WidgetData>>(Exception(l.message)),
        (List<WidgetData> widgets) =>
            Right<Exception, List<WidgetData>>(widgets),
      );
    } catch (e) {
      return Left<Exception, List<WidgetData>>(Exception(e.toString()));
    }
  }
}
