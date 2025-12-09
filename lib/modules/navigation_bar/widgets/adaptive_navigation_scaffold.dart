import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/modules/navigation_bar/cubit/navigation_cubit.dart';
import 'package:salon_template/modules/navigation_bar/custom_navbar_widget.dart';
import 'package:salon_template/modules/navigation_bar/widgets/custom_navigation_rail.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';

/// An adaptive scaffold that uses [NavigationRail] for desktop/tablet
/// and [BottomNavigationBar] for mobile devices.
class AdaptiveNavigationScaffold extends StatelessWidget {
  const AdaptiveNavigationScaffold({
    required this.body,
    required this.currentIndex,
    required this.pageController,
    required this.user,
    required this.salon,
    required this.onIndexChanged,
    required this.canViewAppointments,
    required this.canViewPurchases,
    super.key,
  });

  final Widget body;
  final int currentIndex;
  final TabsRouter pageController;
  final User user;
  final Salon salon;
  final ValueChanged<int> onIndexChanged;
  final bool canViewAppointments;
  final bool canViewPurchases;

  @override
  Widget build(BuildContext context) {
    // Use NavigationRail on screens larger than tablet (desktop, 4K, etc.)
    final bool useRail = context.isLargerThanTablet;

    if (useRail) {
      return _buildDesktopLayout(context);
    }

    return _buildMobileLayout(context);
  }

  Widget _buildDesktopLayout(BuildContext context) => Scaffold(
    body: Row(
      children: <Widget>[
        CustomNavigationRail(
          currentIndex: currentIndex,
          pageController: pageController,
          user: user,
          salon: salon,
          onIndexChanged: onIndexChanged,
          canViewAppointments: canViewAppointments,
          canViewPurchases: canViewPurchases,
        ),
        Expanded(child: body),
      ],
    ),
  );

  Widget _buildMobileLayout(BuildContext context) => Scaffold(
    body: body,
    bottomNavigationBar: BlocBuilder<NavigationCubit, NavigationState>(
      builder: (BuildContext context, NavigationState state) =>
          CustomSalonNavBarWidget(
            salon: state.salon,
            user: state.user,
            currentIndex: currentIndex,
            pageController: pageController,
            onChanged: onIndexChanged,
            canViewAppointments: canViewAppointments,
            canViewPurchases: canViewPurchases,
          ),
    ),
  );
}
