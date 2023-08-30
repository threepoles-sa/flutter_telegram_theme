import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

import '../../constants/app_constants.dart';

class CustomAnimatedBottomBar extends StatelessWidget {
  CustomAnimatedBottomBar({
    Key? key,
    this.selectedIndex = 0,
    this.showElevation = true,
    this.iconSize = 24,
    this.backgroundColor,
    this.itemCornerRadius = 50,
    this.containerHeight = 56,
    this.animationDuration = const Duration(milliseconds: 270),
    this.mainAxisAlignment = MainAxisAlignment.spaceBetween,
    required this.items,
    required this.onItemSelected,
    this.curve = Curves.linear,
    this.onActionItemSelected,
    this.decoration,
  })  : assert(items.length >= 2 && items.length <= 5),
        super(key: key);

  final int selectedIndex;
  final double iconSize;
  final Color? backgroundColor;
  final bool showElevation;
  final Duration animationDuration;
  final List<BottomNavyBarItem> items;
  final ValueChanged<int> onItemSelected;
  final Function()? onActionItemSelected;
  final MainAxisAlignment mainAxisAlignment;
  final double itemCornerRadius;
  final double containerHeight;
  final Curve curve;
  final Decoration? decoration;

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? Theme.of(context).bottomAppBarColor;

    return Material(
      elevation: showElevation ? 10 : 0,
      shadowColor: kPrimaryColor,
      color: Colors.transparent,
      child: Container(
        decoration: decoration,
        width: double.infinity,
        height: containerHeight,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        child: Row(
          mainAxisAlignment: mainAxisAlignment,
          children: items.map((item) {
            var index = items.indexOf(item);
            return GestureDetector(
              onTap: () => item.actionButton
                  ? onActionItemSelected!()
                  : onItemSelected(index),
              child: Container(
                alignment: Alignment.center,
                child: _ItemWidget(
                  isActionButton: item.actionButton,
                  item: item,
                  iconSize: iconSize,
                  isSelected: index == selectedIndex,
                  backgroundColor: bgColor,
                  salonImage: item.salonImage,
                  itemCornerRadius: itemCornerRadius,
                  animationDuration: animationDuration,
                  curve: curve,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _ItemWidget extends StatelessWidget {
  final double iconSize;
  final bool isActionButton;
  final bool isSelected;
  final BottomNavyBarItem item;
  final Color backgroundColor;
  final double itemCornerRadius;
  final Duration animationDuration;
  final Curve curve;
  final Widget? salonImage;

  const _ItemWidget({
    Key? key,
    required this.item,
    required this.isSelected,
    required this.backgroundColor,
    required this.animationDuration,
    required this.itemCornerRadius,
    required this.iconSize,
    this.curve = Curves.linear,
    this.salonImage,
    required this.isActionButton,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return isActionButton
        ? Semantics(
            container: true,
            selected: true,
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(
                  Radius.circular(12),
                ),
                color: kPrimaryColor,
              ),
              width: 70,
              height: 70,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  salonImage == null
                      ? IconTheme(
                          data: IconThemeData(
                            size: iconSize + 8,
                            color: Colors.white,
                          ),
                          child: item.icon,
                        )
                      : salonImage as Widget,
                ],
              ),
            ),
          )
        : Semantics(
            container: true,
            selected: isSelected,
            child: AnimatedContainer(
              width: isSelected ? 110 : 50,
              height: 40,
              duration: animationDuration,
              curve: curve,
              decoration: BoxDecoration(
                color: isSelected
                    ? item.activeColor.withOpacity(0.2)
                    : backgroundColor,
                borderRadius: BorderRadius.circular(itemCornerRadius),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                child: Container(
                  width: isSelected ? 110 : 50,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      salonImage == null
                          ? IconTheme(
                              data: IconThemeData(
                                size: iconSize,
                                color: isSelected
                                    ? item.activeColor.withOpacity(1)
                                    : item.inactiveColor ?? item.activeColor,
                              ),
                              child: item.icon,
                            )
                          : Expanded(flex: 1, child: salonImage as Widget),
                      if (isSelected)
                        // if (false)
                        Expanded(
                          flex: 3,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: DefaultTextStyle.merge(
                              style: TextStyle(
                                color: item.activeColor,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              textAlign: item.textAlign,
                              child: item.title,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
  }
}

class BottomNavyBarItem {
  final Widget icon;
  final bool actionButton;
  final Widget title;
  final Color activeColor;
  final Color? inactiveColor;
  final TextAlign? textAlign;
  final Widget? salonImage;

  BottomNavyBarItem(
      {this.actionButton = false,
      required this.icon,
      required this.title,
      this.activeColor = Colors.blue,
      this.textAlign,
      this.inactiveColor,
      this.salonImage});
}
