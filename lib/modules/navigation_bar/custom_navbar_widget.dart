import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/navigation_bar/custom_animated_bottom_bar.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/core/refresh/stale_key.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

class CustomSalonNavBarWidget extends StatefulWidget {
  final TabsRouter pageController;
  final int currentIndex;
  final Function(int newIndex)? onChanged;
  final User user;
  final bool canViewAppointments;
  final bool canViewPurchases;

  const CustomSalonNavBarWidget({
    required this.currentIndex,
    required this.pageController,
    required this.user,
    required this.canViewAppointments,
    required this.canViewPurchases,
    this.onChanged,
    super.key,
  });

  @override
  State<CustomSalonNavBarWidget> createState() =>
      _CustomSalonNavBarWidgetState();
}

class _CustomSalonNavBarWidgetState extends State<CustomSalonNavBarWidget>
    with WidgetsBindingObserver {
  final AppServices appServices = GetIt.I<AppServices>();
  late User user;
  late int _currentIndex;

  // track keyboard visibility using metrics observer rather than querying
  // MediaQuery in every build
  bool _isKeyboardOpen = false;

  final Color inactiveColor = kDarkWhiteColor;
  final Color activeColor = kPrimaryColor;
  final BorderSide containerBorder = const BorderSide(
    color: kWhiteColor200,
    width: 1,
  );

  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  final ShareekEventTags _eventTags = ShareekEventTags.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    user = widget.user;
    // widget.currentIndex is a page index (TabsRouter index). Convert it to the
    // selected index used by the bottom bar (which may include an action item).
    _currentIndex = _selectedIndexFromPage(widget.currentIndex);

    // initialize keyboard state from current window metrics
    _isKeyboardOpen = WidgetsBinding.instance.window.viewInsets.bottom > 200.0;
  }

  bool get _shouldShowActionButton =>
      widget.canViewAppointments && widget.canViewPurchases;

  int _pageIndexFromSelected(int selected) => _shouldShowActionButton
      ? (selected > 1 ? selected - 1 : selected)
      : selected;

  int _selectedIndexFromPage(int page) =>
      _shouldShowActionButton ? (page > 1 ? page + 1 : page) : page;

  void _updateIndex(int selectedIndex) {
    final int pageIndex = _pageIndexFromSelected(selectedIndex);
    // Notify parent with page index
    widget.onChanged?.call(pageIndex);
    try {
      widget.pageController.setActiveIndex(pageIndex);
    } catch (_) {
      // ignore
    }
    setState(() {
      _currentIndex = selectedIndex;
    });
  }

  /// Track bottom navigation tab click events
  void _trackBottomNavEvent(int selectedIndex) {
    String? eventName;

    if (_shouldShowActionButton) {
      // 5-item layout (Home, Appointments, Action, Purchases, Settings)
      switch (selectedIndex) {
        case 0:
          eventName = _eventTags.homeScreen;
          break;
        case 1:
          eventName = _eventTags.appointmentsScreen;
          break;
        // case 2 is the action button, handled separately
        case 3:
          eventName = _eventTags.purchasesScreen;
          break;
        case 4:
          eventName = _eventTags.settingsScreen;
          break;
      }
    } else {
      final int pageIndex = _pageIndexFromSelected(selectedIndex);
      // pageIndex mapping (0=Home,1=Appointments or Purchases depending on permissions...)
      switch (pageIndex) {
        case 0:
          eventName = _eventTags.homeScreen;
          break;
        case 1:
          if (widget.canViewAppointments) {
            eventName = _eventTags.appointmentsScreen;
          } else if (widget.canViewPurchases) {
            eventName = _eventTags.purchasesScreen;
          }
          break;
        case 2:
          eventName = _eventTags.settingsScreen;
          break;
      }
    }

    if (eventName != null) {
      _eventSender?.addEvent(AnalyticsEvent(eventName));
    }
  }

  @override
  void didUpdateWidget(covariant CustomSalonNavBarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) {
      user = widget.user;
    }
    if (widget.currentIndex != oldWidget.currentIndex) {
      setState(() {
        _currentIndex = _selectedIndexFromPage(widget.currentIndex);
      });
    }
  }

  @override
  void didChangeMetrics() {
    // Called when window metrics (including viewInsets) change e.g. keyboard
    final bool newState =
        WidgetsBinding.instance.window.viewInsets.bottom > 0.0;
    if (newState != _isKeyboardOpen) {
      setState(() {
        _isKeyboardOpen = newState;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isKeyboardOpen) {
      return const SizedBox.shrink();
    }

    final ThemeData theme = Theme.of(context);
    final StackRouter appRouter = context.appRouter;
    final bool isRtl = context.isRtl;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CustomAnimatedBottomBar(
              containerHeight: 70,
              backgroundColor: Colors.white,
              selectedIndex: _currentIndex,
              showElevation: false,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.zero,
              ),
              curve: Curves.easeInOut,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              animationDuration: const Duration(milliseconds: 250),

              onActionItemSelected: _shouldShowActionButton
                  ? () {
                      // Track main add appointment button click
                      _eventSender?.addEvent(
                        AnalyticsEvent(_eventTags.mainAddAppointmentClicked),
                      );
                      if (!appServices.isFunctionAccessible(
                        action: FunctionAction.addReservation,
                        showSheet: true,
                        context: context,
                      )) {
                        return null;
                      }
                      // Navigate to Reservations page after creating new reservation
                      _updateIndex(1);
                      return appRouter.push(
                        NewReservationRoute(
                          onReservationCreated: (Reservation value) {
                            if (GetIt.I
                                .isRegistered<ReservationManagementCubit>()) {
                              final ReservationManagementCubit cubit =
                                  GetIt.I<ReservationManagementCubit>();
                              cubit.upsertReservation(
                                value,
                                refreshAfter: true,
                              );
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
                  : null,

              // If the current index is the same as the selected index, then go back to the root if there is a child.
              onItemSelected: (int index) {
                // Track bottom nav tab clicks
                _trackBottomNavEvent(index);

                if (index == _currentIndex) {
                  if (widget.pageController.canPop()) {
                    appRouter.maybePopTop();
                  }
                } else {
                  _updateIndex(index);
                }
              },
              items: (() {
                final List<BottomNavyBarItem> navItems = <BottomNavyBarItem>[];

                // Home - always visible
                navItems.add(
                  BottomNavyBarItem(
                    icon: Builder(
                      builder: (BuildContext ctx) {
                        final bool selected = _currentIndex == 0;
                        final String asset = selected
                            ? AppStrings.homeFilledIcon
                            : AppStrings.homeOutlineIcon;
                        return SvgPicture.asset(
                          asset,
                          width: 22,
                          height: 22,
                          color: IconTheme.of(ctx).color,
                        );
                      },
                    ),
                    title: LocaleKeys.nav_buttons_home.tr(),
                    activeColor: activeColor,
                    inactiveColor: inactiveColor,
                    textAlign: TextAlign.center,
                  ),
                );

                // Bookings tab - shown if user has permission
                if (PermissionHelper.hasPermission(
                  PermissionKey.viewAppointments,
                )) {
                  final int idx = navItems.length;
                  navItems.add(
                    BottomNavyBarItem(
                      icon: Builder(
                        builder: (BuildContext ctx) {
                          final String asset = _currentIndex == idx
                              ? AppStrings.clarityDateSolidIcon
                              : AppStrings.calendarMonthOutlineIcon;
                          return SvgPicture.asset(
                            asset,
                            width: 24,
                            height: 24,
                            color: IconTheme.of(ctx).color,
                          );
                        },
                      ),
                      title: LocaleKeys.bookings.tr(),
                      activeColor: activeColor,
                      inactiveColor: inactiveColor,
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                // Add new reservation button - only shown for 5-item layout
                if (_shouldShowActionButton) {
                  navItems.add(
                    BottomNavyBarItem(
                      icon: Container(
                        alignment: Alignment.center,
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: kPrimaryColor,
                          shape: BoxShape.circle,
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: kPrimaryColor.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: kBlackColor,
                          size: 28,
                        ),
                      ),
                      actionButton: true,
                      activeColor: activeColor,
                      inactiveColor: inactiveColor,
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                // Store tab - shown if user has permission
                if (PermissionHelper.hasPermission(
                  PermissionKey.viewPurchases,
                )) {
                  final int idx = navItems.length;
                  navItems.add(
                    BottomNavyBarItem(
                      icon: Builder(
                        builder: (BuildContext ctx) {
                          final bool selected = _currentIndex == idx;
                          final String asset = selected
                              ? AppStrings.streamlinePlumpStore2SolidIcon
                              : AppStrings.storeOutlinedIcon;
                          final double size = selected ? 24 : 22;
                          return SvgPicture.asset(
                            asset,
                            width: size,
                            height: size,
                            color: IconTheme.of(ctx).color,
                          );
                        },
                      ),
                      title: LocaleKeys.purchases.tr(),
                      activeColor: activeColor,
                      inactiveColor: inactiveColor,
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                // Settings tab
                {
                  navItems.add(
                    BottomNavyBarItem(
                      icon: Stack(
                        children: <Widget>[
                          // Use salon image if user has salon settings permission, otherwise user image
                          user.imgUrl.isBlank
                              ? const Icon(Icons.person)
                              : CircleAvatar(
                                  radius: 12,
                                  backgroundColor: kWhiteColor100,
                                  backgroundImage: CachedNetworkImageProvider(
                                    user.imgUrl ?? '',
                                  ),
                                ),

                          // Tag for users with elevated permissions
                          Positioned(
                            // right: -10,
                            // width: 30,
                            bottom: 4,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              transform: Matrix4.translationValues(
                                isRtl ? 8 : -8,
                                0.0,
                                0.0,
                              ),
                              decoration: const BoxDecoration(
                                color: kWhiteColor,
                                shape: BoxShape.circle,
                              ),
                              child:
                                  BlocBuilder<
                                    AvailableRolesCubit,
                                    AvailableRolesState
                                  >(
                                    builder:
                                        (
                                          BuildContext ctx,
                                          AvailableRolesState st,
                                        ) {
                                          UserRole? roleDef;
                                          try {
                                            roleDef = ctx
                                                .read<AvailableRolesCubit>()
                                                .getRoleByName(
                                                  user.roles.isNotEmpty
                                                      ? user.roles.first.value
                                                      : '',
                                                );
                                          } catch (_) {
                                            // AvailableRolesCubit not available in context
                                          }

                                          return roleDef?.icon == null
                                              ? kEmptyWidget
                                              : Center(
                                                  child: Icon(
                                                    roleDef?.icon ??
                                                        (user.roles.isNotEmpty
                                                            ? user
                                                                  .roles
                                                                  .first
                                                                  .icon
                                                            : null),
                                                    size: 10,
                                                    color: theme.primaryColor,
                                                  ),
                                                );
                                        },
                                  ),
                            ),
                          ),
                        ],
                      ),
                      title: LocaleKeys.settings.tr(),
                      activeColor: activeColor,
                      inactiveColor: inactiveColor,
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                return navItems;
              })(),
            ),
          ],
        ),
      ),
    );
  }
}
