import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/helper/welcome_helper.dart';
import 'package:salon_template/modules/navigation_bar/cubit/navigation_cubit.dart';
import 'package:salon_template/modules/navigation_bar/custom_navbar_widget.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/upgrade_alert_wrapper.dart';

@RoutePage()
class NavigationBarView extends StatefulWidget {
  final Function()? onInit;

  const NavigationBarView({
    super.key,
    this.onInit,
  });

  @override
  State<NavigationBarView> createState() => _NavigationBarViewState();
}

class _NavigationBarViewState extends State<NavigationBarView> {
  final AppServices appServices = GetIt.I<AppServices>();
  late final bool isNewSalon =
      (appServices.salon?.isComplete ?? false) == false;
  bool _isInit = false;

  @override
  Widget build(BuildContext context) => UpgradeAlertWrapper(
        child: BlocProvider<NavigationCubit>(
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
          child: AutoTabsRouter.pageView(
            homeIndex: 0,
            physics: const NeverScrollableScrollPhysics(),
            routes: <PageRouteInfo>[
              const ReservationManagementBaseRoute(),
              const StoreRoute(),
              const ReportsRoute(),
              ListsRoute(),
            ],
            builder: (
              BuildContext context,
              Widget child,
              PageController pageController,
            ) {
              final TabsRouter tabsRouter = AutoTabsRouter.of(context);
              final int index = tabsRouter.activeIndex;

              if (!_isInit) {
                _isInit = true;
                if (!GetIt.I.isRegistered<TabsRouter>()) {
                  GetIt.I.registerSingleton<TabsRouter>(tabsRouter);
                }
              }

              return PopScope(
                canPop: true,
                onPopInvoked: (bool value) =>
                    context.read<NavigationCubit>().onPop(
                          context: context,
                          page: tabsRouter.pageCount,
                        ),
                child: Scaffold(
                  body: child,
                  bottomNavigationBar: Theme(
                    data: context.appTheme.copyWith(
                      splashColor: kTransparent,
                    ),
                    child: BlocBuilder<NavigationCubit, NavigationState>(
                      builder: (BuildContext context, NavigationState state) =>
                          CustomSalonNavBarWidget(
                        salon: state.salon,
                        user: state.user,
                        currentIndex: index > 1 ? index + 1 : index,
                        pageController: tabsRouter,
                        onChanged: (int newIndex) => context
                            .read<NavigationCubit>()
                            .changePage(newIndex),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(
      const Duration(milliseconds: 100),
      () {
        widget.onInit?.call();

        // Show welcome sheet for new users
        _showWelcomeSheetIfNeeded();
      },
    );
  }

  /// Shows welcome sheet for new users
  void _showWelcomeSheetIfNeeded() {
    final user = appServices.user;
    final salon = appServices.salon;

    // Check if we should show the welcome sheet
    if (appServices.salon?.isComplete == true) {
      // Delay to ensure the navigation is complete
      Future<void>.delayed(
        const Duration(milliseconds: 500),
        () {
          if (mounted) {
            WelcomeHelper.showWelcomeSheet(
              context,
              user: user,
              salon: salon,
              onGetStarted: () {
                // Optional: Navigate to a specific page or show additional setup
              },
              onDismiss: () {
                // Optional: Mark welcome as seen in user preferences
              },
            );
          }
        },
      );
    }
  }

  @override
  void dispose() {
    if (GetIt.I.isRegistered<TabsRouter>()) {
      GetIt.I.unregister<TabsRouter>();
    }
    super.dispose();
  }
}
