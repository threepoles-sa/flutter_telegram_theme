import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

/// A custom navigation rail widget for desktop/tablet views.
/// Provides the same navigation items as the bottom navigation bar
/// but styled appropriately for larger screens.
class CustomNavigationRail extends StatefulWidget {
  const CustomNavigationRail({
    required this.currentIndex,
    required this.pageController,
    required this.user,
    required this.salon,
    required this.onIndexChanged,
    required this.canViewAppointments,
    required this.canViewPurchases,
    super.key,
  });

  final int currentIndex;
  final TabsRouter pageController;
  final User user;
  final Salon salon;
  final ValueChanged<int> onIndexChanged;
  final bool canViewAppointments;
  final bool canViewPurchases;

  @override
  State<CustomNavigationRail> createState() => _CustomNavigationRailState();
}

class _CustomNavigationRailState extends State<CustomNavigationRail> {
  final AppServices appServices = GetIt.I<AppServices>();

  late User user;
  late Salon salon;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    user = widget.user;
    salon = widget.salon;
    _currentIndex = widget.currentIndex;
  }

  @override
  void didUpdateWidget(covariant CustomNavigationRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) {
      user = widget.user;
    }
    if (oldWidget.salon != widget.salon) {
      salon = widget.salon;
    }
    if (widget.currentIndex != oldWidget.currentIndex) {
      _currentIndex = widget.currentIndex;
    }
  }

  void _updateIndex(int index) {
    setState(() {
      _currentIndex = index;
    });
    widget.onIndexChanged(index);
    widget.pageController.setActiveIndex(index > 1 ? index - 1 : index);
  }

  void _onAddNewReservation() {
    final StackRouter appRouter = context.appRouter;

    if (!appServices.isFunctionAccessible(
      action: FunctionAction.addReservation,
      showSheet: true,
      context: context,
    )) {
      return;
    }

    _updateIndex(0);
    appRouter.push(
      NewReservationRoute(
        onReservationCreated: (Reservation value) {
          if (GetIt.I.isRegistered<ReservationManagementCubit>()) {
            GetIt.I<ReservationManagementCubit>().updateReservationGroup();
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final StackRouter appRouter = context.appRouter;
    final bool isRtl = context.isRtl;
    final bool isExtended = context.isLargerThanTablet;

    return Container(
      decoration: BoxDecoration(
        color: kWhiteColor,
        border: Border(
          right: isRtl
              ? BorderSide.none
              : const BorderSide(color: kWhiteColor200),
          left: isRtl
              ? const BorderSide(color: kWhiteColor200)
              : BorderSide.none,
        ),
      ),
      child: NavigationRail(
        backgroundColor: kWhiteColor,
        selectedIndex: _getRailIndex(),
        extended: isExtended,
        minWidth: 80,
        minExtendedWidth: 220,
        labelType: isExtended
            ? NavigationRailLabelType.none
            : NavigationRailLabelType.all,
        selectedIconTheme: const IconThemeData(color: kPrimaryColor),
        unselectedIconTheme: const IconThemeData(color: kDarkWhiteColor),
        selectedLabelTextStyle: const TextStyle(
          color: kBlackColor,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: const TextStyle(
          color: kDarkWhiteColor,
          fontSize: 12,
        ),
        useIndicator: true,
        indicatorColor: kPrimaryColor.withValues(alpha: 0.15),
        leading: _buildLeading(),
        trailing: _buildTrailing(isRtl),
        destinations: _buildDestinations(),
        onDestinationSelected: (int index) =>
            _onDestinationSelected(index, appRouter),
      ),
    );
  }

  /// Get the rail index from the current display index.
  /// Maps: [0: Bookings, 1: Purchases, 3: Reports, 4: Settings] -> [0, 1, 2, 3]
  int _getRailIndex() {
    if (_currentIndex > 2) {
      return _currentIndex - 1;
    }
    return _currentIndex;
  }

  /// Convert rail index back to display index.
  /// Maps: [0, 1, 2, 3] -> [0: Bookings, 1: Purchases, 3: Reports, 4: Settings]
  int _displayIndexFromRailIndex(int railIndex) {
    if (railIndex > 1) {
      return railIndex + 1;
    }
    return railIndex;
  }

  void _onDestinationSelected(int railIndex, StackRouter appRouter) {
    final int displayIndex = _displayIndexFromRailIndex(railIndex);

    if (displayIndex == _currentIndex) {
      if (widget.pageController.canPop(ignoreParentRoutes: true)) {
        appRouter.maybePopTop(<String, bool>{'suppressExitConfirmation': true});
      }
    } else {
      _updateIndex(displayIndex);
    }
  }

  Widget _buildLeading() => const SizedBox(height: 16);

  Widget _buildTrailing(bool isRtl) => Expanded(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        // Add new reservation FAB
        FloatingActionButton(
          heroTag: 'nav_rail_fab',
          onPressed: _onAddNewReservation,
          backgroundColor: kPrimaryColor,
          foregroundColor: kBlackColor,
          elevation: 2,
          child: const Icon(Icons.add_rounded, size: 28),
        ),
        const SizedBox(height: 16),
      ],
    ),
  );

  List<NavigationRailDestination> _buildDestinations() =>
      <NavigationRailDestination>[
        // Bookings
        NavigationRailDestination(
          icon: const Icon(Icons.calendar_today_outlined),
          selectedIcon: const Icon(Icons.calendar_today),
          label: Text(LocaleKeys.bookings.tr()),
        ),

        // Purchases
        NavigationRailDestination(
          icon: const Icon(Icons.shopping_cart_outlined),
          selectedIcon: const Icon(Icons.shopping_cart),
          label: Text(LocaleKeys.purchases.tr()),
        ),

        // Reports
        NavigationRailDestination(
          icon: const Icon(Icons.bar_chart_outlined),
          selectedIcon: const Icon(Icons.bar_chart_rounded),
          label: Text(LocaleKeys.the_reports.tr()),
        ),

        // Settings/Lists
        NavigationRailDestination(
          icon: _buildProfileIcon(isSelected: false),
          selectedIcon: _buildProfileIcon(isSelected: true),
          label: Text(LocaleKeys.settings.tr()),
        ),
      ];

  Widget _buildProfileIcon({required bool isSelected}) {
    final String? imageUrl = user.roles.any((UserRole r) => r.isAdmin)
        ? salon.imagePath
        : user.imgUrl;

    final bool hasImage = imageUrl?.isNotEmpty ?? false;

    if (!hasImage) {
      return Icon(isSelected ? Icons.person : Icons.person_outline);
    }

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? kPrimaryColor : Colors.transparent,
          width: 2,
        ),
      ),
      child: imageUrl.isBlank
          ? const CircleAvatar(
              radius: 12,
              backgroundColor: kWhiteColor100,
              child: Icon(Icons.person, color: kDarkWhiteColor),
            )
          : CircleAvatar(
              radius: 12,
              backgroundColor: kWhiteColor100,
              backgroundImage: CachedNetworkImageProvider(imageUrl ?? ''),
            ),
    );
  }
}
