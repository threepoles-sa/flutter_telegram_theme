import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';

class CompleteAccountGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final AppServices? appServices = GetIt.I.getSafe<AppServices>();
    // If dependencies aren't registered yet (e.g., web refresh), let other guards handle
    if (appServices == null) {
      resolver.next(true);
      return;
    }
    final SalonStatus? salonStatus = appServices.salon?.organizationStatus;
    final String? cachedStatus = GetIt.I.getSafe<CacheBase>()?.getString('onboarding_status');
    final bool shouldOpenOnboarding =
        salonStatus?.isUncompleted == true ||
        salonStatus == SalonStatus.onboardingIncompleteBeforeReg ||
        salonStatus == SalonStatus.onboardingIncompleteAfterReg ||
        cachedStatus == SalonStatus.onboardingIncompleteBeforeReg.value ||
        cachedStatus == SalonStatus.onboardingIncompleteAfterReg.value;

    if (!shouldOpenOnboarding) {
      resolver.next(true);
      return;
    }

    resolver.redirectUntil(OnboardingRoute(isCompleteAccount: true));
  }
}
