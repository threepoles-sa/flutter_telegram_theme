import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';

@RoutePage()
class ServicesPackageEditingView extends StatelessWidget {
  final ServicesPackage? servicesPackage;
  final bool isNewServicesPackage;
  final List<Service> availableServices;

  const ServicesPackageEditingView({
    required this.availableServices,
    super.key,
    this.servicesPackage,
  }) : isNewServicesPackage = servicesPackage == null;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return Container(
      decoration: kLinearGradientDecorationBrighter,
    );
  }
}
