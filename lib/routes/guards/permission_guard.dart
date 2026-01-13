import 'package:auto_route/auto_route.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/routes/app_router.dart';

class PermissionGuard extends AutoRouteGuard {
  final PermissionKey permission;

  PermissionGuard({required this.permission});

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    if (PermissionHelper.hasPermission(permission)) {
      resolver.next(true);
    } else {
      resolver.redirectUntil(NavigationBarRoute());
    }
  }
}
