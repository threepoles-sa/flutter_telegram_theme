import 'package:flutter/material.dart';

import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class CustomListTile extends StatelessWidget {
  final bool selected;
  final bool selectable;
  final Widget? leading;
  final Widget? topCorner;
  final Widget? trailing;
  final Widget? title;
  final Widget? subTitle1;
  final Widget? subTitle2;
  final Function()? onPress;
  final double elevation;
  final Color? elevationColor;
  final int? leadingFlex;
  final int? titleFlex;
  final double? leadingHeight;
  final double? leadingWidth;
  final double? titleHeight;
  final double? trailingHeight;
  final double? trailingWidth;
  final double? trailingMargin;
  final EdgeInsets? padding;
  final EdgeInsets? leadingPadding;
  final EdgeInsets? titlePadding;
  final BorderRadius? borderRadius;
  final TextDirection? textDirection;
  final TextStyle? titleTextStyle;
  final TextStyle? subTitleTextStyle;
  final Color? borderColor;
  final Color? backgroundColor;
  final ImageProvider<Object>? image;
  final Alignment? titleAlignment;

  const CustomListTile({
    super.key,
    this.leading,
    this.trailing,
    this.title,
    this.subTitle1,
    this.onPress,
    this.elevation = 0,
    this.padding,
    this.borderRadius,
    this.textDirection,
    this.titlePadding,
    this.titleTextStyle,
    this.subTitleTextStyle,
    this.elevationColor,
    this.leadingHeight,
    this.leadingWidth,
    this.titleHeight,
    this.trailingHeight,
    this.trailingWidth,
    this.subTitle2,
    this.selected = false,
    this.selectable = true,
    this.leadingFlex,
    this.titleFlex,
    this.trailingMargin,
    this.topCorner,
    this.borderColor,
    this.backgroundColor,
    this.leadingPadding,
    this.image,
    this.titleAlignment,
  });

  @override
  Widget build(BuildContext context) {
    TextDirection? defaultTextDirection = Directionality.of(context);
    final bool isLtr = context.isLtr;
    if (textDirection != null) {
      defaultTextDirection = textDirection;
    }

    return selectable
        ? Directionality(
            textDirection: defaultTextDirection ?? TextDirection.ltr,
            child: GestureDetector(
              onTap: onPress ?? () {},
              child: Padding(
                padding: padding ?? const EdgeInsets.all(8.0),
                child: Material(
                  color: backgroundColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: selected ? kPrimaryColor : kCardBorderColor,
                    ),
                  ),
                  elevation: elevation,
                  shadowColor: elevationColor ?? Colors.transparent,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(
                        flex: 1,
                        child: Stack(
                          alignment: defaultTextDirection == TextDirection.ltr
                              ? Alignment.bottomRight
                              : Alignment.bottomLeft,
                          children: <Widget>[
                            if (image != null)
                              Container(
                                padding: const EdgeInsets.all(0),
                                // height: leadingHeight ?? 70,
                                constraints: BoxConstraints(
                                  maxHeight: leadingHeight ?? 120,
                                  minHeight: leadingHeight ?? 50,
                                  minWidth: double.infinity,
                                ),
                                // height: leadingHeight ?? 100,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.horizontal(
                                    left: isLtr
                                        ? const Radius.circular(18)
                                        : Radius.zero,
                                    right: isLtr
                                        ? Radius.zero
                                        : const Radius.circular(18),
                                  ),
                                  child: Container(
                                    width: 100,
                                    decoration: BoxDecoration(
                                      image: DecorationImage(
                                        image: image!, // <-- BACKGROUND IMAGE
                                        colorFilter:
                                            kImageDecorationColorFilter,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            if (leading != null)
                              Container(
                                padding: leadingPadding ??
                                    const EdgeInsets.all(kDefaultPadding / 4),
                                constraints: BoxConstraints(
                                  maxHeight: leadingHeight ?? 120,
                                  minHeight: leadingHeight ?? 50,
                                ),
                                // height: leadingHeight ?? 100,
                                child: ClipRRect(
                                  borderRadius:
                                      borderRadius ?? BorderRadius.circular(16),
                                  child: leading!,
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3.0),
                              child: Stack(
                                alignment: Alignment.center,
                                children: <Widget>[
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: selected
                                        ? null
                                        : kGrayColor.withOpacity(0.5),
                                    child: const CircleAvatar(
                                      radius: 10.0,
                                      backgroundColor: kPrimaryColorBrighter,
                                    ),
                                  ),
                                  if (selected)
                                    const Icon(
                                      Icons.check_circle,
                                      size: 25,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: titleFlex ?? 4,
                        child: Stack(
                          alignment: titleAlignment ?? Alignment.center,
                          children: <Widget>[
                            Padding(
                              padding:
                                  titlePadding ?? const EdgeInsets.all(12.0),
                              child: SizedBox(
                                height: titleHeight ??
                                    (leadingHeight != null
                                        ? leadingHeight! / 2 + 16
                                        : 70),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    if (title != null)
                                      Expanded(
                                        child: DefaultTextStyle(
                                          style: titleTextStyle ??
                                              const TextStyle(
                                                color: kBlackColor,
                                                fontSize: 16,
                                              ),
                                          child: title!,
                                        ),
                                      ),
                                    if (subTitle1 != null)
                                      DefaultTextStyle(
                                        style: subTitleTextStyle ??
                                            TextStyle(
                                              color:
                                                  kBlackColor.withOpacity(0.66),
                                            ),
                                        child: Row(
                                          children: <Widget>[
                                            Expanded(child: subTitle1!),
                                          ],
                                        ),
                                      ),
                                    if (subTitle2 != null)
                                      DefaultTextStyle(
                                        style: subTitleTextStyle ??
                                            TextStyle(
                                              color:
                                                  kBlackColor.withOpacity(0.66),
                                            ),
                                        child: Row(
                                          children: <Widget>[
                                            Expanded(child: subTitle2!),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            if (trailing != null)
                              defaultTextDirection == TextDirection.rtl
                                  ? Positioned(
                                      left: trailingMargin ?? 16,
                                      // top: 16,
                                      child: DefaultTextStyle(
                                        style: titleTextStyle ??
                                            const TextStyle(
                                              color: kBlackColor,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                        child: trailing!,
                                      ),
                                    )
                                  : Positioned(
                                      right: trailingMargin ?? 16,
                                      // top: 16,
                                      child: DefaultTextStyle(
                                        style: titleTextStyle ??
                                            const TextStyle(
                                              color: kBlackColor,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                        child: trailing!,
                                      ),
                                    ),
                            if (topCorner != null)
                              defaultTextDirection == TextDirection.rtl
                                  ? Positioned(
                                      left: 0,
                                      top: 0,
                                      child: DefaultTextStyle(
                                        style: titleTextStyle ??
                                            const TextStyle(
                                              color: kBlackColor,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                        child: topCorner!,
                                      ),
                                    )
                                  : Positioned(
                                      right: 0,
                                      top: 0,
                                      child: DefaultTextStyle(
                                        style: titleTextStyle ??
                                            const TextStyle(
                                              color: kBlackColor,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                        child: topCorner!,
                                      ),
                                    ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
        : Directionality(
            textDirection: defaultTextDirection ?? TextDirection.ltr,
            child: GestureDetector(
              onTap: onPress ?? () {},
              child: Padding(
                padding: padding ?? const EdgeInsets.all(8.0),
                child: Material(
                  color: backgroundColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: borderColor ?? kCardBorderColor),
                  ),
                  elevation: elevation,
                  shadowColor: elevationColor ?? Colors.transparent,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      if (image != null)
                        Expanded(
                          flex: 1,
                          child: Container(
                            padding: const EdgeInsets.all(0),
                            // height: leadingHeight ?? 70,
                            constraints: BoxConstraints(
                              maxHeight: leadingHeight ?? 120,
                              minHeight: leadingHeight ?? 50,
                            ),
                            // height: leadingHeight ?? 100,
                            child: ClipRRect(
                              borderRadius: BorderRadius.horizontal(
                                left: isLtr
                                    ? const Radius.circular(18)
                                    : Radius.zero,
                                right: isLtr
                                    ? Radius.zero
                                    : const Radius.circular(18),
                              ),
                              child: Container(
                                width: 100,
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: image!, // <-- BACKGROUND IMAGE
                                    colorFilter: kImageDecorationColorFilter,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (leading != null)
                        Expanded(
                          flex: leadingFlex ?? 2,
                          child: Stack(
                            alignment: defaultTextDirection == TextDirection.ltr
                                ? Alignment.bottomRight
                                : Alignment.bottomCenter,
                            children: <Widget>[
                              Container(
                                padding: leadingPadding ??
                                    const EdgeInsets.all(kDefaultPadding / 4),
                                // height: leadingHeight ?? 70,
                                constraints: BoxConstraints(
                                  maxHeight: leadingHeight ?? 120,
                                  minHeight: leadingHeight ?? 50,
                                ),
                                // height: leadingHeight ?? 100,
                                child: ClipRRect(
                                  borderRadius:
                                      borderRadius ?? BorderRadius.circular(16),
                                  child: leading!,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Expanded(
                        flex: titleFlex ?? 4,
                        child: Stack(
                          alignment: titleAlignment ?? Alignment.center,
                          children: <Widget>[
                            Padding(
                              padding:
                                  titlePadding ?? const EdgeInsets.all(12.0),
                              child: SizedBox(
                                height: titleHeight ??
                                    (leadingHeight != null
                                        ? leadingHeight! / 2 + 16
                                        : 70),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    if (title != null)
                                      Expanded(
                                        child: DefaultTextStyle(
                                          style: titleTextStyle ??
                                              const TextStyle(
                                                color: kBlackColor,
                                                fontSize: 16,
                                              ),
                                          child: Row(
                                            children: <Widget>[
                                              title!,
                                            ],
                                          ),
                                        ),
                                      ),
                                    if (subTitle1 != null)
                                      DefaultTextStyle(
                                        style: subTitleTextStyle ??
                                            TextStyle(
                                              color:
                                                  kBlackColor.withOpacity(0.66),
                                            ),
                                        child: Row(
                                          children: <Widget>[
                                            Expanded(child: subTitle1!),
                                          ],
                                        ),
                                      ),
                                    if (subTitle2 != null)
                                      DefaultTextStyle(
                                        style: subTitleTextStyle ??
                                            TextStyle(
                                              color:
                                                  kBlackColor.withOpacity(0.66),
                                            ),
                                        child: Row(
                                          children: <Widget>[
                                            Expanded(child: subTitle2!),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            if (trailing != null)
                              defaultTextDirection == TextDirection.rtl
                                  ? Positioned(
                                      left: trailingMargin ?? 16,
                                      // top: 16,
                                      child: DefaultTextStyle(
                                        style: titleTextStyle ??
                                            const TextStyle(
                                              color: kBlackColor,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                        child: trailing!,
                                      ),
                                    )
                                  : Positioned(
                                      right: trailingMargin ?? 16,
                                      // top: 16,
                                      child: DefaultTextStyle(
                                        style: titleTextStyle ??
                                            const TextStyle(
                                              color: kBlackColor,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                        child: trailing!,
                                      ),
                                    ),
                            if (topCorner != null)
                              defaultTextDirection == TextDirection.rtl
                                  ? Positioned(
                                      left: 0,
                                      top: 0,
                                      child: DefaultTextStyle(
                                        style: titleTextStyle ??
                                            const TextStyle(
                                              color: kBlackColor,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                        child: topCorner!,
                                      ),
                                    )
                                  : Positioned(
                                      right: 0,
                                      top: 0,
                                      child: DefaultTextStyle(
                                        style: titleTextStyle ??
                                            const TextStyle(
                                              color: kBlackColor,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                        child: topCorner!,
                                      ),
                                    ),
                          ],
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
