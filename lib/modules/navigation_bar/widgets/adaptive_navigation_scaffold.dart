import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/modules/navigation_bar/cubit/navigation_cubit.dart';
import 'package:salon_template/modules/navigation_bar/custom_navbar_widget.dart';
import 'package:salon_template/modules/navigation_bar/widgets/custom_navigation_rail.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';

/// An adaptive scaffold that uses [NavigationRail] for desktop/tablet
/// and [BottomNavigationBar] for mobile devices.
class AdaptiveNavigationScaffold extends StatefulWidget {
  const AdaptiveNavigationScaffold({
    required this.body,
    required this.currentIndex,
    required this.pageController,
    required this.user,
    required this.salon,
    required this.onIndexChanged,
    required this.canViewAppointments,
    required this.canViewPurchases,
    required this.isNavBarVisible,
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
  final bool isNavBarVisible;

  @override
  State<AdaptiveNavigationScaffold> createState() =>
      _AdaptiveNavigationScaffoldState();
}

class _AdaptiveNavigationScaffoldState extends State<AdaptiveNavigationScaffold>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeInOut,
          ),
        );

    if (widget.isNavBarVisible) {
      _animationController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(AdaptiveNavigationScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isNavBarVisible != oldWidget.isNavBarVisible) {
      if (widget.isNavBarVisible) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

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
          currentIndex: widget.currentIndex,
          pageController: widget.pageController,
          user: widget.user,
          salon: widget.salon,
          onIndexChanged: widget.onIndexChanged,
          canViewAppointments: widget.canViewAppointments,
          canViewPurchases: widget.canViewPurchases,
        ),
        Expanded(child: widget.body),
      ],
    ),
  );

  Widget _buildMobileLayout(BuildContext context) => Scaffold(
    body: widget.body,
    bottomNavigationBar: SizeTransition(
      sizeFactor: _animationController,
      axis: Axis.vertical,
      axisAlignment: 1.0,
      child: ClipRect(
        child: SlideTransition(
          position: _slideAnimation,
          child: BlocBuilder<NavigationCubit, NavigationState>(
            builder: (BuildContext context, NavigationState state) =>
                CustomSalonNavBarWidget(
                  salon: state.salon,
                  user: state.user,
                  currentIndex: widget.currentIndex,
                  pageController: widget.pageController,
                  onChanged: widget.onIndexChanged,
                  canViewAppointments: widget.canViewAppointments,
                  canViewPurchases: widget.canViewPurchases,
                ),
          ),
        ),
      ),
    ),
  );
}
