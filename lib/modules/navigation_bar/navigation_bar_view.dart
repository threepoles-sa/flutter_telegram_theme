import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
    final NavigationBarBloc navigationBarBloc = NavigationBarBloc();
    return Scaffold(
      body: BlocBuilder<NavigationBarBloc, NavigationBarState>(
        bloc: navigationBarBloc,
        builder: (context, state) {
          Widget body;

          switch (state.currentPage) {
            case 0:
              body = const HomeView();
              break;
            case 1:
              body = const OrderManagementView();
              break;

            default:
              body = const HomeView();
          }

          return body;
        },
      ),
      bottomNavigationBar: BlocBuilder<NavigationBarBloc, NavigationBarState>(
        bloc: navigationBarBloc,
        builder: (context, state) {
          return BottomNavigationBar(
            currentIndex: state.currentPage,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.settings), label: 'Settings'),
            ],
            onTap: (index) =>
                navigationBarBloc.add(NavigateToPageEvent(page: index)),
          );
        },
      ),
    );
  }
}
