import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/core/refresh/stale_key.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

/// A custom navigation rail widget for desktop/tablet views.
/// Provides the same navigation items as the bottom navigation bar
/// but styled appropriately for larger screens.
class CustomNavigationRail extends StatefulWidget {
  const CustomNavigationRail({
    required this.currentIndex,
    required this.pageController,
    required this.user,
    required this.onIndexChanged,
    required this.canViewAppointments,
    required this.canViewPurchases,
    super.key,
  });

  final int currentIndex;
  final TabsRouter pageController;
  final User user;
  final ValueChanged<int> onIndexChanged;
  final bool canViewAppointments;
  final bool canViewPurchases;

  @override
  State<CustomNavigationRail> createState() => _CustomNavigationRailState();
}

class _CustomNavigationRailState extends State<CustomNavigationRail> {
  final AppServices appServices = GetIt.I<AppServices>();

  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  final ShareekEventTags _eventTags = ShareekEventTags.instance;

  late User user;
  Salon? salon;
  late int _currentIndex;

  int _pageCount() {
    int count = 2; // Home + Settings
    if (widget.canViewAppointments) count += 1;
    if (widget.canViewPurchases) count += 1;
    return count;
  }

  @override
  void initState() {
    super.initState();
    user = widget.user;
    _currentIndex = widget.currentIndex;
    final int pages = _pageCount();
    if (_currentIndex < 0 || _currentIndex >= pages) {
      _currentIndex = pages > 0 ? 0 : 0;
    }
  }

