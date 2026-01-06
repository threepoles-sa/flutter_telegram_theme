import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class CheckDataGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    if (GetIt.I.isRegistered<AppServices>() &&
        GetIt.I.isRegistered<ApiBaseHelper>() &&
        GetIt.I.isRegistered<CacheBase>()) {
      resolver.next(true);
    } else {
      resolver.redirectUntil(IntroRoute(routeTo: resolver.route.path));
    }
  }
}
