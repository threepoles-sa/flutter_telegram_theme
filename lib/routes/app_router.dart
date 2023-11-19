import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/global.dart';

import '../modules/authentication/login/login_view.dart';
import '../modules/authentication/otp/otp_view.dart';
import '../modules/home_view/home_view.dart';
import '../modules/navigation_bar/navigation_bar_view.dart';
import '../modules/order_management/order_management_view.dart';
import 'auth_route_guard.dart';
import 'deep_links.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'View,Route')
class AppRouter extends _$AppRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(
          page: HomeRoute.page,
          path: DeepLinks.home,
        ),
        AutoRoute(
            page: NavigationBarRoute.page,
            path: DeepLinks.navigationBar,
            initial: true,
            guards: [AuthRouteGuard()]),
        AutoRoute(
            page: OrderManagementRoute.page, path: DeepLinks.orderManagement),
        AutoRoute(page: LoginRoute.page, path: DeepLinks.login),
        AutoRoute(page: OtpRoute.page, path: DeepLinks.login),
      ];
}
