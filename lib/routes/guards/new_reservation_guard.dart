import 'package:auto_route/auto_route.dart';
import 'package:salon_template/routes/app_router.dart';

class NewReservationGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    if (router.current.name != resolver.routeName &&
        router.current.name != ReservationConfirmRoute.name) {
      resolver.next(true);
    }
  }
}
