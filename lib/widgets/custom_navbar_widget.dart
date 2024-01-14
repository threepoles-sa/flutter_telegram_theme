import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/custom_animated_bottom_bar.dart';

class CustomSalonNavBarWidget extends StatelessWidget {
  final PageController pageController;
  int currentIndex;
  late final bool isUserSpecialist;

  CustomSalonNavBarWidget({
    required this.currentIndex,
    required this.pageController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    const Color inactiveColor = kDarkWhiteColor;
    const Color activeColor = kPrimaryColor;
    const Color activeTextColor = kBlackColor;

    return CustomAnimatedBottomBar(
      containerHeight: 64,
      backgroundColor: Colors.white,
      selectedIndex: currentIndex,
      showElevation: true,
      itemCornerRadius: 16,
      decoration: kContainerDecoration.copyWith(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      curve: Curves.easeIn,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      animationDuration: const Duration(milliseconds: 200),
      onItemSelected: (int index) {
        // final navController = Get.find<NavContainerSalonController>();
        if (index == 0 &&
            // navController.navigatorDepth > 0 &&
            currentIndex == index) {
          // navController.backToHomePage();
        }
        currentIndex = index;
        pageController.jumpToPage(index);
      },
      // onActionItemSelected: () {
      //     Get.toNamed(Routes.SCAN_QR);
      // },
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
          icon: const Icon(Icons.emoji_people),
          title: LocaleKeys.appointments.tr(),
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
