import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/l10n/l10n_extension.dart';
import 'package:salon_template/routes/app_router.dart';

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
    final AppLocalizations l10n = context.l10n;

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
                          appRouter.push(const OrderManagementRoute());
                        },
                        child: Text(l10n.nav_buttons_home),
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
