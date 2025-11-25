import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';

class PermissionGuard extends AutoRouteGuard {
  final UserRole role;

  PermissionGuard({required this.role});

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final AppServices appServices = GetIt.I<AppServices>();
    final UserRole userRole = appServices.user?.role ?? UserRole.specialist;

    if (userRole == role) {
      resolver.next(true);

      resolver.redirect(const SwitchAccountRoute());
    } else {
      resolver.redirect(NavigationBarRoute());
    }
  }
}
