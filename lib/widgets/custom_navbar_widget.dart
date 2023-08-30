import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import 'custom_animated_bottom_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CustomSalonNavBarWidget extends StatelessWidget {
  int currentIndex;
  final String accountImageUrl;
  final bool isUserSpecialist;
  final PageController pageController;

  CustomSalonNavBarWidget(
      {Key? key,
      required this.currentIndex,
      required this.pageController,
      required this.accountImageUrl,
      required this.isUserSpecialist})
      : super(key: key);

  Widget? getAccountImage() {
    return accountImageUrl.isNotEmpty
        ? CachedNetworkImage(
            imageUrl: accountImageUrl,
            imageBuilder: (context, imageProvider) => CircleAvatar(
                  backgroundImage: imageProvider,
                ))
        : null;
  }

  @override
  Widget build(BuildContext context) {
    const _inactiveColor = kBlackColor;
    const _activeColor = kPrimaryColor;

    return CustomAnimatedBottomBar(
      containerHeight: 53,
      backgroundColor: Colors.white,
      selectedIndex: currentIndex,
      showElevation: true,
      itemCornerRadius: 16,
      decoration: kContainerDecoration.copyWith(
        borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(10), topRight: Radius.circular(10)),
      ),
      curve: Curves.easeIn,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      animationDuration: const Duration(milliseconds: 200),
      onItemSelected: (index) {
        currentIndex = index;
        pageController.jumpToPage(index);
      },
      items: <BottomNavyBarItem>[
        BottomNavyBarItem(
          icon: Icon(isUserSpecialist ? Icons.person : Icons.store_rounded),
          salonImage: getAccountImage(),
          title: Text(AppLocalizations.of(context).the_account),
          activeColor: _activeColor,
          inactiveColor: _inactiveColor,
          textAlign: TextAlign.center,
        ),
        BottomNavyBarItem(
          icon: const Icon(Icons.history),
          title: Text(AppLocalizations.of(context).history),
          activeColor: _activeColor,
          inactiveColor: _inactiveColor,
          textAlign: TextAlign.center,
        ),
        BottomNavyBarItem(
          icon: const Icon(Icons.emoji_people),
          title: Text(AppLocalizations.of(context).appointments),
          activeColor: _activeColor,
          inactiveColor: _inactiveColor,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
