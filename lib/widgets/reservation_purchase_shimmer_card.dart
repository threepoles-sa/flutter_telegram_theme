import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:shimmer/shimmer.dart';

class ReservationPurchaseShimmerCard extends StatelessWidget {
  const ReservationPurchaseShimmerCard({super.key});

  Widget getShimmerBox({
    double width = 80,
    double height = 20,
    BorderRadius radius = const BorderRadius.all(Radius.circular(6)),
  }) =>
      Shimmer.fromColors(
        baseColor: kBlackColor,
        highlightColor: Colors.white,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: kWhiteColor.withOpacity(0.04),
            borderRadius: radius,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Material(
        // color: kItemBackgroundColor,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(kRadius)),
          side: BorderSide(color: kCardBorderColor, width: 1),
        ),
        child: Container(
          constraints: BoxConstraints(
            minHeight: kMinCardHeight,
            maxHeight: kMinCardHeight,
            maxWidth: context.mediaQuery.size.width - 16,
          ),
          child: Column(
            children: <Widget>[
              // Header
              Expanded(
                flex: 2,
                child: Container(
                  color: kWhiteColor100,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      // Reservation number and time
                      getShimmerBox(),

                      // Reservation status
                      getShimmerBox(width: 50),
                    ],
                  ),
                ),
              ),

              // Body
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12.0, 0, 12.0, 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      // Services title
                      getShimmerBox(width: 120, height: 30),

                      // Specialist name
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            // Specialist image
                            Padding(
                              padding:
                                  const EdgeInsetsDirectional.only(end: 8.0),
                              child: getShimmerBox(
                                width: 40,
                                height: 40,
                                radius: BorderRadius.circular(200),
                              ),
                            ),

                            // Specialist data
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6.0),
                                  child: getShimmerBox(width: 80),
                                ),

                                // Specialist position
                                getShimmerBox(width: 130),
                              ],
                            ),
                            const Spacer(),

                            // Total price
                            getShimmerBox(width: 80, height: 30),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
