import 'package:flutter/material.dart';

import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

@immutable
class CustomAnimatedBottomBar extends StatelessWidget {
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

  const CustomAnimatedBottomBar({
    required this.items,
    required this.onItemSelected,
    super.key,
    this.selectedIndex = 0,
    this.showElevation = true,
    this.iconSize = 24,
    this.backgroundColor,
    this.itemCornerRadius = 50,
    this.containerHeight = 60,
    this.animationDuration = const Duration(milliseconds: 270),
    this.mainAxisAlignment = MainAxisAlignment.spaceBetween,
    this.curve = Curves.linear,
    this.onActionItemSelected,
    this.decoration,
  }) : assert(items.length >= 2 && items.length <= 5);

  @override
  Widget build(BuildContext context) {
    final Color bgColor =
        backgroundColor ??
        context.appTheme.bottomAppBarTheme.color ??
        Colors.white;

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
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: mainAxisAlignment,
          children: items.map((BottomNavyBarItem item) {
            int index = items.indexOf(item);
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => item.actionButton
                    ? onActionItemSelected!()
                    : onItemSelected(index),
                child: Container(
                  alignment: Alignment.center,
                  child: ItemWidget(
                    isActionButton: item.actionButton,
                    item: item,
                    iconSize: iconSize,
                    isSelected: index == selectedIndex,
                    backgroundColor: bgColor,
                    itemCornerRadius: itemCornerRadius,
                    animationDuration: animationDuration,
                    curve: curve,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class ItemWidget extends StatelessWidget {
  final double iconSize;
  final bool isActionButton;
  final bool isSelected;
  final BottomNavyBarItem item;
  final Color backgroundColor;
  final double itemCornerRadius;
  final Duration animationDuration;
  final Curve curve;

  // final Widget? salonImage;

  const ItemWidget({
    required this.item,
    required this.isSelected,
    required this.backgroundColor,
    required this.animationDuration,
    required this.itemCornerRadius,
    required this.iconSize,
    required this.isActionButton,
    super.key,
    this.curve = Curves.linear,
    // this.salonImage,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextStyle titleStyle =
        appTheme.textTheme.bodyMedium?.copyWith(
          color: isSelected
              ? kBlackColor
              : item.inactiveColor ?? item.activeColor,
        ) ??
        TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: isSelected
              ? kBlackColor
              : item.inactiveColor ?? item.activeColor,
        );

    return isActionButton
        ? Semantics(
            container: true,
            selected: false,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                // Icon
                IconTheme(
                  data: IconThemeData(size: iconSize + 8, color: kBlackColor),
                  child: item.icon,
                ),

                // Title
                if (item.title != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      item.title!,
                      style: titleStyle.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      textAlign: item.textAlign,
                    ),
                  ),
              ],
            ),
          )
        : Semantics(
            container: true,
            selected: isSelected,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  IconTheme(
                    data: IconThemeData(
                      size: iconSize,
                      color: isSelected
                          ? item.activeColor
                          : item.inactiveColor ?? item.activeColor,
                    ),
                    child: item.icon,
                  ),
                  if (item.title != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        item.title!,
                        style: titleStyle,
                        maxLines: 1,
                        textAlign: item.textAlign,
                      ),
                    ),
                ],
              ),
            ),
          );
  }
}

class BottomNavyBarItem {
  final Widget icon;
  final bool actionButton;
  final String? title;
  final Color activeColor;
  final Color? inactiveColor;
  final TextAlign? textAlign;
  final Widget? salonImage;

  BottomNavyBarItem({
    required this.icon,
    this.title,
    this.actionButton = false,
    this.activeColor = Colors.blue,
    this.textAlign,
    this.inactiveColor,
    this.salonImage,
  });
}
