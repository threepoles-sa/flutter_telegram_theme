import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

/*
*
* This class is the base view for the reservation_management module.
* It is used to manage nested routes in the module.
* */

@RoutePage()
class ReservationManagementBaseView extends StatelessWidget {
  const ReservationManagementBaseView({super.key});

  @override
  Widget build(BuildContext context) => const AutoRouter();
}
