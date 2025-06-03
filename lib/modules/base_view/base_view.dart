import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:three_poles_core_app/data/models/enums/flavor.dart';
import 'package:three_poles_core_app/global.dart';

@RoutePage()
class BaseView extends StatelessWidget {
  const BaseView({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final StackRouter appRouter = context.appRouter;

    return PopScope(
      canPop: false,
      onPopInvoked: (bool value) {
        try {
          CustomBottomSheet.show(
            context,
            title: LocaleKeys.exit_app.tr(),
            height: 250,
            widget: (BuildContext sheetContext) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  LocaleKeys.do_want_really_exit.tr(),
                  style: textTheme.titleLarge,
                  maxLines: 3,
                ),
                SafeArea(
                  top: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      Expanded(
                        child: ElevatedButton(
                          style: appTheme.elevatedButtonTheme.style?.copyWith(
                            backgroundColor: WidgetStateProperty.all<Color>(
                              kRedColor,
                            ),
                            foregroundColor: WidgetStateProperty.all<Color>(
                              kWhiteColor,
                            ),
                          ),
                          onPressed: () {
                            appRouter.maybePop();

                            SystemChannels.platform
                                .invokeMethod('SystemNavigator.pop');
                          },
                          child: Text(LocaleKeys.yes_exit.tr()),
                        ),
                      ),
                      kHorizontalSpace,
                      Expanded(
                        child: ElevatedButton(
                          style: kElevatedOutlinedButtonTheme,
                          onPressed: () => appRouter.maybePop(),
                          child: Text(LocaleKeys.back.tr()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        } catch (e, s) {
          // Handle any exceptions that may occur
          logger.e(
            'Error showing exit confirmation dialog: $e',
            stackTrace: s,
          );
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark,
          statusBarColor: kPrimaryColor,
        ),
        child: Column(
          children: <Widget>[
            if (kDebugMode)
              Material(
                child: SafeArea(
                  bottom: false,
                  child: Container(
                    padding: const EdgeInsets.all(4.0),
                    color: flavor == Flavor.dev
                        ? Colors.red
                        : flavor == Flavor.staging
                            ? Colors.blue
                            : Colors.green,
                    child: Center(
                      child: Text(
                        flavor.name.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            const Expanded(child: AutoRouter()),
          ],
        ),
      ),
    );
  }
}
