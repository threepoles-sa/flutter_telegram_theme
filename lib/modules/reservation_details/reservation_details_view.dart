import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/abstracts/abstract_service.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/client.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:salon_template/modules/reservation_details/cubit/reservation_details_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/CustomListTile.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/info_card.dart';
import 'package:salon_template/widgets/simple_table_row.dart';

@RoutePage()
class ReservationDetailsView extends StatelessWidget {
  final Reservation reservation;
  final List<Service> services;
  final List<ServicesPackage> servicesPackages;
  final User specialist;
  final User createdBy;
  final Client? client;
  final Function(Reservation reservation)? onReservationUpdated;

  ReservationDetailsView({
    required this.reservation,
    required this.specialist,
    required this.createdBy,
    required this.services,
    required this.servicesPackages,
    this.onReservationUpdated,
    super.key,
  }) : client = reservation.client;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final String languageCode = context.languageCode;
    final AppServices appServices = GetIt.I<AppServices>();
    final StackRouter appRouter = context.appRouter;
    final User currentUser = appServices.user ?? kNullUser;
    final ReservationRepository reservationRepository = ReservationRepository(
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      salonId: appServices.salon?.id ?? '',
      userId: currentUser.id,
    );

    bool isFunctionActionAccessible() => appServices.isFunctionAccessible(
          action: FunctionAction.other,
          showSheet: true,
          context: context,
        );

    Widget getServiceCard(AbstractService service) => CustomListTile(
          selectable: false,
          padding: const EdgeInsets.all(12),
          elevation: 0,
          leadingHeight: 80,
          imageWidget: CircleAvatar(
            radius: 24,
            backgroundColor: kWhiteColor200,
            backgroundImage: service.imgUrl != null
                ? CachedNetworkImageProvider(service.imgUrl ?? '')
                : kServicePlaceholder.image,
          ),
          title: Text(
            service.name,
            textAlign: TextAlign.start,
            softWrap: true,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            style: textTheme.titleMedium,
          ),
          subTitle1: Text(
            '${service.price.toCurrency} ${LocaleKeys.sar.tr()}',
            style: textTheme.titleMedium?.copyWith(
              color: kDarkWhiteColor400,
              fontWeight: FontWeight.w400,
            ),
          ),
        );

