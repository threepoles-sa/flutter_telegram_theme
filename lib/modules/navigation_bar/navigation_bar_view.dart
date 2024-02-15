import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/modules/navigation_bar/cubit/navigation_cubit.dart';
import 'package:salon_template/modules/navigation_bar/custom_navbar_widget.dart';
import 'package:salon_template/routes/app_router.dart';

@RoutePage()
class NavigationBarView extends StatelessWidget {
  const NavigationBarView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<NavigationCubit>(
        create: (BuildContext context) => NavigationCubit(),
        child: AutoTabsRouter.pageView(
          homeIndex: 0,
          physics: const NeverScrollableScrollPhysics(),
          routes: const <PageRouteInfo>[
            ReservationManagementBaseRoute(),
            StoreRoute(),
            ReportsRoute(),
            ListsRoute(),
          ],
          builder: (
            BuildContext context,
            Widget child,
            PageController pageController,
          ) {
            final TabsRouter tabsRouter = AutoTabsRouter.of(context);
            final int index = tabsRouter.activeIndex;

            return PopScope(
              canPop: false,
              onPopInvoked: (bool value) =>
                  context.read<NavigationCubit>().onPop(
                        context: context,
                        page: tabsRouter.pageCount,
                      ),
              child: Scaffold(
                body: BlocBuilder<NavigationCubit, NavigationState>(
                  builder: (BuildContext context, NavigationState state) =>
                      child,
                ),
                bottomNavigationBar: Theme(
                  data: context.appTheme.copyWith(
                    splashColor: kTransparent,
                  ),
                  child: CustomSalonNavBarWidget(
                    currentIndex: index > 1 ? index + 1 : index,
                    pageController: tabsRouter,
                    onChanged: (int newIndex) =>
                        context.read<NavigationCubit>().changePage(newIndex),
                  ),
                ),
              ),
            );
          },
          // transitionBuilder: (
          //   BuildContext context,
          //   Widget child,
          //   Animation<double> animation,
          // ) =>
          //     SlideTransition(
          //   transformHitTests: true,
          //   position: Tween<Offset>(
          //     // from left to right or right to left based on the current index
          //     begin: Offset(
          //       context.tabsRouter.activeIndex >
          //               (context.tabsRouter.previousIndex ?? 0)
          //           ? -1
          //           : 1,
          //       0,
          //     ),
          //     end: Offset.zero,
          //   ).animate(animation),
          //   child: child,
          // ),
        ),
      );
}
