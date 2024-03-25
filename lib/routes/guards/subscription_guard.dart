import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/routes/app_router.dart';

class SubscriptionGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final bool isSubscriptionActive =
        GetIt.I<AppServices>().salon?.subscription?.isActive ?? false;

    resolver.next(isSubscriptionActive);

    // if (isSubscriptionActive) {
    //   // if we already have a logged in user, we push them to our home page.
    //   resolver.next(true);
    // } else {
    //   // if the salon is suspended, we redirect to the suspended page.
    //   // router.canPop()
    //   //     ?
    //   //     // Return to previous page
    //   //     router.maybePop()
    //   //     :
    //   //     // if we do not have a user yet, we resume navigation to the sign in page.
    //   //     resolver.redirect(NavigationBarRoute());
    //
    //   resolver.next(false);
    // }
  }
}
