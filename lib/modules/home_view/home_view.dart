import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../../data/repositories/error_handler/app_exceptions.dart';

@RoutePage()
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final appRouter = AutoRouter.of(context);
    return Center(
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
            child: const Text('Home')));
  }
}
