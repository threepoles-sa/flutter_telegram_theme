import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/global.dart';

/// Intercepts navigation to [BranchesRoute]/[BranchesBaseRoute] when the route
/// carries a `salon_code` query parameter and the current user IS authenticated
/// (has an active salon selected). In that case the user is redirected to
/// [JoinSalonRoute] so they can preview the organisation and send a join request.
///
/// This guard complements [SalonCodeRegistrationGuard]:
/// - Authenticated:   this guard  → redirects to [JoinSalonRoute].
/// - Unauthenticated: sibling guard → redirects to [PublicRegistrationRoute].
///
/// [resolver.redirectUntil] is used (same pattern as every other guard in this
/// project). AutoRoute posts the redirect as a fresh [navigate] call after all
/// guards complete, which performs full-tree resolution and therefore correctly
/// builds the [BaseRoute] → [NavigationBarRoute] → [JoinSalonRoute] hierarchy
/// so the navigation bar is always present as the parent.
class SalonCodeJoinGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final AppServices appServices = GetIt.I<AppServices>();
    final bool isAuthenticated =
        (appServices.salon?.id?.isNotEmpty ?? false) ||
        (appServices.user?.id?.isNotEmpty ?? false);

    final String? salonCode = resolver.route.queryParams.optString(
      'salon_code',
    );

    if (isAuthenticated && salonCode != null && salonCode.isNotEmpty) {
      // Ensure NavigationBar is present so JoinSalon is shown inside the app shell.
      final bool navBarPresent = globalAppRouter.currentHierarchy().any(
        (HierarchySegment element) => element.children.any(
          (HierarchySegment child) => child.name == NavigationBarRoute.name,
        ),
      );

      if (!navBarPresent) {
        // First make sure NavigationBar exists, then navigate to JoinSalon.
        // resolver.redirectUntil(NavigationBarRoute());
        // resolver.redirectUntil(JoinSalonRoute(salonCode: salonCode));
        resolver.redirectUntil(
          BaseRoute(
            children: <PageRouteInfo<Object?>>[
              NavigationBarRoute(),
              JoinSalonRoute(salonCode: salonCode),
            ],
          ),
        );
      } else {
        resolver.redirectUntil(JoinSalonRoute(salonCode: salonCode));
      }
    } else {
      resolver.next(true);
    }
  }
}
