import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

import '../constants/app_constants.dart';
import '../data/models/appointment.dart';
import '../helper/direction_helper.dart';

class OrderCard extends StatelessWidget {
  final Appointment appointment;
  final String specialistName;
  final Function()? onPress;

  final radius = const BorderRadius.all(Radius.circular(kRadius));

  const OrderCard({
    Key? key,
    this.onPress,
    required this.appointment,
    required this.specialistName,
  }) : super(key: key);

  final horizontalPadding = const EdgeInsets.symmetric(horizontal: 8.0);
  final defaultPadding = const EdgeInsets.all(8.0);

  Widget getServicesTitle(String languageCode, AppLocalizations locale) {
    String result = "";
    int servicesCounter = 0;

    // First count appointment services packages(ServicesGroup)
    for (int index = 0; index < appointment.servicesGroup.length; index++) {
      index == 0
          ? result = appointment.servicesGroup[index]
              .getServicesGroupName(languageCode)
          : servicesCounter++;
    }

    // First count appointment services
    for (int index = 0; index < appointment.services.length; index++) {
      index == 0 && appointment.servicesGroup.isEmpty
          ? result = appointment.services[index].getName(languageCode)
          : servicesCounter++;
    }

    return Padding(
      padding: horizontalPadding,
      child: Center(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Flexible(
              child: Text(
                result,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            if (servicesCounter != 0)
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    " (+$servicesCounter ${locale.services})",
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: TextStyle(
                      color: kBlackColor.withOpacity(0.6),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLtr =
        DirectionHelper.getTextDirection(context) == TextDirection.ltr;
    final locale = AppLocalizations.of(context);
    final languageCode = WidgetsBinding.instance.platformDispatcher.views.first
        .platformDispatcher.locale.languageCode;

    // badge variables
    Color badgeColor = kPrimaryColorBrighter;
    Color badgeTextColor = kPrimaryColor;
    String badgeString = locale!.completed;
    bool hideOrderStatus = false;

    if (appointment.active) {
      if (appointment.isLate()) {
        badgeColor = kRedBrighter;
        badgeTextColor = kRedColor;
        badgeString = locale.late;
      } else {
        hideOrderStatus = true;
      }
    } else {
      if (!appointment.isAccepted) {
        badgeColor = kRedBrighter;
        badgeTextColor = kRedColor;
        badgeString = locale.cancelled;
      }
    }

    return GestureDetector(
      onTap: onPress ?? () {},
      child: Material(
        // color: kItemBackgroundColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: kCardBorderColor, width: 1),
        ),
        child: Container(
          // padding: const EdgeInsets.all(8.0),
          constraints: BoxConstraints(
            minHeight: kMinCardHeight - 15,
            maxHeight: kMinCardHeight - 15,
            maxWidth: MediaQuery.of(context).size.width - 16,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //Service Image
              Expanded(
                flex: 1,
                child: Stack(
                  alignment: isLtr ? Alignment.topLeft : Alignment.topRight,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(0),
                      // height: leadingHeight ?? 70,
                      constraints: const BoxConstraints(
                          maxHeight: 200,
                          minHeight: 50,
                          minWidth: double.infinity),
                      // height: leadingHeight ?? 100,
                      child: ClipRRect(
                        borderRadius: BorderRadius.horizontal(
                          left: isLtr
                              ? const Radius.circular(kRadius)
                              : Radius.zero,
                          right: isLtr
                              ? Radius.zero
                              : const Radius.circular(kRadius),
                        ),
                        child: Container(
                          width: 100,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: servicePlaceholder.image,
                              colorFilter: kImageDecorationColorFilter,
                              // CachedNetworkImageProvider(
                              //   appointment.salonImage.isNotEmpty
                              //       ? appointment.salonImage
                              //       : salonPlaceHolder,
                              // ),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                        decoration: const BoxDecoration(
                            color: kPrimaryColor,
                            borderRadius:
                                BorderRadius.all(Radius.circular(50))),
                        margin: const EdgeInsets.symmetric(
                            vertical: 5, horizontal: 5),
                        width: 30,
                        height: 30,
                        padding: const EdgeInsets.all(6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            appointment.appointmentId.toString(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        )),
                  ],
                ),
              ),

              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 7,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                getServicesTitle(languageCode, locale),
                                appointment.startTime != null
                                    ? Padding(
                                        padding: horizontalPadding,
                                        child: Row(
                                          children: [
                                            Text(
                                                "${DateTimeUtilities.formatDateToTime(locale, appointment.startTime)} | "),
                                            Text(
                                              DateTimeUtilities.formatDate(
                                                  appointment.startTime),
                                            ),
                                          ],
                                        ),
                                      )
                                    : Padding(
                                        padding: horizontalPadding,
                                        child: Text(
                                            DateTimeUtilities.formatDate(
                                                appointment.date)),
                                      ),
                              ],
                            ),
                          ),
                          if (!hideOrderStatus)
                            Expanded(
                              flex: 3,
                              child: Container(
                                  padding: const EdgeInsets.all(6),
                                  margin: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                      color: badgeColor,
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(40))),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      badgeString,
                                      style: TextStyle(
                                          color: badgeTextColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  )),
                            )
                        ],
                      ),
                      // Row(
                      //   mainAxisAlignment: MainAxisAlignment.start,
                      //   crossAxisAlignment: CrossAxisAlignment.start,
                      //   children: [
                      //     Padding(
                      //       padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      //       child: Text(
                      //         serviceTitle,
                      //         style: const TextStyle(fontWeight: FontWeight.bold),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8.0, vertical: 10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // Padding(
                              //   padding: const EdgeInsets.all(5),
                              //   child: Row(
                              //     mainAxisAlignment: MainAxisAlignment.end,
                              //     crossAxisAlignment: CrossAxisAlignment.end,
                              //     children: [
                              //       Container(
                              //           padding: const EdgeInsets.all(6),
                              //           decoration: BoxDecoration(
                              //               color: appointment.isAccepted
                              //                   ? kPrimaryColorBrighter
                              //                   : kRedBrighter,
                              //               borderRadius: const BorderRadius.all(
                              //                   Radius.circular(40))),
                              //           child: Text(
                              //             appointment.isAccepted
                              //                 ? locale
                              //                     .completed.capitalizeFirst!
                              //                 : locale
                              //                     .cancelled.capitalizeFirst!,
                              //             style: TextStyle(
                              //                 color: appointment.isAccepted
                              //                     ? kPrimaryColor
                              //                     : kRedColor,
                              //                 fontWeight: FontWeight.w500),
                              //           ))
                              //     ],
                              //   ),
                              // ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "${locale.specialist}: $specialistName",
                                    style: TextStyle(
                                        color: kBlackColor.withOpacity(0.6)),
                                  ),
                                  Text(
                                    "${kCurrencyFormat.format(appointment.totalPrice)} ${locale.sar}",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: kPrimaryColor),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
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
