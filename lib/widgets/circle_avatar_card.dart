import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../constants/app_constants.dart';

class CircleAvatarCard extends StatelessWidget {
  final String? imageURL;
  final Widget title;
  final Widget? subtitle;
  final bool selected;
  final int index;
  final Function()? onTab;

  const CircleAvatarCard(
      {Key? key,
      required this.index,
      required this.imageURL,
      required this.title,
      required this.selected,
      this.subtitle,
      this.onTab})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTab,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        child: Material(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                  width: 1.6, color: selected ? kPrimaryColor : kGrayColor)),
          shadowColor: kPrimaryColor,
          elevation: 0,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 30.0,
                      backgroundImage: imageURL != null
                          ? CachedNetworkImageProvider(imageURL!)
                          : personPlaceholder.image,
                      backgroundColor: kPrimaryColorBrighter,
                    ),
                    const SizedBox(
                      height: kDefaultPadding / 3,
                    ),
                    title,
                    if (subtitle != null)
                      Column(
                        children: [
                          const SizedBox(
                            height: kDefaultPadding / 3,
                          ),
                          subtitle!,
                        ],
                      ),
                  ],
                ),
              ),
              Align(
                alignment: Directionality.of(context) == TextDirection.ltr
                    ? Alignment.bottomRight
                    : Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const CircleAvatar(
                          radius: 10.0, backgroundColor: kPrimaryColorBrighter),
                      if (selected)
                        const Icon(
                          Icons.check_circle,
                          size: 18,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
