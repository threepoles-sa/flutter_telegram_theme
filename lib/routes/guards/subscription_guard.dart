import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:sharik_app_core/data/models/salon.dart';

class SubscriptionGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final AppServices appServices = GetIt.I<AppServices>();
    final SalonStatus salonStatus =
        appServices.salon?.status ?? SalonStatus.active;

    resolver.next(salonStatus.isActive || salonStatus.isDemo);
  }
}
