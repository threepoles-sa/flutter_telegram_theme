import 'package:cached_network_image/cached_network_image.dart';
import 'package:flag/flag_widget.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

class SmallSpecialistCard extends StatelessWidget {
  final User specialist;
  final bool isSelected;

  /// Is this card for the salon entity?
  final bool isSalon;

  final EdgeInsetsGeometry margin;
  final Function()? onTap;
  final bool isShimmer;

  const SmallSpecialistCard({
    required this.specialist,
    this.isSelected = false,
    this.isSalon = false,
    this.margin = const EdgeInsets.symmetric(horizontal: 8),
    this.isShimmer = false,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Stack(
    children: <Widget>[
      Skeletonizer(
        enabled: isShimmer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              maxWidth: 200,
              minWidth: 100,
              minHeight: 50,
            ),
            padding: const EdgeInsets.all(16),
            margin: margin,
            decoration: ShapeDecoration(
              shape: RoundedRectangleBorder(
                side: BorderSide(
                  width: 1,
                  color: isSelected ? kPrimaryColor : kWhiteColor200,
                ),
                borderRadius: kDefaultRadius,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  // Image & status & country flag
                  Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: kWhiteColor100,
                        backgroundImage: specialist.imgUrl.isBlank
                            ? isSalon
                                  ? kSalonPlaceholder.image
                                  : kPersonPlaceholder.image
                            : CachedNetworkImageProvider(specialist.imgUrl!),
                      ),

                      // Status
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Skeleton.shade(
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: ShapeDecoration(
                              color: specialist.isActivated
                                  ? kGreenColor
                                  : kGrayColor,
                              shape: const OvalBorder(
                                side: BorderSide(width: 2, color: kWhiteColor),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Country flag
                      if (!specialist.nationality.isBlank)
                        Positioned(
                          bottom: 4,
                          left: 0,
                          child: Skeleton.shade(
                            child: Flag.fromString(
                              specialist.nationality ?? '',
                              width: 20,
                              height: 12,
                              fit: BoxFit.fill,
                              borderRadius: 1,
                            ),
                          ),
                        ),
                    ],
                  ),

                  // Name
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        specialist.name,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: kGrayColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      if (isSelected) Checkbox(value: true, onChanged: (bool? value) {}),
    ],
  );
}
