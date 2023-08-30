import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../helper/direction_helper.dart';

class CircleAvatarCard extends StatelessWidget {
  final String? imageURL;
  final Widget title;
  final Widget? subtitle;
  final bool selected;

  const CircleAvatarCard(
      {Key? key,
      required this.imageURL,
      required this.title,
      required this.selected,
      this.subtitle})
      : super(key: key);

  final cardConstraints = const BoxConstraints(minWidth: 130);

  @override
  Widget build(BuildContext context) {
    final isLTR = Directionality.of(context) == TextDirection.ltr;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
      child: Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                width: 1.6, color: selected ? kPrimaryColor : kGrayColor)),
        constraints: cardConstraints,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(6.0),
            constraints: cardConstraints,
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Stack(
                      alignment:
                          isLTR ? Alignment.bottomRight : Alignment.bottomLeft,
                      children: [
                        Center(
                          child: CircleAvatar(
                            radius: 20.0,
                            backgroundImage: imageURL != null
                                ? CachedNetworkImageProvider(imageURL!)
                                : personPlaceholder.image,
                            backgroundColor: kPrimaryColorBrighter,
                          ),
                        ),
                        Align(
                          alignment: isLTR
                              ? Alignment.bottomRight
                              : Alignment.bottomLeft,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 6,
                                  backgroundColor: selected
                                      ? null
                                      : kGrayColor.withOpacity(0.5),
                                  child: const CircleAvatar(
                                      radius: 4.0,
                                      backgroundColor: kPrimaryColorBrighter),
                                ),
                                if (selected)
                                  const Icon(
                                    Icons.check_circle,
                                    size: 12,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      width: kDefaultPadding / 3,
                    ),
                    title,
                  ],
                ),
                if (subtitle != null)
                  Row(
                    children: [
                      const SizedBox(
                        width: kDefaultPadding / 3,
                      ),
                      subtitle!,
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
