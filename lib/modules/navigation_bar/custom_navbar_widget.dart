import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/navigation_bar/custom_animated_bottom_bar.dart';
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
    final StackRouter router = context.appRouter;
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
        _updateIndex(0);
        return router.push(const NewReservationRoute());
      },

      // If the current index is the same as the selected index, then go back to the root if there is a child.
      onItemSelected: (int index) async => index == currentIndex
          ? await appRouter.popTop()
          : _updateIndex(index),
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
          icon: const Icon(Icons.more_horiz),
          title: LocaleKeys.the_list.tr(),
          activeColor: activeColor,
          inactiveColor: inactiveColor,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
