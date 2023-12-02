import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/specialist.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/custom_animated_bottom_bar.dart';

class CustomSalonNavBarWidget extends StatelessWidget {
  final Specialist? specialist;
  final Salon? salon;
  final PageController pageController;
  final String accountImageUrl;
  int currentIndex;
  late final bool isUserSpecialist;

  CustomSalonNavBarWidget({
    super.key,
    required this.currentIndex,
    required this.pageController,
    required this.accountImageUrl,
    this.specialist,
    this.salon,
  }) {
    isUserSpecialist = specialist != null;
  }

  Widget? getAccountImage() => isUserSpecialist
      ? specialist?.imageUrl != null
          ? CachedNetworkImage(
              imageUrl: specialist!.imageUrl!,
              imageBuilder: (
                BuildContext context,
                ImageProvider<Object> imageProvider,
              ) =>
                  CircleAvatar(
                backgroundImage: imageProvider,
              ),
            )
          : null
      : salon!.imagePath.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: salon!.imagePath,
              imageBuilder: (
                BuildContext context,
                ImageProvider<Object> imageProvider,
              ) =>
                  CircleAvatar(
                backgroundImage: imageProvider,
              ),
            )
          : null;

  @override
  Widget build(BuildContext context) {
    const Color inactiveColor = kBlackColor;
    const Color activeColor = kPrimaryColor;

    return CustomAnimatedBottomBar(
      containerHeight: 53,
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
        BottomNavyBarItem(
          icon: Icon(isUserSpecialist ? Icons.person : Icons.store_rounded),
          salonImage: getAccountImage(),
          title: Text(LocaleKeys.the_account.tr()),
          activeColor: activeColor,
          inactiveColor: inactiveColor,
          textAlign: TextAlign.center,
        ),
        BottomNavyBarItem(
          icon: const Icon(Icons.history),
          title: Text(LocaleKeys.history.tr()),
          activeColor: activeColor,
          inactiveColor: inactiveColor,
          textAlign: TextAlign.center,
        ),
        BottomNavyBarItem(
          icon: const Icon(Icons.emoji_people),
          title: Text(LocaleKeys.appointments.tr()),
          activeColor: activeColor,
          inactiveColor: inactiveColor,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
