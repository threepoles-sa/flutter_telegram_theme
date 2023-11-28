import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/l10n/l10n_extension.dart';
import 'package:salon_template/modules/home_view/home_view.dart';
import 'package:salon_template/modules/navigation_bar/bloc/navigation_bloc.dart';
import 'package:salon_template/modules/order_management/order_management_view.dart';

@RoutePage()
class NavigationBarView extends StatelessWidget {
  const NavigationBarView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return BlocProvider(
      create: (BuildContext context) => NavigationBarBloc(),
      child: Scaffold(
        body: BlocBuilder<NavigationBarBloc, NavigationBarState>(
          builder: (BuildContext context, NavigationBarState state) => PageView(
            physics: const NeverScrollableScrollPhysics(),
            padEnds: true,
            controller: context.read<NavigationBarBloc>().pageController,
            children: const <Widget>[
              HomeView(),
              OrderManagementView(),
            ],
            onPageChanged: (int index) => context.read<NavigationBarBloc>().add(
                  NavigateToPageEvent(
                    page: index,
                  ),
                ),
          ),
        ),
        bottomNavigationBar: BlocBuilder<NavigationBarBloc, NavigationBarState>(
          builder: (BuildContext context, NavigationBarState state) =>
              BottomNavigationBar(
            currentIndex: state.currentPage,
            items: <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: const Icon(Icons.home),
                label: l10n.history,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.settings),
                label: l10n.settings,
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
}
