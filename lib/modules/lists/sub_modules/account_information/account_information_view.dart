import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

@RoutePage()
class AccountInformationView extends StatelessWidget {
  const AccountInformationView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Information'),
      ),
      body: const Center(
        child: Text('Account Information'),
      ),
    );
  }
}
