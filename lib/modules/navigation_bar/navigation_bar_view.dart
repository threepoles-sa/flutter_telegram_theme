import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/modules/navigation_bar/bloc/navigation_bloc.dart';
import 'package:salon_template/modules/reservation_management/reservation_management_view.dart';
import 'package:salon_template/widgets/custom_navbar_widget.dart';

@RoutePage()
class NavigationBarView extends StatelessWidget {
  const NavigationBarView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<NavigationBarBloc>(
        create: (BuildContext context) => NavigationBarBloc(),
        child: Scaffold(
          body: BlocBuilder<NavigationBarBloc, NavigationBarState>(
            builder: (BuildContext context, NavigationBarState state) =>
                PageView(
              physics: const NeverScrollableScrollPhysics(),
              padEnds: true,
              controller: context.read<NavigationBarBloc>().pageController,
              children: const <Widget>[
                ReservationManagementView(),
              ],
              onPageChanged: (int index) =>
                  context.read<NavigationBarBloc>().add(
                        NavigateToPageEvent(
                          page: index,
                        ),
                      ),
            ),
          ),
          bottomNavigationBar:
              BlocBuilder<NavigationBarBloc, NavigationBarState>(
            builder: (BuildContext context, NavigationBarState state) => Theme(
              data: context.appTheme.copyWith(
                splashColor: kTransparent,
              ),
              child: CustomSalonNavBarWidget(
                currentIndex: state.currentPage,
                pageController:
                    context.read<NavigationBarBloc>().pageController,
                // elevation: 0,
                // enableFeedback: false,
                // items: <BottomNavigationBarItem>[
                //   BottomNavigationBarItem(
                //     icon: const Icon(Icons.home),
                //     label: LocaleKeys.history.tr(),
                //   ),
                //   BottomNavigationBarItem(
                //     icon: const Icon(Icons.settings),
                //     label: LocaleKeys.settings.tr(),
                //
                //   ),
                // ],
                // onTap: (int index) => context.read<NavigationBarBloc>().add(
                //       NavigateToPageEvent(
                //         page: index,
                //       ),
                //     ),
              ),
            ),
          ),
        ),
      );
}
