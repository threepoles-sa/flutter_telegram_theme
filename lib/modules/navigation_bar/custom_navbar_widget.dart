import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/navigation_bar/custom_animated_bottom_bar.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomSalonNavBarWidget extends StatefulWidget {
  final TabsRouter pageController;
  final int currentIndex;
  final Function(int newIndex)? onChanged;
  final User user;
  final Salon salon;

  const CustomSalonNavBarWidget({
    required this.currentIndex,
    required this.pageController,
    required this.user,
    required this.salon,
    this.onChanged,
    super.key,
  });

  @override
  State<CustomSalonNavBarWidget> createState() =>
      _CustomSalonNavBarWidgetState();
}

class _CustomSalonNavBarWidgetState extends State<CustomSalonNavBarWidget> {
  final AppServices appServices = GetIt.I<AppServices>();
  late User user;
  late Salon salon;
  late int _currentIndex;

  final Color inactiveColor = kDarkWhiteColor;
  final Color activeColor = kPrimaryColor;
  final BorderSide containerBorder = const BorderSide(
    color: kWhiteColor200,
    width: 1,
  );

  @override
  void initState() {
    super.initState();
    user = widget.user;
    salon = widget.salon;
    _currentIndex = widget.currentIndex;
  }

  void _updateIndex(int index) {
    widget.onChanged?.call(index);
    widget.pageController.setActiveIndex(index > 1 ? index - 1 : index);
  }

  @override
  void didUpdateWidget(covariant CustomSalonNavBarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) {
      user = widget.user;
    }
    if (oldWidget.salon != widget.salon) {
      salon = widget.salon;
    }
    if (widget.currentIndex != oldWidget.currentIndex) {
      setState(() {
        _currentIndex = widget.currentIndex;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final StackRouter appRouter = context.appRouter;
    final bool isRtl = context.isRtl;
    final TextTheme textTheme = context.textTheme;

    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CustomAnimatedBottomBar(
              containerHeight: 64,
              backgroundColor: Colors.white,
              selectedIndex: _currentIndex,
              showElevation: false,
              decoration: kContainerDecoration.copyWith(
                borderRadius: BorderRadius.zero,
                border: Border(
                  left: containerBorder,
                  right: containerBorder,
                  top: containerBorder,
                ),
              ),
              curve: Curves.easeIn,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              animationDuration: const Duration(milliseconds: 200),

              onActionItemSelected: () {
                if (!appServices.isFunctionAccessible(
                  action: FunctionAction.addReservation,
                  showSheet: true,
                  context: context,
                )) {
                  return null;
                }
                _updateIndex(0);
                return appRouter.push(
                  NewReservationRoute(
                    onReservationCreated: (Reservation value) {
                      if (GetIt.I.isRegistered<ReservationManagementCubit>()) {
                        GetIt.I<ReservationManagementCubit>()
                            .updateReservationGroup();
                      }
                    },
                  ),
                );
              },

              // If the current index is the same as the selected index, then go back to the root if there is a child.
              onItemSelected: (int index) {
                if (index == _currentIndex) {
                  if (widget.pageController.canPop()) {
                    appRouter.maybePopTop();
                  }
                } else {
                  _updateIndex(index);
                }
              },
              items: <BottomNavyBarItem>[
                // Bookings tab
                BottomNavyBarItem(
                  icon: const Icon(Icons.calendar_today_outlined),
                  title: LocaleKeys.bookings.tr(),
                  activeColor: activeColor,
                  inactiveColor: inactiveColor,
                  textAlign: TextAlign.center,
                ),

                // Store tab
                BottomNavyBarItem(
                  icon: const Icon(Icons.storefront_outlined),
                  title: LocaleKeys.the_store.tr(),
                  activeColor: activeColor,
                  inactiveColor: inactiveColor,
                  textAlign: TextAlign.center,
                ),

                // Add new reservation button
                BottomNavyBarItem(
                  icon: const Icon(
                    FontAwesomeIcons.circlePlus,
                    color: kPrimaryColor,
                    size: 32,
                  ),
                  actionButton: true,
                  activeColor: activeColor,
                  inactiveColor: inactiveColor,
                  textAlign: TextAlign.center,
                ),

                // Reports tab
                BottomNavyBarItem(
                  icon: const Icon(
                    Icons.bar_chart_rounded,
                  ),
                  title: LocaleKeys.the_reports.tr(),
                  activeColor: activeColor,
                  inactiveColor: inactiveColor,
                  textAlign: TextAlign.center,
                ),

                // Lists tab
                BottomNavyBarItem(
                  icon: Stack(
                    children: <Widget>[
                      (!user.role.isAdmin && user.imgUrl.isBlank) ||
                              (user.role.isAdmin && salon.imagePath.isBlank)
                          ? const Icon(
                              Icons.person,
                            )
                          : CircleAvatar(
                              radius: 12,
                              backgroundColor: kWhiteColor100,
                              backgroundImage: CachedNetworkImageProvider(
                                user.role.isAdmin
                                    ? salon.imagePath ?? ''
                                    : user.imgUrl ?? '',
                              ),
                            ),

                      // Tag for owner or supervisor
                      if (user.role.isNotSpecialist)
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
                            child: Center(
                              child: Image.asset(
                                user.role.isAdmin
                                    ? AppStrings.ownerIcon
                                    : AppStrings.supervisorIcon,
                                height: 10,
                                width: 10,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  title: LocaleKeys.the_list.tr(),
                  activeColor: activeColor,
                  inactiveColor: inactiveColor,
                  textAlign: TextAlign.center,
                ),
              ],
            ),

            // Demo mode banner
            if (salon.status.isDemo || salon.status.isSubscriptionExpired)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: kYellow.withOpacity(0.07),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    const Icon(
                      Icons.info_outline,
                      color: kYellow,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      salon.status.isSubscriptionExpired
                          ? LocaleKeys.the_subscription_has_been_expired.tr()
                          : LocaleKeys.you_are_in_demo_mode.tr(),
                      style: const TextStyle(
                        color: kYellow,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),

                    // Contact us button
                    GestureDetector(
                      onTap: () {
                        launchUrl(
                          Uri.parse(AppStrings.whatsappContactUrl),
                          mode: LaunchMode.externalApplication,
                        );
                      },
                      child: Text(
                        LocaleKeys.contact_us.tr(),
                        style: textTheme.titleSmall?.copyWith(
                          color: kPrimaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
