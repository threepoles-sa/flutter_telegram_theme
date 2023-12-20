import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class VerticalCircleAvatarCard extends StatelessWidget {
  final String? imageURL;
  final Widget title;
  final Widget? subtitle;
  final bool selected;
  final bool isSelectable;
  final Function? onTap;

  const VerticalCircleAvatarCard({
    required this.imageURL,
    required this.title,
    required this.selected,
    super.key,
    this.subtitle,
    this.isSelectable = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const double width = 110;
    const BoxConstraints cardConstraints =
        BoxConstraints(minHeight: width, maxWidth: width, minWidth: width);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap as void Function()?,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            width: 1.6,
            color: selected ? kPrimaryColor : kGrayColor,
          ),
        ),
        constraints: cardConstraints,
        child: Center(
          child: Container(
            height: width * 1.66,
            padding: const EdgeInsets.all(6.0),
            constraints: cardConstraints,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Spacer(
                  flex: 3,
                ),
                Center(
                  child: CircleAvatar(
                    radius: 30.0,
                    backgroundImage: imageURL != null
                        ? CachedNetworkImageProvider(imageURL!)
                        : kPersonPlaceholder.image,
                    backgroundColor: kPrimaryColorBrighter,
                    child: Align(
                      alignment: context.direction == TextDirection.ltr
                          ? Alignment.bottomRight
                          : Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: isSelectable
                            ? Stack(
                                children: <Widget>[
                                  CircleAvatar(
                                    radius: 6,
                                    backgroundColor: selected
                                        ? null
                                        : kGrayColor.withOpacity(0.5),
                                    child: const CircleAvatar(
                                      radius: 4.0,
                                      backgroundColor: kPrimaryColorBrighter,
                                    ),
                                  ),
                                  if (selected)
                                    const Icon(
                                      Icons.check_circle,
                                      size: 12,
                                      color: kPrimaryColor,
                                    ),
                                ],
                              )
                            : kEmptyWidget,
                      ),
                    ),
                  ),
                ),
                const Spacer(
                  flex: 1,
                ),
                Center(child: title),
                const Spacer(
                  flex: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
