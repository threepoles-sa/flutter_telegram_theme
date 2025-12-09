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
import 'package:salon_template/routes/app_router.dart';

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
      child: AutoTabsRouter.pageView(
        homeIndex: 0,
        physics: const NeverScrollableScrollPhysics(),
        routes: routes,
        builder:
            (
              BuildContext context,
              Widget child,
              PageController pageController,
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

              return PopScope(
                canPop: true,
                onPopInvoked: (bool value) => context
                    .read<NavigationCubit>()
                    .onPop(context: context, page: tabsRouter.pageCount),
                child: BlocBuilder<NavigationCubit, NavigationState>(
                  builder: (BuildContext context, NavigationState state) =>
                      AdaptiveNavigationScaffold(
                        body: child,
                        salon: state.salon,
                        user: state.user,
                        canViewAppointments: canViewAppointments,
                        canViewPurchases: canViewPurchases,
                        // Map TabsRouter index to bottom navigation index.
                        // When both Appointments and Purchases are visible
                        // the action button occupies the middle slot (index 2),
                        // so tabs with index > 1 need to be shifted by +1.
                        currentIndex: (canViewAppointments && canViewPurchases)
                            ? (index > 1 ? index + 1 : index)
                            : index,
                        pageController: tabsRouter,
                        onIndexChanged: (int newIndex) => context
                            .read<NavigationCubit>()
                            .changePage(newIndex),
                      ),
                ),
              );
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
