import 'package:auto_route/annotations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/double_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/abstracts/abstract_service.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/reservation_confirm/cubit/reservation_confirm_cubit.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/info_card.dart';

@RoutePage()
class ReservationConfirmView extends StatelessWidget {
  final Reservation reservation;
  final User specialist;

  const ReservationConfirmView({
    required this.reservation,
    required this.specialist,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final String languageCode = context.languageCode;
    const EdgeInsets rowPadding = EdgeInsets.symmetric(vertical: 8.0);

    return BlocProvider<ReservationConfirmCubit>(
      create: (_) {
        final AppServices appServices = GetIt.I.get<AppServices>();
        return ReservationConfirmCubit(
          ReservationRepository(
            salonId: appServices.salonId,
            userId: appServices.user?.id,
            isUserSpecialist: appServices.isUserSpecialist,
            apiBaseHelper: GetIt.I.get<ApiBaseHelper>(),
          ),
        );
      },
      child: BlocBuilder<ReservationConfirmCubit, ReservationConfirmState>(
        builder: (BuildContext context, ReservationConfirmState state) =>
            IgnorePointer(
          ignoring: state.requestStatus.isLoading,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                LocaleKeys.add_reservation.tr(),
              ),
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              children: <Widget>[
                // 1- Reservation information
                InfoCard(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  title: Text(
                    LocaleKeys.reservation_details.tr(),
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  body: Column(
                    children: <Widget>[
                      // 1- Time
                      Padding(
                        padding: rowPadding,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              LocaleKeys.reservation_time.tr(),
                              style: textTheme.bodyLarge?.copyWith(
                                color: kGrayColor500,
                              ),
                            ),
                            Text(
                              reservation.startTime
                                  .formatTime(languageCode: languageCode),
                              style: textTheme.bodyLarge?.copyWith(
                                color: kGrayColor500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 2- Reservation status
                      Padding(
                        padding: rowPadding,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              LocaleKeys.reservation_status.tr(),
                              style: textTheme.bodyLarge
                                  ?.copyWith(color: kGrayColor500),
                            ),
                            RichText(
                              text: TextSpan(
                                children: <InlineSpan>[
                                  // Status circle
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.top,
                                    child: Padding(
                                      padding: const EdgeInsetsDirectional.only(
                                        end: 6.0,
                                      ),
                                      child: CircleAvatar(
                                        radius: 5,
                                        backgroundColor: reservation.isAccepted
                                            ? kGreenColor
                                            : kRedColor,
                                      ),
                                    ),
                                  ),

                                  // Status text
                                  TextSpan(
                                    text: reservation.isAccepted
                                        ? LocaleKeys.completed.tr()
                                        : LocaleKeys.not_completed.tr(),
                                    style: textTheme.bodyLarge,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 3- Reservation price
                      Padding(
                        padding: rowPadding,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              LocaleKeys.actual_price.tr(),
                              style: textTheme.bodyLarge?.copyWith(
                                color: kGrayColor500,
                              ),
                            ),
                            Text(
                              '${reservation.actualPrice.toCurrency} ${LocaleKeys.sar.tr()}',
                              style: textTheme.bodyLarge?.copyWith(
                                color: kGrayColor500,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 2- Specialist information
                InfoCard(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  title: Text(
                    LocaleKeys.specialist_data.tr(),
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  body: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      // 1- Specialist image
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: kWhiteColor100,
                        backgroundImage: specialist.imgUrl == null
                            ? kPersonPlaceholder.image
                            : CachedNetworkImageProvider(
                                specialist.imgUrl!,
                              ),
                      ),

                      // Name & position
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: 12.0,
                        ),
                        child: Column(
                          children: <Widget>[
                            Text(
                              specialist.name,
                              style: textTheme.titleMedium,
                            ),
                            Text(
                              LocaleKeys.specialist.tr(),
                              style: textTheme.titleMedium?.copyWith(
                                color: kGrayColor500,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 3- Services information
                InfoCard(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                  title: Text(
                    LocaleKeys.services_and_packages.tr(),
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  body: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (AbstractService service in <AbstractService>[
                        ...reservation.servicesPackage,
                        ...reservation.services,
                      ])
                        Container(
                          decoration: kContainerDecoration,
                          margin: rowPadding,
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              // 1- Specialist image
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: kWhiteColor100,
                                backgroundImage:
                                    specialist.imgUrl?.isBlank ?? true
                                        ? kServicePlaceholder.image
                                        : CachedNetworkImageProvider(
                                            specialist.imgUrl!,
                                          ),
                              ),

                              // Name & position
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 12.0,
                                ),
                                child: Column(
                                  children: <Widget>[
                                    Text(
                                      service.getName(languageCode),
                                      style: textTheme.titleMedium,
                                    ),
                                    Text(
                                      '${service.price.toCurrency} ${LocaleKeys.sar.tr()}',
                                      style: textTheme.titleMedium?.copyWith(
                                        color: kGrayColor500,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                // Confirm button
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: IndicatorButton(
                    text: LocaleKeys.confirm.tr(),
                    isLoading: state.requestStatus.isLoading,
                    onLoadingText: LocaleKeys.saving_changes.tr(),
                    onPressed: () {
                      context
                          .read<ReservationConfirmCubit>()
                          .confirmReservation(reservation);
                    },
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
