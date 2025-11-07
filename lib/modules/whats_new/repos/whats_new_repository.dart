import 'package:dartz/dartz.dart';
import 'package:dynamic_page/dynamic_page.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/modules/whats_new/data_sources/local_whats_new_data_source.dart';
import 'package:salon_template/modules/whats_new/data_sources/remote_whats_new_data_source.dart';

class WhatsNewRepository {
  final RemoteWhatsNewDataSource _remote;
  final LocalWhatsNewDataSource _local;

  WhatsNewRepository({
    RemoteWhatsNewDataSource? remote,
    LocalWhatsNewDataSource? local,
    ApiBaseHelper? apiBaseHelper,
    String? userId,
    String? salonId,
  }) : _remote =
           remote ??
           RemoteWhatsNewDataSource(
             apiBaseHelper: apiBaseHelper ?? GetIt.I<ApiBaseHelper>(),
             userId: userId,
             salonId: salonId,
           ),
       _local = local ?? LocalWhatsNewDataSource();

  Future<Either<Exception, List<WidgetData>>> getWhatsNewWidgets() async {
    final Either<ApiException, List<WidgetData>> remoteResult = await _remote
        .fetchWhatsNewWidgets();

    return remoteResult.fold(
      (ApiException l) async {
        // Try local cache
        final Either<ApiException, List<WidgetData>> localResult = await _local
            .getCachedWhatsNewWidgets();
        return localResult.fold(
          (ApiException l) =>
              Left<Exception, List<WidgetData>>(Exception(l.message)),
          (List<WidgetData> widgets) =>
              Right<Exception, List<WidgetData>>(widgets),
        );
      },
      (List<WidgetData> widgets) async {
        // cache remote result (fire-and-forget)
        try {
          _local.cacheWhatsNewWidgets(widgets);
        } catch (_) {}

        return Right<Exception, List<WidgetData>>(widgets);
      },
    );
  }
}
