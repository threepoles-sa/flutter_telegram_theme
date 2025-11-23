import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/routes/app_router.dart';

class CompleteAccountGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final AppServices appServices = GetIt.I<AppServices>();
    final bool shouldOpenOnboarding =
        (appServices.salon?.status.isUncompleted == true) ||
        (appServices.salon?.status.isOnboardingIncomplete == true) ||
        (GetIt.I.get<CacheBase>().getBool('onboarding_incomplete') == true);

    if (!shouldOpenOnboarding) {
      resolver.next(true);
      return;
    }

    resolver.redirectUntil(OnboardingRoute(isCompleteAccount: true));
  }
}
