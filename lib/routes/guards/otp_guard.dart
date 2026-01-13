import 'package:auto_route/auto_route.dart';
import 'package:salon_template/routes/app_router.dart';

class OtpGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    if (resolver.route.args != null) {
      resolver.next(true);
    } else {
      resolver.redirectUntil(OnboardingRoute(isLoginMode: true));
    }
  }
}
