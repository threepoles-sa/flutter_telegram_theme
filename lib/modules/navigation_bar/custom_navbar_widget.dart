import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get_it/get_it.dart';

import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/navigation_bar/custom_animated_bottom_bar.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';

class CustomSalonNavBarWidget extends StatelessWidget {
  final TabsRouter pageController;
  final int currentIndex;
  final Function(int newIndex)? onChanged;

  const CustomSalonNavBarWidget({
    required this.currentIndex,
    required this.pageController,
    this.onChanged,
    super.key,
  });

  void _updateIndex(int index) {
    onChanged?.call(index);
    pageController.setActiveIndex(index > 1 ? index - 1 : index);
  }

  @override
  Widget build(BuildContext context) {
    final StackRouter appRouter = context.appRouter;
    const Color inactiveColor = kDarkWhiteColor;
    const Color activeColor = kPrimaryColor;
    final bool isRtl = context.isRtl;

    final AppServices appServices = GetIt.I<AppServices>();
    final User user = appServices.user!;
    final Salon salon = appServices.salon!;

    return CustomAnimatedBottomBar(
      containerHeight: 64,
      backgroundColor: Colors.white,
      selectedIndex: currentIndex,
      showElevation: false,
      decoration: kContainerDecoration.copyWith(
        borderRadius: BorderRadius.zero,
      ),
      curve: Curves.easeIn,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      animationDuration: const Duration(milliseconds: 200),
      onActionItemSelected: () {
        if (!appServices.isDemoActionAccessible(
          context: context,
          showSheet: true,
          action: DemoAction.addReservation,
        )) {
          return null;
        } else if (!salon.isInDemoMode &&
            !appServices.isSubscriptionActivated(context: context)) {
          return null;
        }
        _updateIndex(0);
        return appRouter.push(
          NewReservationRoute(
            onReservationCreated: (Reservation? value) {
              if (GetIt.I.isRegistered<ReservationManagementCubit>()) {
                GetIt.I<ReservationManagementCubit>().addReservation(value!);
              }
            },
          ),
        );
      },

      // If the current index is the same as the selected index, then go back to the root if there is a child.
      onItemSelected: (int index) {
        if (index == currentIndex) {
          if (pageController.canPop()) {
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
                      (user.role.isAdmin &&
                          (appServices.salon?.imagePath.isBlank ?? false))
                  ? const Icon(
                      Icons.person,
                    )
                  : CircleAvatar(
                      radius: 12,
                      backgroundColor: kWhiteColor100,
                      backgroundImage: CachedNetworkImageProvider(
                        user.role.isAdmin
                            ? appServices.salon?.imagePath ?? ''
                            : user.imgUrl ?? '',
                      ),
                    ),

              // Tag for owner or supervisor
              if (user.role.isAdmin || user.role.isSupervisor)
                Positioned(
                  // right: -10,
                  // width: 30,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    transform:
                        Matrix4.translationValues(isRtl ? 8 : -8, 0.0, 0.0),
                    decoration: const BoxDecoration(
                      color: kWhiteColor,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Image.asset(
                        !user.role.isSpecialist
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
    );
  }
}
