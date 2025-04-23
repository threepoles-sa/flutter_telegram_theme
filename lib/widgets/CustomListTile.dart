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
  final double? leadingHeight;
  final double? leadingWidth;
  final double? titleHeight;
  final double? trailingHeight;
  final double? trailingWidth;
  final double? trailingMargin;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? leadingPadding;
  final EdgeInsetsGeometry? titlePadding;
  final BorderRadius? borderRadius;
  final TextDirection? textDirection;
  final TextStyle? titleTextStyle;
  final TextStyle? subTitleTextStyle;
  final Color borderColor;
  final Color? backgroundColor;
  final ImageProvider<Object>? image;

  // is widget at the bottom of the [image].
  final Widget? imageWidget;
  final Alignment? titleAlignment;

  const CustomListTile({
    super.key,
    this.leading,
    this.trailing,
    this.title,
    this.subTitle1,
    this.onPress,
    this.elevation = 0,
    this.padding = const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 8,
    ),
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
    this.trailingMargin,
    this.topCorner,
    this.borderColor = kCardBorderColor,
    this.backgroundColor = kWhiteColor,
    this.leadingPadding,
    this.image,
    this.imageWidget,
    this.titleAlignment,
  });

  @override
  Widget build(BuildContext context) {
    final TextDirection textDirection = context.direction;
    final bool isLtr = context.isLtr;

    return selectable
        ? Directionality(
            textDirection: textDirection,
            child: GestureDetector(
              onTap: onPress ?? () {},
              child: Padding(
                padding: padding,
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
                          alignment: textDirection == TextDirection.ltr
                              ? Alignment.bottomRight
                              : Alignment.bottomLeft,
                          children: <Widget>[
                            if (image != null)
                              Stack(
                                children: <Widget>[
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
                                            image:
                                                image!, // <-- BACKGROUND IMAGE
                                            colorFilter:
                                                kImageDecorationColorFilter,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (imageWidget != null)
                                    Align(
                                      alignment: Alignment.bottomCenter,
                                      child: imageWidget!,
                                    ),
                                ],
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
                      Flexible(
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
                              textDirection == TextDirection.rtl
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
                              textDirection == TextDirection.rtl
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
            textDirection: textDirection,
            child: GestureDetector(
              onTap: onPress ?? () {},
              child: Padding(
                padding: padding,
                child: Material(
                  color: backgroundColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: kDefaultRadius,
                    side: BorderSide(color: borderColor),
                  ),
                  elevation: elevation,
                  shadowColor: elevationColor ?? Colors.transparent,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      if (image != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 8.0),
                          child: Stack(
                            children: <Widget>[
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: kWhiteColor200,
                                backgroundImage: image!,
                              ),
                              if (imageWidget != null)
                                Positioned(
                                  bottom: -4,
                                  left: 16,
                                  right: 16,
                                  child: imageWidget!,
                                ),
                            ],
                          ),
                        ),
                      if (leading != null)
                        Flexible(
                          child: Stack(
                            alignment: textDirection == TextDirection.ltr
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
                      Flexible(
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
                              textDirection == TextDirection.rtl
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
                              textDirection == TextDirection.rtl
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
