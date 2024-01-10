import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home_view/home_view.dart';
import 'package:salon_template/modules/navigation_bar/bloc/navigation_bloc.dart';
import 'package:salon_template/modules/order_management/order_management_view.dart';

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
                HomeView(),
                OrderManagementView(),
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
            builder: (BuildContext context, NavigationBarState state) =>
                BottomNavigationBar(
              currentIndex: state.currentPage,
              items: <BottomNavigationBarItem>[
                BottomNavigationBarItem(
                  icon: const Icon(Icons.home),
                  label: LocaleKeys.history.tr(),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.settings),
                  label: LocaleKeys.settings.tr(),
                ),
              ],
              onTap: (int index) => context.read<NavigationBarBloc>().add(
                    NavigateToPageEvent(
                      page: index,
                    ),
                  ),
            ),
          ),
        ),
      );
}
