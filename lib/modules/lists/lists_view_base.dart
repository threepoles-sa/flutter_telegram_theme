import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

/*
*
* This class is the base view for the lists section module.
* It is used to manage nested routes in the module.
* */

@RoutePage(name: 'ListsViewBaseRoute')
class ListsViewBaseView extends StatelessWidget {
  const ListsViewBaseView({super.key});

  @override
  Widget build(BuildContext context) => const AutoRouter();
}
