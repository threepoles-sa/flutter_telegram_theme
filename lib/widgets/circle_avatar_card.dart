import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class CircleAvatarCard extends StatelessWidget {
  final String? imageURL;
  final Widget title;
  final Widget? subtitle;
  final bool selected;

  const CircleAvatarCard({
    required this.imageURL,
    required this.title,
    required this.selected,
    super.key,
    this.subtitle,
  });

  final BoxConstraints cardConstraints = const BoxConstraints(minWidth: 130);

  @override
  Widget build(BuildContext context) {
    final bool isLTR = context.isLtr;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
      child: Container(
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
            padding: const EdgeInsets.all(6.0),
            constraints: cardConstraints,
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: <Widget>[
                    Stack(
                      alignment:
                          isLTR ? Alignment.bottomRight : Alignment.bottomLeft,
                      children: <Widget>[
                        Center(
                          child: CircleAvatar(
                            radius: 20.0,
                            backgroundImage: imageURL != null
                                ? CachedNetworkImageProvider(imageURL!)
                                : kPersonPlaceholder.image,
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
                    children: <Widget>[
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
