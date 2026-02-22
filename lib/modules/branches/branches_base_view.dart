import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage(name: 'BranchesBaseRoute')
class BranchesBaseView extends StatelessWidget {
  const BranchesBaseView({super.key});

  @override
  Widget build(BuildContext context) => const AutoRouter();
}
