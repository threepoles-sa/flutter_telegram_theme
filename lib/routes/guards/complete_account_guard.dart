import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/routes/app_router.dart';

class CompleteAccountGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final AppServices appServices = GetIt.I<AppServices>();

    final bool shouldComplete = appServices.salon!.status.isUncompleted;

    if (!shouldComplete) {
      resolver.next(true);
      return;
    }

    resolver.redirectUntil(OnboardingRoute(flowTypeParam: 'complete-account'));
  }
}
