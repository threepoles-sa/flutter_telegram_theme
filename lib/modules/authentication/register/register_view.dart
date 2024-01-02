import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

@RoutePage()
class RegisterView extends StatelessWidget {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) =>  Scaffold(
    body: Padding(
      padding: kScaffoldPadding,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Text('Register'),
        ],
      ),
    ),
  );
}
