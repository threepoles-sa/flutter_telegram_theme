import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:three_poles_core_app/global.dart';

class AuthRouteGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final AppServices appServices = GetIt.I<AppServices>();
    final Salon? salon = appServices.salon;
    final AuthSettings? authSettings = appServices.authSettings;
    final bool isSalonSuspended = salon?.status.isSuspended ?? false;

    logger.i(
      'activeSalonId: ${authSettings?.activeSalonId}, '
      'activeUserId: ${authSettings?.activeUserId}, '
      'isSwitchUserEnable: ${authSettings?.isSwitchUserEnable}',
    );

    final bool hasSelectedSalon = (salon?.id?.isNotEmpty ?? false);
    final bool isNavigatingToBranches =
        resolver.routeName == BranchesBaseRoute.name ||
        resolver.routeName == BranchesRoute.name ||
        router.current.name == BranchesBaseRoute.name ||
        router.current.name == BranchesRoute.name;

    if (!hasSelectedSalon) {
      if (isNavigatingToBranches) {
        resolver.next(true);
      } else {
        resolver.redirectUntil(const BranchesBaseRoute());
      }
    } else if (authSettings?.activeUserId == null &&
        authSettings?.activeSalonId != null &&
        (authSettings?.isSwitchUserEnable ?? false)) {
      resolver.redirectUntil(const SwitchAccountRoute());
    } else if (salon != null && !isSalonSuspended) {
      // if we already have a logged in user, we push them to our home page.
      resolver.next(true);
    } else if (isSalonSuspended) {
      // if the salon is suspended, we redirect to the suspended page.
      resolver.redirectUntil(const SuspendedRoute());
    } else {
      // if we do not have a user yet, we resume navigation to the sign in page.
      resolver.redirectUntil(OnboardingRoute());
    }
  }
}