    return Container(
      decoration: kLinearGradientDecoration,
      child: BlocProvider<ReservationDetailsCubit>(
        create: (_) => ReservationDetailsCubit(
          reservation: reservation,
          specialist: specialist,
          createdBy: createdBy,
        ),
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              LocaleKeys.reservation_details.tr(),
            ),
            actions: <Widget>[
              BlocBuilder<ReservationDetailsCubit, ReservationDetailsState>(
                builder: (
                  BuildContext context,
                  ReservationDetailsState state,
                ) =>
                    state.reservation.status.isActive
                        ? GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => isFunctionActionAccessible()
                                ? appRouter.push(
                                    NewReservationRoute(
                                      initReservation: state.reservation,
                                      onReservationCreated:
                                          (Reservation reservation) {
                                        context
                                            .read<ReservationDetailsCubit>()
                                            .updateReservation(reservation);
                                        onReservationUpdated?.call(reservation);
                                      },
                                    ),
                                  )
                                : null,
                            child: RichText(
                              text: TextSpan(
                                children: <InlineSpan>[
                                  const WidgetSpan(
                                    child: Padding(
                                      padding:
                                          EdgeInsetsDirectional.only(end: 8.0),
                                      child: Icon(
                                        Icons.edit_outlined,
                                        color: kDarkWhiteColor500,
                                      ),
                                    ),
                                  ),
                                  TextSpan(
                                    text: LocaleKeys.edit.tr(),
                                    style: textTheme.bodyLarge
                                        ?.copyWith(color: kDarkWhiteColor500),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : kEmptyWidget,
              ),
              kHorizontalSpace,
            ],
          ),
          body: BlocBuilder<ReservationDetailsCubit, ReservationDetailsState>(
            builder: (BuildContext context, ReservationDetailsState state) {
              final Reservation reservation = state.reservation;
              final bool isCash = reservation.paymentMethod.isCash;
              final bool isCredit = reservation.paymentMethod.isCredit;
              final bool isCashCredit =
                  reservation.paymentMethod.isCashAndCredit;

              // badge variables
              Color badgeColor = kGreenColor;
              String badgeString = LocaleKeys.completed.tr();

              // Check the reservation status
              if (reservation.status.isActive) {
                // Check if reservation is late
                if (reservation.isLate()) {
                  badgeColor = kRedColor;
                  badgeString = LocaleKeys.late.tr();
                } else {
                  // The reservation is active and not late.
                  badgeColor = kPrimaryColorBrighter;
                  badgeString = LocaleKeys.new_word.tr();
                }
              } else {
                // The reservation is not active
                // Check if the reservation is accepted (is done)
                if (reservation.status.isCanceled) {
                  badgeColor = kRed300;
                  badgeString = LocaleKeys.cancelled.tr();
                }
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 110),
                children: <Widget>[
                  // Reservation details
                  InfoCard(
                    bodyPadding: EdgeInsets.zero,
                    title: Text(LocaleKeys.reservation_details.tr()),
                    body: Column(
                      children: <Widget>[
                        // Reservation number
                        SimpleTableRow(
                          title: LocaleKeys.reservation_number.tr(),
                          value: '${reservation.id}#',
                        ),

                        // Reservation date and time
                        SimpleTableRow(
                          title: LocaleKeys.reservation_date.tr(),
                          value:
                              '${reservation.startTime.getDayName(languageCode)} ${reservation.startTime.formatDate()} | ${reservation.startTime.formatDateToTime()}',
                          isDark: true,
                        ),

                        // Created at
                        SimpleTableRow(
                          title: LocaleKeys.created_at.tr(),
                          value:
                              '${reservation.startTime.getDayName(languageCode)} ${reservation.timeCreated.formatDate()} | ${reservation.timeCreated.formatDateToTime()}',
                        ),

                        // Reservation status
                        SimpleTableRow(
                          title: LocaleKeys.reservation_status.tr(),
                          valueWidget: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              // Status badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                  vertical: 4.0,
                                ),
                                width: 12,
                                decoration: BoxDecoration(
                                  color: badgeColor,
                                  shape: BoxShape.circle,
                                ),
                              ),

                              // Status text
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 6,
                                ),
                                child: Text(
                                  badgeString,
                                  style: textTheme.titleSmall!,
                                ),
                              ),
                            ],
                          ),
                          isDark: true,
                        ),

                        // Created by
                        SimpleTableRow(
                          title: LocaleKeys.created_by.tr(),
                          value: state.createdBy.name,
                        ),
                      ],
                    ),
                  ),
                  kVerticalSpace,

                  // Specialist details
                  InfoCard(
                    bodyPadding: EdgeInsets.zero,
                    title: Text(LocaleKeys.specialist_details.tr()),
                    body: ListTile(
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: kWhiteColor200,
                        backgroundImage: state.specialist.imgUrl != null
                            ? CachedNetworkImageProvider(
                                state.specialist.imgUrl ?? '',
                              )
                            : kPersonPlaceholder.image,
                      ),
                      title: Text(
                        state.specialist.name,
                        style: textTheme.titleLarge!.copyWith(
                          color: kBlackColor,
                        ),
                      ),
                      subtitle: Text(
                        state.specialist.role.isSupervisor
                            ? LocaleKeys.supervisor.tr()
                            : LocaleKeys.specialist.tr(),
                        style: textTheme.titleMedium!.copyWith(
                          color: kDarkWhiteColor400,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                  kVerticalSpace,

                  // Clint details (if available)
                  if (client != null)
                    InfoCard(
                      bodyPadding: EdgeInsets.zero,
                      title: Text(LocaleKeys.clint.tr()),
                      body: Column(
                        children: <Widget>[
                          // Reservation number
                          if (client?.name != null)
                            SimpleTableRow(
                              title: LocaleKeys.name.tr(),
                              value: '${client?.name}',
                            ),

                          // Reservation date and time
                          if (client?.phoneNumber != null)
                            SimpleTableRow(
                              title: LocaleKeys.phone_number.tr(),
                              valueWidget: Text(
                                client?.phoneNumber?.formatPhoneNumber ?? '',
                                textDirection: TextDirection.ltr,
                              ),
                              isDark: client?.name != null,
                            ),
                        ],
                      ),
                    ),
                  kVerticalSpace,

                  // Services
                  InfoCard(
                    bodyPadding: EdgeInsets.zero,
                    title: Text(LocaleKeys.services.tr()),
                    body: ResponsiveGridList(
                      listViewBuilderOptions: kStaticListViewOptionsRGL,
                      minItemWidth: kMinItemWidthRGL,
                      maxItemsPerRow: kMaxItemsPerRowRGL,
                      verticalGridSpacing: kVerticalGridSpacingRGL + 10,
                      verticalGridMargin: kVerticalGridMargin,
                      horizontalGridMargin: 5,
                      children: <Widget>[
                        ...reservation.servicesPackage.map(
                          (ServicesPackage service) => getServiceCard(service),
                        ),
                        ...reservation.services.map(
                          (Service service) => getServiceCard(service),
                        ),
                      ],
                    ),
                  ),
                  kVerticalSpace,

                  // Payments and discounts
                  InfoCard(
                    bodyPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.payments.tr(),
                      style: textTheme.titleMedium,
                    ),
                    body: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SimpleTableRow(
                          title: LocaleKeys.payment_method.tr(),
                          value: reservation.paymentMethod.name.tr(),
                        ),
                        if (isCredit || isCashCredit)
                          SimpleTableRow(
                            title: LocaleKeys.credit.tr(),
                            value:
                                '${reservation.totalPriceCredit.toCurrency} ${LocaleKeys.sar.tr()}',
                            isDark: true,
                          ),
                        if (isCash || isCashCredit)
                          SimpleTableRow(
                            title: LocaleKeys.cash.tr(),
                            value:
                                '${reservation.totalPriceCash.toCurrency} ${LocaleKeys.sar.tr()}',
                            isDark: !(isCredit || isCashCredit),
                          ),
                        if (reservation.discount > 0) ...<Widget>[
                          SimpleTableRow(
                            title: LocaleKeys.actual_price.tr(),
                            value:
                                '${reservation.actualPrice.toCurrency} ${LocaleKeys.sar.tr()}',
                            isDark: isCashCredit,
                          ),
                          SimpleTableRow(
                            title: LocaleKeys.discount.tr(),
                            value:
                                '${reservation.discount.toCurrency} ${LocaleKeys.sar.tr()}',
                            isDark: !isCashCredit,
                          ),
                        ],
                        SimpleTableRow(
                          title: LocaleKeys.total_amount.tr(),
                          value:
                              '${reservation.totalPrice.toCurrency} ${LocaleKeys.sar.tr()}',
                          isDark: isCashCredit,
                        ),
                      ],
                    ),
                  ),

                  // Cancel button outline
                  // Shows only if the reservation is active or completed and the user is admin.
                  if ((currentUser.role.isAdmin &&
                          reservation.status.isCompleted) ||
                      reservation.status.isActive)
                    Padding(
                      padding: const EdgeInsets.only(top: 60.0),
                      child: ElevatedButton(
                        style: kRedElevatedOutlinedButtonTheme,
                        onPressed: () {
                          if (isFunctionActionAccessible()) {
                            bool isLoading = false;
                            CustomBottomSheet.show(
                              context,
                              height: 350,
                              title: LocaleKeys.cancel_reservation.tr(),
                              widget: (BuildContext sheetContext) => Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  // Warning image.
                                  const Spacer(),
                                  const Center(
                                    child: Icon(
                                      Icons.error_outline,
                                      size: 80,
                                      color: kOrangeColor,
                                    ),
                                  ),
                                  const Spacer(),

                                  // Title
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 30.0,
                                    ),
                                    child: Text(
                                      LocaleKeys
                                          .are_you_sure_to_cancel_reservation
                                          .tr(),
                                      maxLines: 3,
                                      style: textTheme.headlineSmall?.copyWith(
                                        color: kBlackColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),

                                  StatefulBuilder(
                                    builder:
                                        (BuildContext sheetContext, setState) =>
                                            Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: IndicatorButton(
                                            text: LocaleKeys.confirm.tr(),
                                            onLoadingText:
                                                LocaleKeys.confirming.tr(),
                                            isLoading: isLoading,
                                            onPressed: () async {
                                              setState(() => isLoading = true);

                                              try {
                                                await reservationRepository
                                                    .cancelReservation(
                                                      reservation.id,
                                                    )
                                                    .then(
                                                      (
                                                        Either<ApiException,
                                                                void>
                                                            value,
                                                      ) =>
                                                          value.fold(
                                                              (ApiException l) {
                                                        setState(
                                                          () =>
                                                              isLoading = false,
                                                        );
                                                        CustomSnackBar.error(
                                                          context,
                                                          message: l.message,
                                                        );
                                                      }, (r) async {
                                                        final Reservation
                                                            updatedReservation =
                                                            reservation
                                                                .copyWith(
                                                          status: ElementStatus
                                                              .canceled,
                                                        );

                                                        context
                                                            .read<
                                                                ReservationDetailsCubit>()
                                                            .updateReservation(
                                                              updatedReservation,
                                                            );

                                                        onReservationUpdated
                                                            ?.call(
                                                          updatedReservation,
                                                        );

                                                        await sheetContext
                                                            .appRouter
                                                            .maybePop();

                                                        CustomSnackBar
                                                            .successful(
                                                          context,
                                                          message: LocaleKeys
                                                              .the_reservation_successfully_canceled
                                                              .tr(),
                                                        );
                                                      }),
                                                    );
                                              } catch (e, s) {
                                                logger.e(
                                                  'Error while canceling reservation',
                                                  error: e,
                                                  stackTrace: s,
                                                );
                                              }
                                            },
                                          ),
                                        ),
                                        kHorizontalSpace,
                                        Expanded(
                                          child: ElevatedButton(
                                            style: kElevatedOutlinedButtonTheme,
                                            child: Text(
                                              LocaleKeys.cancel.tr(),
                                              textAlign: TextAlign.center,
                                              style:
                                                  kElevatedOutlinedButtonTheme
                                                      .textStyle
                                                      ?.resolve(
                                                        WidgetState.values
                                                            .toSet(),
                                                      )
                                                      ?.copyWith(
                                                        color: kBlackColor,
                                                      ),
                                            ),
                                            onPressed: () => sheetContext
                                                .appRouter
                                                .maybePop(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                        },
                        child: Text(
                          LocaleKeys.cancel_reservation.tr(),
                          style: textTheme.titleMedium?.copyWith(
                            color: kRedColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
