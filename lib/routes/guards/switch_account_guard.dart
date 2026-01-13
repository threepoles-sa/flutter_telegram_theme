import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:three_poles_core_app/global.dart';

class SwitchAccountGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final AppServices appServices = GetIt.I<AppServices>();
    final Salon? salon = appServices.salon;
    final AuthSettings? authSettings = appServices.authSettings;
    final bool isSalonSuspended = salon?.status.isSuspended ?? false;
    logger.i('isSwitchUserEnable: ${authSettings?.isSwitchUserEnable}');
    logger.i('Active user ID: ${authSettings?.activeUserId}');
    logger.i('Active salon ID: ${authSettings?.activeSalonId}');

    if (authSettings?.activeUserId == null &&
        authSettings?.activeSalonId != null &&
        (authSettings?.isSwitchUserEnable ?? false)) {
      logger.i('Switching to the salon account.');
      resolver.next(true);
    } else if (isSalonSuspended) {
      // if the salon is suspended, we redirect to the suspended page.
      logger.i('Navigating to the suspended page.');
      resolver.redirectUntil(const SuspendedRoute());
    } else {
      // if we do not have a user yet, we resume navigation to the sign in page.
      logger.i('Navigating to the login page.');
      resolver.redirectUntil( OnboardingRoute(isLoginMode: true));
    }
  }
}
