import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/l10n/l10n_extension.dart';
import 'package:salon_template/modules/home_view/home_view.dart';
import 'package:salon_template/modules/navigation_bar/bloc/navigation_event.dart';
import 'package:salon_template/modules/order_management/order_management_view.dart';

import 'bloc/navigation_bloc.dart';
import 'bloc/navigation_state.dart';

@RoutePage()
class NavigationBarView extends StatelessWidget {
  const NavigationBarView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return BlocProvider(
      create: (context) => NavigationBarBloc(),
      child: Scaffold(
        body: BlocBuilder<NavigationBarBloc, NavigationBarState>(
          buildWhen: (previous, next) => previous == next,
          builder: (context, state) {
            return PageView(
              physics: const NeverScrollableScrollPhysics(),
              padEnds: true,
              controller: context.read<NavigationBarBloc>().pageController,
              children: const [
                HomeView(),
                OrderManagementView(),
              ],
              onPageChanged: (index) =>
                  context.read<NavigationBarBloc>().add(NavigateToPageEvent(
                        page: index,
                      )),
            );
          },
        ),
        bottomNavigationBar: BlocBuilder<NavigationBarBloc, NavigationBarState>(
          buildWhen: (previous, next) => previous == next,
          builder: (context, state) {
            return BottomNavigationBar(
              currentIndex: state.currentPage,
              items: [
                BottomNavigationBarItem(
                    icon: const Icon(Icons.home), label: l10n.history),
                BottomNavigationBarItem(
                    icon: const Icon(Icons.settings), label: l10n.settings),
              ],
              onTap: (index) =>
                  context.read<NavigationBarBloc>().add(NavigateToPageEvent(
                        page: index,
                      )),
            );
          },
        ),
      ),
    );
  }
}
