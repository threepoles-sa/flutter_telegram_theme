import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/auth_settings.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/routes/app_router.dart';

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

    logger.i(
        'is able to redirect to the switch account page. ${(authSettings?.isQuickLoginEnable ?? false) &&
        authSettings?.activeSalonId != null}');

    if (authSettings?.activeUserId == null &&
        authSettings?.activeSalonId != null &&
        (authSettings?.isSwitchUserEnable ?? false)) {
      logger.i('Switching to the salon account.');
      resolver.next(true);
    } else if (isSalonSuspended) {
      // if the salon is suspended, we redirect to the suspended page.
      logger.i('Navigating to the suspended page.');
      resolver.redirect(const SuspendedRoute());
    } else {
      // if we do not have a user yet, we resume navigation to the sign in page.
      logger.i('Navigating to the login page.');
      resolver.redirect(const LoginRoute());
    }
  }
}
