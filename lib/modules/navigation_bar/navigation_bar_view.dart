import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/navigation_bar/cubit/navigation_cubit.dart';
import 'package:salon_template/modules/navigation_bar/widgets/adaptive_navigation_scaffold.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:salon_template/routes/app_router.dart';

import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

@RoutePage()
class NavigationBarView extends StatefulWidget {
  final Function()? onInit;

  const NavigationBarView({super.key, this.onInit});

  @override
  State<NavigationBarView> createState() => _NavigationBarViewState();
}

class _NavigationBarViewState extends State<NavigationBarView> {
  final AppServices appServices = GetIt.I<AppServices>();
  late final bool isNewSalon =
      (appServices.salon?.isComplete ?? false) == false;

  void _registerTabsRouter(TabsRouter tabsRouter) {
    if (!GetIt.I.isRegistered<TabsRouter>() ||
        !identical(GetIt.I<TabsRouter>(), tabsRouter)) {
      if (GetIt.I.isRegistered<TabsRouter>()) {
        GetIt.I.unregister<TabsRouter>();
      }
      GetIt.I.registerSingleton<TabsRouter>(tabsRouter);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check permissions
    final bool canViewAppointments = PermissionHelper.hasPermission(
      PermissionKey.viewAppointments,
    );

    final bool canViewPurchases = PermissionHelper.hasPermission(
      PermissionKey.viewPurchases,
    );

    // Build routes based on user permissions/role
    final List<PageRouteInfo> routes = <PageRouteInfo>[
      const HomeRoute(),
      // Reservations - shown if user has permission
      if (canViewAppointments) const ReservationManagementBaseRoute(),

      // Purchases - shown if user has permission
      if (canViewPurchases) const PurchasesManagementBaseRoute(),
      ListsRoute(),
    ];

    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        // Provide AvailableRolesCubit if registered for navbar and child routes
        if (GetIt.I.isRegistered<AvailableRolesCubit>())
          BlocProvider<AvailableRolesCubit>.value(
            value: GetIt.I<AvailableRolesCubit>(),
          ),
        BlocProvider<NavigationCubit>(
          create: (BuildContext context) {
            final NavigationCubit cubit = NavigationCubit(
              user: appServices.user ?? kNullUser,
            );

            if (GetIt.I.isRegistered<NavigationCubit>()) {
              // Unregister the previous instance
              GetIt.I.unregister<NavigationCubit>();
            }
            GetIt.I.registerSingleton<NavigationCubit>(cubit);

            return cubit;
          },
        ),
        BlocProvider<ListsCubit>(
          create: (BuildContext context) {
            final ListsCubit cubit = ListsCubit(
              user: appServices.user ?? kNullUser,
              salon: appServices.salon ?? kNullSalon,
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            );

            if (GetIt.I.isRegistered<ListsCubit>()) {
              GetIt.I.unregister<ListsCubit>();
            }
            GetIt.I.registerSingleton<ListsCubit>(cubit);

            return cubit;
          },
        ),
      ],
      child: AutoTabsRouter.pageView(
        homeIndex: 0,
        physics: const NeverScrollableScrollPhysics(),
        routes: routes,
        builder:
            (
              BuildContext context,
              Widget child,
              PageController pageController,
            ) => _buildAdaptiveLayout(
              context,
              child,
              canViewAppointments,
              canViewPurchases,
            ),
      ),
    );
  }

  Widget _buildAdaptiveLayout(
    BuildContext context,
    Widget child,
    bool canViewAppointments,
    bool canViewPurchases,
  ) {
    final TabsRouter tabsRouter = AutoTabsRouter.of(context);
    _registerTabsRouter(tabsRouter);
    final int index = tabsRouter.activeIndex;

    // Determine the body content.
    // Avoid AnimatedSwitcher here to prevent duplicate GlobalKey issues
    // with AutoTabsRouter's internal AutoPageView during transitions.
    final Widget bodyContent = child;

    return PopScope(
      canPop: true,
      onPopInvoked: (bool value) => context.read<NavigationCubit>().onPop(
        context: context,
        page: tabsRouter.pageCount,
      ),
      child: BlocBuilder<NavigationCubit, NavigationState>(
        builder: (BuildContext context, NavigationState state) {
          AdaptiveNavigationScaffold scaffoldBuilder(bool visible) =>
              AdaptiveNavigationScaffold(
                body: bodyContent,
                user: state.user,
                canViewAppointments: canViewAppointments,
                canViewPurchases: canViewPurchases,
                isNavBarVisible: visible,
                // Pass TabsRouter's page index (0-based) to children; they
                // will map it to their own selected index/display as needed.
                currentIndex: index,
                pageController: tabsRouter,
                onIndexChanged: (int newIndex) =>
                    context.read<NavigationCubit>().changePage(newIndex),
              );

          // Keep a consistent widget subtree so `AdaptiveNavigationScaffold`
          // remains mounted and its AnimationController can animate when
          // `isNavBarVisible` changes. If `ReservationManagementCubit` is
          // registered we always use a BlocBuilder that returns the same
          // `AdaptiveNavigationScaffold` instance but with a different
          // `isNavBarVisible` value depending on whether we're currently on
          // the Reservations tab.
          final bool isOnReservationsTab = canViewAppointments && index == 1;

          if (GetIt.I.isRegistered<ReservationManagementCubit>()) {
            final ReservationManagementCubit resCubit =
                GetIt.I<ReservationManagementCubit>();
            return BlocBuilder<
              ReservationManagementCubit,
              ReservationManagementState
            >(
              bloc: resCubit,
              buildWhen:
                  (
                    ReservationManagementState previous,
                    ReservationManagementState current,
                  ) => previous.viewMode != current.viewMode,
              builder:
                  (BuildContext ctx, ReservationManagementState resState) =>
                      // If we're on the Reservations tab, derive visibility
                      // from the reservation view mode; otherwise always show.
                      scaffoldBuilder(
                        isOnReservationsTab
                            ? (resState.viewMode == ReservationViewMode.list ||
                                  resState.viewMode ==
                                      ReservationViewMode.currentDay)
                            : true,
                      ),
            );
          }

          // ReservationManagementCubit not registered -> always show nav bar.
          return scaffoldBuilder(true);
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 100), () {
      widget.onInit?.call();
    });
  }

  @override
  void dispose() {
    logger.d('Disposing NavigationBarView and unregistering TabsRouter');
    if (GetIt.I.isRegistered<TabsRouter>()) {
      GetIt.I.unregister<TabsRouter>();
    }
    super.dispose();
  }
}
