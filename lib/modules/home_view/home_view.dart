import 'package:auto_route/auto_route.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/CustomSnakBar.dart';
import 'package:salon_template/services/app_notification/app_notification_services.dart';
import 'package:salon_template/services/app_notification/notification_utilities.dart';

@RoutePage()
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView>
    with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);

    final StackRouter appRouter = context.appRouter;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                ResponsiveRowColumn(
                  columnCrossAxisAlignment: CrossAxisAlignment.center,
                  columnMainAxisAlignment: MainAxisAlignment.center,
                  layout: ResponsiveBreakpoints.of(context).largerThan(MOBILE)
                      ? ResponsiveRowColumnType.COLUMN
                      : ResponsiveRowColumnType.ROW,
                  children: <ResponsiveRowColumnItem>[
                    ResponsiveRowColumnItem(
                      child: Text(
                        'isTablet: ${context.isTablet}',
                        style: TextStyle(
                          fontSize: context.smallTitleSize,
                        ),
                      ),
                    ),
                    ResponsiveRowColumnItem(
                      child: Text(
                        'isMobile: ${ResponsiveBreakpoints.of(context).isMobile}',
                      ),
                    ),
                    ResponsiveRowColumnItem(
                      child: TextButton(
                        onPressed: () async {
                          // try {
                          // throw FetchDataException(
                          //     message: 'test message', url: 'https://test:');
                          // } catch (exception, stackTrace) {
                          //   await Sentry.captureException(
                          //     exception,
                          //     stackTrace: stackTrace,
                          //   );
                          // }
                          // appRouter.push(const OrderManagementRoute());
                          // await AppNotificationsServices.showNotification(
                          //   id: 2,
                          //   schedule:
                          //       NotificationUtilities.getNotificationCalendar(
                          //     dateTime: DateTime.now()
                          //         .add(const Duration(seconds: 60)),
                          //   ),
                          //   localizations: <String, NotificationLocalization>{
                          //     'ar': NotificationUtilities
                          //         .getNotificationLocalization(
                          //       title: 'العنوان',
                          //       body: 'المحتوى',
                          //     ),
                          //     'en': NotificationUtilities
                          //         .getNotificationLocalization(
                          //       title: 'title',
                          //       body: 'body',
                          //     ),
                          //   },
                          // );
                          // final List<int> all = await NotificationUtilities
                          //     .getLastNotificationId();
                          // logger.i(all);

                          //   show GetSnackBar

                        },
                        child: Text(LocaleKeys.nav_buttons_home.tr()),
                      ),
                    ),
                  ],
                ),
                FutureBuilder<PackageInfo>(
                  future: PackageInfo.fromPlatform(),
                  builder: (
                    BuildContext context,
                    AsyncSnapshot<PackageInfo> snapshot,
                  ) =>
                      snapshot.hasData
                          ? Text(
                              'Updated to 2: ${snapshot.data?.version}',
                            )
                          : const Text('Loading'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
