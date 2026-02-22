import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/modules/base_view/cubit/base_view_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/global.dart';

class AppShellRouteHelper {
  const AppShellRouteHelper._();

  /// Replaces the root router stack with a clean navigation shell.
  ///
  /// If [onInit] is provided it will be passed to the generated
  /// `NavigationBarRoute`, allowing callers to execute additional logic
  /// once the shell has been created.
  static Future<void> replaceWithNavigationShell(
    BuildContext context, {
    VoidCallback? onInit,
  }) async {
    final BaseViewCubit? baseViewCubit = GetIt.I.getSafe<BaseViewCubit>();

    baseViewCubit?.setSuppressExitConfirmation(true);
    try {
      if (GetIt.I.isRegistered<TabsRouter>()) {
        GetIt.I.unregister<TabsRouter>();
      }

      await context.router.root.replaceAll(<PageRouteInfo<Object?>>[
        BaseRoute(
          children: <PageRouteInfo<Object?>>[
            NavigationBarRoute(key: UniqueKey(), onInit: onInit),
          ],
        ),
      ]);
    } catch (e, s) {
      logger.e(
        'Failed to replace app shell route stack',
        error: e,
        stackTrace: s,
      );
      rethrow;
    } finally {
      baseViewCubit?.setSuppressExitConfirmation(false);
    }
  }
}
