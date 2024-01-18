import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

@RoutePage()
class AppSettingsView extends StatelessWidget {
  const AppSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return const Scaffold(
      body: Center(
        child: Text('AppSettings'),
      ),
    );
  }
}
