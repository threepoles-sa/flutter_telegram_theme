import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/responsive_helper.dart';
import 'package:salon_template/routes/app_router.dart';

import '../../widgets/animated_widget.dart';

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

    final appRouter = AutoRouter.of(context);
    AnimationController controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: Scaffold.of(context),
      value: 1,
    );
    Animation<double> opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(controller);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ResponsiveRowColumn(
                  columnCrossAxisAlignment: CrossAxisAlignment.center,
                  columnMainAxisAlignment: MainAxisAlignment.center,
                  layout: ResponsiveBreakpoints.of(context).largerThan(MOBILE)
                      ? ResponsiveRowColumnType.COLUMN
                      : ResponsiveRowColumnType.ROW,
                  children: [
                    ResponsiveRowColumnItem(
                        child: Text(
                      'isTablet: ${ResponsiveBreakpoints.of(context).isTablet}',
                      style: TextStyle(
                          fontSize:
                              ResponsiveHelper.getSmallTitleSize(context)),
                    )),
                    ResponsiveRowColumnItem(
                      child: CustomAnimatedWidget(
                        controller: controller,
                        animation: opacityAnimation,
                        animationType: AnimationType.scale,
                        child: GestureDetector(
                          onTap: () {
                            if (controller.value == 1) {
                              controller.animateTo(0.5);
                            } else {
                              controller.animateTo(1);
                            }
                          },
                          child: Text(
                              'isMobile: ${ResponsiveBreakpoints.of(context).isMobile}'),
                        ),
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
                          child: const Text('Home')),
                    ),
                  ],
                ),
                FutureBuilder(
                  future: PackageInfo.fromPlatform(),
                  builder:
                      (BuildContext context, AsyncSnapshot<dynamic> snapshot) {
                    return snapshot.hasData
                        ? Text("Updated to 2: ${(snapshot.data as PackageInfo).version}")
                        : Text('Loading');
                  },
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
