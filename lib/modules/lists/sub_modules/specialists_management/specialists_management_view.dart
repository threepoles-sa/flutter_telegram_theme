import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

@RoutePage()
class SpecialistsManagementView extends StatelessWidget {
  const SpecialistsManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return const Scaffold(
      body: Center(
        child: Text('SpecialistsManagementView'),
      ),
    );
  }
}
