import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter_platform_interface/src/types/location.dart';
import 'package:salon_template/modules/app/intro_view.dart';

import 'package:salon_template/modules/authentication/login/login_view.dart';
import 'package:salon_template/modules/authentication/otp/otp_view.dart';
import 'package:salon_template/modules/authentication/register/register_view.dart';
import 'package:salon_template/modules/home_view/home_view.dart';
import 'package:salon_template/modules/navigation_bar/navigation_bar_view.dart';
import 'package:salon_template/modules/order_management/order_management_view.dart';
import 'package:salon_template/routes/auth_route_guard.dart';
import 'package:salon_template/routes/deep_links.dart';
import 'package:salon_template/widgets/place_picker_view.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'View,Route')
class AppRouter extends _$AppRouter {
  @override
  List<AutoRoute> get routes => <AutoRoute>[
        AutoRoute(
          page: IntroRoute.page,
          path: DeepLinks.introScreen,
          initial: true,
        ),

        // **************************
        // * Authentication Routes  *
        // **************************
        AutoRoute(page: LoginRoute.page, path: DeepLinks.login),
        AutoRoute(page: OtpRoute.page, path: DeepLinks.otp),
        AutoRoute(page: RegisterRoute.page, path: DeepLinks.register),
        AutoRoute(page: PlacePickerRoute.page, path: DeepLinks.placePicker),


        // **************************
        // * App Routes             *
        // **************************
        AutoRoute(
          page: NavigationBarRoute.page,
          path: DeepLinks.navigationBar,
          guards: <AutoRouteGuard>[AuthRouteGuard()],
        ),
        AutoRoute(
          page: OrderManagementRoute.page,
          path: DeepLinks.orderManagement,
        ),
        AutoRoute(
          page: HomeRoute.page,
          path: DeepLinks.home,
        ),
      ];
}
