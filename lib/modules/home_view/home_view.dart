import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/routes/app_router.dart';

@RoutePage()
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final appRouter = AutoRouter.of(context);
    return Center(
        child: TextButton(
            onPressed: () => appRouter.push(const OrderManagementRoute()),
            child: const Text('Home')));
  }
}
