import 'package:auto_route/auto_route.dart';

import '../modules/home_view/home_view.dart';
import '../modules/order_management/order_management_view.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'View,Route')
class AppRouter extends _$AppRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(page: HomeRoute.page, initial: true),
        AutoRoute(
          page: OrderManagementRoute.page,
        ),
      ];
}
