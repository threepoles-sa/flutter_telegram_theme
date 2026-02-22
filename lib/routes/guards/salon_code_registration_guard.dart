import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/routes/app_router.dart';

/// Intercepts navigation to [BranchesRoute]/[BranchesBaseRoute] when the route
/// carries a `salon_code` query parameter and the user has no active salon
/// (unauthenticated). In that case the user is redirected to
/// [PublicRegistrationRoute] so they can self-register using the salon code.
///
/// This guard complements [SalonCodeJoinGuard]:
/// - Unauthenticated: this guard  → redirects to [OnboardingRoute] with
///   [PublicRegistrationRoute] as its child (so closing registration returns to
///   the onboarding flow).
/// - Authenticated:   sibling guard → redirects to [JoinSalonRoute].
///
/// We use `OnboardingRoute(children: [PublicRegistrationRoute(...)])` so the
/// registration screen is presented inside the onboarding module and popping
/// the registration view returns the user to onboarding instead of the
/// original `BranchesBaseRoute`.
class SalonCodeRegistrationGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final AppServices appServices = GetIt.I<AppServices>();
    final bool hasSelectedSalon = appServices.salon?.id?.isNotEmpty ?? false;

    final String? salonCode = resolver.route.queryParams.optString(
      'salon_code',
    );

    if (!hasSelectedSalon && salonCode != null && salonCode.isNotEmpty) {
      // Ensure the app navigates to Onboarding first (replace current stack),
      // then open PublicRegistration on top. Using two redirectUntil calls
      // ensures the PublicRegistration route is resolved at the root level
      // (OnboardingView does not render child routes directly).
      resolver.redirectUntil(OnboardingRoute());
      resolver.redirectUntil(PublicRegistrationRoute(salonCode: salonCode));
    } else {
      resolver.next(true);
    }
  }
}
