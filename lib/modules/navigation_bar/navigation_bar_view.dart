import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/navigation_bar/cubit/navigation_cubit.dart';
import 'package:salon_template/modules/navigation_bar/widgets/adaptive_navigation_scaffold.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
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
  bool _isInit = false;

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
      // Reservations - shown if user has permission
      if (canViewAppointments) const ReservationManagementBaseRoute(),
      // Purchases - shown if user has permission
      if (canViewPurchases) const PurchasesManagementBaseRoute(),
      const ReportsRoute(),
      ListsRoute(),
    ];

    final bool useRail = context.isLargerThanTablet;

    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        // Provide AvailableRolesCubit if registered for navbar and child routes
        if (GetIt.I.isRegistered<AvailableRolesCubit>())
          BlocProvider<AvailableRolesCubit>.value(
            value: GetIt.I<AvailableRolesCubit>(),
          ),
        if (GetIt.I.isRegistered<ReservationManagementCubit>())
          BlocProvider<ReservationManagementCubit>.value(
            value: GetIt.I<ReservationManagementCubit>(),
          ),
        BlocProvider<NavigationCubit>(
          create: (BuildContext context) {
            final NavigationCubit cubit = NavigationCubit(
              user: appServices.user ?? kNullUser,
              salon: appServices.salon ?? kNullSalon,
            );

            if (GetIt.I.isRegistered<NavigationCubit>()) {
              // Unregister the previous instance
              GetIt.I.unregister<NavigationCubit>();
            }
            GetIt.I.registerSingleton<NavigationCubit>(cubit);

            return cubit;
          },
        ),
      ],
      child: useRail
          ? AutoTabsRouter(
              homeIndex: 0,
              routes: routes,
              builder: (BuildContext context, Widget child) =>
                  _buildAdaptiveLayout(
                    context,
                    child,
                    canViewAppointments,
                    canViewPurchases,
                  ),
            )
          : AutoTabsRouter.pageView(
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
    final int index = tabsRouter.activeIndex;

    if (!_isInit) {
      _isInit = true;

      if (GetIt.I.isRegistered<TabsRouter>()) {
        GetIt.I.unregister<TabsRouter>();
      }

      GetIt.I.registerSingleton<TabsRouter>(tabsRouter);
    }

    // Determine the body content.
    // For large screens, we apply an AnimatedSwitcher for a fade transition.
    final bool useRail = context.isLargerThanTablet;
    final Widget bodyContent = useRail
        ? AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: KeyedSubtree(
              key: ValueKey(tabsRouter.activeIndex),
              child: child,
            ),
          )
        : child;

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
                salon: state.salon,
                user: state.user,
                canViewAppointments: canViewAppointments,
                canViewPurchases: canViewPurchases,
                isNavBarVisible: visible,
                currentIndex: (canViewAppointments && canViewPurchases)
                    ? (index > 1 ? index + 1 : index)
                    : index,
                pageController: tabsRouter,
                onIndexChanged: (int newIndex) =>
                    context.read<NavigationCubit>().changePage(newIndex),
              );

          bool effectiveNavBarVisible = true;
          if (GetIt.I.isRegistered<ReservationManagementCubit>()) {
            try {
              final resCubit = GetIt.I<ReservationManagementCubit>();
              effectiveNavBarVisible =
                  resCubit.state.viewMode == ReservationViewMode.list;
            } catch (_) {
              effectiveNavBarVisible = true;
            }
          }

          logger.i(
            'Building NavigationBarView with isNavBarVisible: $effectiveNavBarVisible (viewMode: ${GetIt.I.isRegistered<ReservationManagementCubit>() ? GetIt.I<ReservationManagementCubit>().state.viewMode : "N/A"})',
          );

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
                      scaffoldBuilder(
                        resState.viewMode == ReservationViewMode.list,
                      ),
            );
          }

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
    if (GetIt.I.isRegistered<TabsRouter>()) {
      GetIt.I.unregister<TabsRouter>();
    }
    super.dispose();
  }
}