  @override
  void didUpdateWidget(covariant CustomNavigationRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) {
      user = widget.user;
    }
    if (widget.currentIndex != oldWidget.currentIndex) {
      _currentIndex = widget.currentIndex;
      final int pages = _pageCount();
      if (_currentIndex < 0 || _currentIndex >= pages) {
        _currentIndex = pages > 0 ? 0 : 0;
      }
    }
  }

  void _updateIndex(int pageIndex) {
    setState(() {
      _currentIndex = pageIndex;
    });
    // Notify parent with page index (TabsRouter index)
    widget.onIndexChanged(pageIndex);
    try {
      widget.pageController.setActiveIndex(pageIndex);
    } catch (e) {
      // ignore: avoid_print
      print('Warning: failed to set TabsRouter active index to $pageIndex: $e');
    }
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

    // Track main add appointment button click
    _eventSender?.addEvent(AnalyticsEvent(_eventTags.mainAddAppointmentClicked));

    // Navigate to Reservations page after creating new reservation
    _updateIndex(1);
    appRouter.push(
      NewReservationRoute(
        onReservationCreated: (Reservation value) {
          if (GetIt.I.isRegistered<ReservationManagementCubit>()) {
            final cubit = GetIt.I<ReservationManagementCubit>();
            cubit.upsertReservation(value, refreshAfter: true);
          }
        },
      ),
    ).then((_) {
      if (GetIt.I.isRegistered<RefreshManager>()) {
        final RefreshManager manager = GetIt.I<RefreshManager>();
        manager.triggerIfStale(StaleKey.reservationManagement);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final StackRouter appRouter = context.appRouter;
    final bool isRtl = context.isRtl;
    final bool isExtended = context.isLargerThanTablet;

    final colors = context.appColors;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          right: isRtl
              ? BorderSide.none
              : BorderSide(color: isDark ? colors.outlineVariant : colors.outline),
          left: isRtl
              ? BorderSide(color: isDark ? colors.outlineVariant : colors.outline)
              : BorderSide.none,
        ),
      ),
      child: NavigationRail(
        backgroundColor: colors.surface,
        selectedIndex: _currentIndex,
        extended: isExtended,
        minWidth: 80,
        minExtendedWidth: 220,
        labelType: isExtended
            ? NavigationRailLabelType.none
            : NavigationRailLabelType.all,
        selectedIconTheme: IconThemeData(color: colors.primary),
        unselectedIconTheme: IconThemeData(color: colors.unselectedIndicatorColor),
        selectedLabelTextStyle: TextStyle(
          color: colors.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: colors.onSurfaceSecondary,
          fontSize: 12,
        ),
        useIndicator: true,
        indicatorColor: colors.primary.withValues(alpha: 0.15),
        leading: _buildLeading(),
        trailing: _shouldShowActionButton ? _buildTrailing(isRtl) : null,
        destinations: _buildDestinations(),
        onDestinationSelected: (int index) =>
            _onDestinationSelected(index, appRouter),
      ),
    );
  }

  bool get _shouldShowActionButton =>
      widget.canViewAppointments && widget.canViewPurchases;

  // Destinations are built sequentially to match TabsRouter page indices.
  // When appointments/purchases are omitted the page indices shift accordingly.
  // See `_buildDestinations` which uses the same ordering.

  // No longer using display-typed indices; rail indexes map directly to page indices.

  void _onDestinationSelected(int railIndex, StackRouter appRouter) {
    final int pageIndex = railIndex; // rail index maps directly to page index

    // Track navigation events
    _trackRailEvent(pageIndex);

    if (pageIndex == _currentIndex) {
      if (widget.pageController.canPop()) {
        appRouter.maybePopTop();
      }
    } else {
      _updateIndex(pageIndex);
    }
  }

  void _trackRailEvent(int pageIndex) {
    String? eventName;

    // Map rail/page index to events. Order: Home, Appointments?, Purchases?, Settings
    final int homeIndex = 0;
    int idx = 1;

    if (pageIndex == homeIndex) {
      eventName = _eventTags.homeScreen;
    } else {
      if (widget.canViewAppointments) {
        if (pageIndex == idx) {
          eventName = _eventTags.appointmentsScreen;
        }
        idx++;
      }

      if (widget.canViewPurchases) {
        if (pageIndex == idx) {
          eventName = _eventTags.purchasesScreen;
        }
        idx++;
      }

      // If the pageIndex is the last item, treat it as settings
      if (pageIndex == idx) {
        eventName = _eventTags.settingsScreen;
      }
    }

    if (eventName != null) {
      _eventSender?.addEvent(AnalyticsEvent(eventName));
    }
  }

  Widget _buildLeading() => const SizedBox(height: 16);

  Widget _buildTrailing(bool isRtl) {
    final colors = context.appColors;
    return Expanded(
      child: Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        // Add new reservation FAB
        FloatingActionButton(
          heroTag: 'nav_rail_fab',
          onPressed: _onAddNewReservation,
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          elevation: 2,
          child: const Icon(Icons.add_rounded, size: 28),
        ),
        const SizedBox(height: 16),
      ],
      ),
    );
  }

  List<NavigationRailDestination> _buildDestinations() {
    final colors = context.appColors;
    final List<NavigationRailDestination> list = <NavigationRailDestination>[];

    // Home
    list.add(
      NavigationRailDestination(
        icon: SvgPicture.asset(AppStrings.homeOutlineIcon, width: 22, height: 22),
        selectedIcon: SvgPicture.asset(AppStrings.homeFilledIcon, width: 22, height: 22),
        label: Text(LocaleKeys.nav_buttons_home.tr()),
      ),
    );

    if (widget.canViewAppointments) {
      list.add(
        NavigationRailDestination(
          icon: SvgPicture.asset(
            AppStrings.calendarMonthOutlineIcon,
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(
              colors.unselectedIndicatorColor,
              BlendMode.srcIn,
            ),
          ),
          selectedIcon: SvgPicture.asset(
            AppStrings.clarityDateSolidIcon,
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(colors.primary, BlendMode.srcIn),
          ),
          label: Text(LocaleKeys.bookings.tr()),
        ),
      );
    }

    if (widget.canViewPurchases) {
      list.add(
        NavigationRailDestination(
          icon: SvgPicture.asset(
            AppStrings.storeOutlinedIcon,
            width: 22,
            height: 22,
            colorFilter: ColorFilter.mode(
              colors.unselectedIndicatorColor,
              BlendMode.srcIn,
            ),
          ),
          selectedIcon: SvgPicture.asset(
            AppStrings.streamlinePlumpStore2SolidIcon,
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(colors.primary, BlendMode.srcIn),
          ),
          label: Text(LocaleKeys.purchases.tr()),
        ),
      );
    }

    // Settings
    list.add(
      NavigationRailDestination(
        icon: _buildProfileIcon(isSelected: false),
        selectedIcon: _buildProfileIcon(isSelected: true),
        label: Text(LocaleKeys.settings.tr()),
      ),
    );

    return list;
  }

  Widget _buildProfileIcon({required bool isSelected}) {
    final String? imageUrl = user.imgUrl;

    final bool hasImage = imageUrl?.isNotEmpty ?? false;

    if (!hasImage) {
      return Icon(isSelected ? Icons.person : Icons.person_outline);
    }

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? context.appColors.primary : Colors.transparent,
          width: 2,
        ),
      ),
      child: imageUrl.isBlank
          ? CircleAvatar(
              radius: 12,
              backgroundColor: context.appColors.surfaceContainerHigh,
              child: Icon(Icons.person, color: context.appColors.onSurfaceTertiary),
            )
          : CircleAvatar(
              radius: 12,
              backgroundColor: context.appColors.surfaceContainerHigh,
              backgroundImage: CachedNetworkImageProvider(imageUrl ?? ''),
            ),
    );
  }
}
