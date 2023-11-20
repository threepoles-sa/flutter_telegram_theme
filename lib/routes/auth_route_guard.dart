import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/global.dart';

import 'app_router.dart';

class AuthRouteGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    if (GetIt.I<AppServices>().user != null) {
      // if we do not have a user yet, we resume navigation to the sign in page
      // with path: '/'
      resolver.next(true);
      logger.i('message');
    } else {
      logger.i('1-message');
      // if we already have a logged in user, we push them to our home page
      resolver.redirect(const LoginRoute());

    }
  }
}
