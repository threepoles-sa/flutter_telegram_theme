import 'package:auto_route/annotations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/reservation_confirm/cubit/reservation_confirm_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/widgets/info_card.dart';
import 'package:salon_template/widgets/outline_radio_button.dart';
import 'package:salon_template/widgets/simple_table_row.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_service.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

@RoutePage()
class ReservationConfirmView extends StatefulWidget {
  final Reservation reservation;
  final List<Service> services;
  final List<ServicesPackage> servicesPackages;
  final User specialist;

  const ReservationConfirmView({
    required this.reservation,
    required this.services,
    required this.servicesPackages,
    required this.specialist,
    super.key,
  });

  @override
  State<ReservationConfirmView> createState() => _ReservationConfirmViewState();
}

class _ReservationConfirmViewState extends State<ReservationConfirmView> {
  final AppServices appServices = GetIt.I.get<AppServices>();

  final TextEditingController cashController = TextEditingController();
  final TextEditingController creditController = TextEditingController();

  final FocusNode creditFocusNode = FocusNode();

  @override
  void dispose() {
    cashController.dispose();
    creditController.dispose();
    creditFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    const EdgeInsets rowPadding = EdgeInsets.symmetric(vertical: 8.0);

    return Container(
      decoration: kLinearGradientDecoration,
      child: MultiBlocProvider(
        providers: <BlocProvider>[
          BlocProvider<ReservationConfirmCubit>(
            create: (_) => ReservationConfirmCubit(
              ReservationRepository(
                salonId: appServices.salon?.id,
                userId: appServices.user?.id,
                apiBaseHelper: GetIt.I.get<ApiBaseHelper>(),
              ),
            ),
          ),
          BlocProvider<UserSettingsCubit>.value(
            value: GetIt.I<UserSettingsCubit>(),
          ),
        ],
        child: BlocSelector<UserSettingsCubit, UserSettingsState,
            Tuple2<String, SalonSettings>>(
          selector: (UserSettingsState state) => Tuple2<String, SalonSettings>(
            state.userPreferences.timeFormat,
            state.salonSettings ?? const SalonSettings(),
          ),
          builder: (
            BuildContext context,
            Tuple2<String, SalonSettings> settings,
          ) {
            final String timeFormat = settings.value1;
            final SalonSettings salonSettings = settings.value2;
            final String currency =
                salonSettings.currency.symbol ?? salonSettings.currency.code;

            return BlocBuilder<ReservationConfirmCubit,
                ReservationConfirmState>(
              builder: (BuildContext context, ReservationConfirmState state) =>
                  Scaffold(
                appBar: AppBar(
                  title: Text(
                    LocaleKeys.add_reservation.tr(),
                  ),
                ),
                body: Column(
                  children: <Widget>[
                    Expanded(
                      child: ListView(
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Text(
                                        LocaleKeys.reservation_time.tr(),
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: kGrayColor500,
                                        ),
                                      ),
                                      Text(
                                        widget.reservation.startTime
                                            .formatDateToTime(
                                          timeFormat: timeFormat,
                                        ),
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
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
                                              alignment:
                                                  PlaceholderAlignment.top,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsetsDirectional
                                                        .only(
                                                  end: 6.0,
                                                ),
                                                child: CircleAvatar(
                                                  radius: 5,
                                                  backgroundColor: widget
                                                          .reservation
                                                          .status
                                                          .isCompleted
                                                      ? kGreenColor
                                                      : kRedColor,
                                                ),
                                              ),
                                            ),

                                            // Status text
                                            TextSpan(
                                              text: widget.reservation.status
                                                      .isCompleted
                                                  ? LocaleKeys.completed.tr()
                                                  : LocaleKeys.not_completed
                                                      .tr(),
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Text(
                                        LocaleKeys.actual_price.tr(),
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: kGrayColor500,
                                        ),
                                      ),
                                      // Price
                                      MoneyText(
                                        currency: currency,
                                        value: widget.reservation.paidPrice,
                                        valueStyle:
                                            textTheme.bodyLarge?.copyWith(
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
                                  backgroundImage:
                                      widget.specialist.imgUrl == null
                                          ? kPersonPlaceholder.image
                                          : CachedNetworkImageProvider(
                                              widget.specialist.imgUrl!,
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
                                        widget.specialist.name,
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
                            bodyPadding: const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 12,
                            ),
                            title: Text(
                              LocaleKeys.services_and_packages.tr(),
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            body: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                for (AbstractService service
                                    in <AbstractService>[
                                  ...widget.services,
                                  ...widget.servicesPackages,
                                ])
                                  Container(
                                    decoration: kContainerDecoration,
                                    margin: rowPadding,
                                    padding: const EdgeInsets.all(8.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: <Widget>[
                                        // 1- Specialist image
                                        CircleAvatar(
                                          radius: 28,
                                          backgroundColor: kWhiteColor100,
                                          backgroundImage: widget.specialist
                                                      .imgUrl?.isBlank ??
                                                  true
                                              ? kServicePlaceholder.image
                                              : CachedNetworkImageProvider(
                                                  widget.specialist.imgUrl!,
                                                ),
                                        ),

                                        // Name & position
                                        Padding(
                                          padding:
                                              const EdgeInsetsDirectional.only(
                                            start: 12.0,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Text(
                                                service.name,
                                                style: textTheme.titleMedium,
                                              ),
                                              MoneyText(
                                                currency: currency,
                                                value: service.price,
                                                valueStyle: textTheme
                                                    .titleMedium
                                                    ?.copyWith(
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
                        ],
                      ),
                    ),

                    // Confirm button
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
                      child: IndicatorButton(
                        text: LocaleKeys.confirm.tr(),
                        isLoading: state.requestStatus.isLoading,
                        onLoadingText: LocaleKeys.saving_changes.tr(),
                        onPressed: () async {
                          if (!state.requestStatus.isLoading) {
                            // Show payment sheet only if the reservation is accepted and not active(Is done).
                            if (widget.reservation.status.isCompleted) {
                              final double totalServicesPrice =
                                  widget.services.getTotalPrice;
                              final double totalServicesPackagePrice =
                                  widget.servicesPackages.getTotalPrice;
                              final double actualPrice = totalServicesPrice +
                                  totalServicesPackagePrice;
                              PaymentMethod selectedPaymentMethod =
                                  PaymentMethod.credit;

                              creditController.text = actualPrice.toString();
                              double cash = 0;
                              double credit = actualPrice;
                              bool isFormValid = false;

                              await CustomBottomSheet.show(
                                context,
                                title: LocaleKeys.payment_method.tr(),
                                height: 500,
                                widget: (BuildContext sheetContext) =>
                                    StatefulBuilder(
                                  builder: (BuildContext context, setState) =>
                                      Column(
                                    children: <Widget>[
                                      // Payment methods
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 30.0,
                                          bottom: 16,
                                        ),
                                        child: SizedBox(
                                          height: 54,
                                          child: ListView(
                                            scrollDirection: Axis.horizontal,
                                            // padding: const EdgeInsets.only(
                                            //   top: 10,
                                            //   bottom: 150,
                                            // ),
                                            children: PaymentMethod.values.map((
                                              PaymentMethod paymentMethod,
                                            ) {
                                              final bool isSelected =
                                                  selectedPaymentMethod ==
                                                      paymentMethod;

                                              return GestureDetector(
                                                behavior:
                                                    HitTestBehavior.opaque,
                                                onTap: () => setState(() {
                                                  // Reset all data
                                                  cashController.clear();
                                                  creditController.clear();
                                                  cash = 0;
                                                  credit = 0;

                                                  selectedPaymentMethod =
                                                      paymentMethod;
                                                }),
                                                child: Container(
                                                  margin:
                                                      const EdgeInsetsDirectional
                                                          .only(
                                                    bottom: 12.0,
                                                    end: 8,
                                                  ),
                                                  decoration:
                                                      kContainerDecoration
                                                          .copyWith(
                                                    color: isSelected
                                                        ? kPrimaryColor100
                                                        : kWhiteColor,
                                                    border: Border.all(
                                                      color: isSelected
                                                          ? kPrimaryColor
                                                          : kWhiteColor200,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: <Widget>[
                                                      // CheckBox widget
                                                      OutlineRadioButton<
                                                          PaymentMethod>(
                                                        value: paymentMethod,
                                                        groupValue:
                                                            selectedPaymentMethod,
                                                        onChanged: (
                                                          PaymentMethod?
                                                              paymentMethod,
                                                        ) =>
                                                            paymentMethod ==
                                                                    null
                                                                ? null
                                                                : setState(() {
                                                                    selectedPaymentMethod =
                                                                        paymentMethod;
                                                                  }),
                                                      ),

                                                      Padding(
                                                        padding:
                                                            const EdgeInsetsDirectional
                                                                .only(
                                                          end: 8.0,
                                                        ),
                                                        child: Text(
                                                          paymentMethod.name
                                                              .tr(),
                                                          style: textTheme
                                                              .titleMedium
                                                              ?.copyWith(
                                                            color:
                                                                kDarkWhiteColor500,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                      ),

                                      // Financial details
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16.0,
                                        ),
                                        child: InfoCard(
                                          bodyPadding: EdgeInsets.zero,
                                          title: Text(
                                            LocaleKeys.details.tr(),
                                          ),
                                          body: Column(
                                            children: <Widget>[
                                              SimpleTableRow(
                                                title: LocaleKeys.discount.tr(),
                                                valueWidget: MoneyText(
                                                  currency: currency,
                                                  value: actualPrice -
                                                      (credit + cash),
                                                ),
                                              ),

                                              // Total amount
                                              SimpleTableRow(
                                                title: LocaleKeys.actual_price
                                                    .tr(),
                                                valueWidget: MoneyText(
                                                  currency: currency,
                                                  value: actualPrice,
                                                ),
                                                isDark: true,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      // Total cost editing
                                      selectedPaymentMethod.isCashAndCredit
                                          ? Row(
                                              children: <Widget>[
                                                // Cash
                                                Expanded(
                                                  flex: 1,
                                                  child: BorderlessTextField(
                                                    controller: cashController,
                                                    labelWidget: RichText(
                                                      text: TextSpan(
                                                        children: <InlineSpan>[
                                                          TextSpan(
                                                            text: LocaleKeys
                                                                .cash
                                                                .tr(),
                                                            style: textTheme
                                                                .titleMedium
                                                                ?.copyWith(
                                                              color:
                                                                  kDarkWhiteColor500,
                                                            ),
                                                          ),
                                                          kMandatoryField,
                                                        ],
                                                      ),
                                                    ),
                                                    suffixWidget: Text(
                                                      currency,
                                                      style: textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                        color:
                                                            kDarkWhiteColor500,
                                                      ),
                                                    ),
                                                    keyboardType:
                                                        const TextInputType
                                                            .numberWithOptions(
                                                      decimal: true,
                                                    ),
                                                    textInputAction:
                                                        TextInputAction.next,
                                                    onEditingComplete: () {
                                                      creditFocusNode
                                                          .requestFocus();
                                                    },
                                                    onChanged: (String value) {
                                                      final double cashValue =
                                                          double.tryParse(
                                                                value,
                                                              ) ??
                                                              0;

                                                      setState(
                                                        () {
                                                          if ((cashValue +
                                                                  credit) >
                                                              actualPrice) {
                                                            cashController
                                                                    .text =
                                                                (actualPrice -
                                                                        credit)
                                                                    .toString();
                                                            cash = actualPrice -
                                                                credit;
                                                          } else {
                                                            cash = cashValue;
                                                          }
                                                        },
                                                      );
                                                    },
                                                    inputFormatters: <TextInputFormatter>[
                                                      FilteringTextInputFormatter
                                                          .allow(
                                                        RegExp(
                                                          r'[0-9.]',
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                kHorizontalSpace,

                                                // Credit
                                                Expanded(
                                                  flex: 1,
                                                  child: BorderlessTextField(
                                                    focusNode: creditFocusNode,
                                                    controller:
                                                        creditController,
                                                    labelWidget: RichText(
                                                      text: TextSpan(
                                                        children: <InlineSpan>[
                                                          TextSpan(
                                                            text: LocaleKeys
                                                                .credit
                                                                .tr(),
                                                            style: textTheme
                                                                .titleMedium
                                                                ?.copyWith(
                                                              color:
                                                                  kDarkWhiteColor500,
                                                            ),
                                                          ),
                                                          kMandatoryField,
                                                        ],
                                                      ),
                                                    ),
                                                    suffixWidget: Text(
                                                      currency,
                                                      style: textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                        color:
                                                            kDarkWhiteColor500,
                                                      ),
                                                    ),
                                                    keyboardType:
                                                        const TextInputType
                                                            .numberWithOptions(
                                                      decimal: true,
                                                    ),
                                                    onChanged: (String value) {
                                                      final double creditValue =
                                                          double.tryParse(
                                                                value,
                                                              ) ??
                                                              0;

                                                      setState(
                                                        () {
                                                          if ((cash +
                                                                  creditValue) >
                                                              actualPrice) {
                                                            creditController
                                                                    .text =
                                                                (actualPrice -
                                                                        cash)
                                                                    .toString();
                                                            credit =
                                                                actualPrice -
                                                                    cash;
                                                          } else {
                                                            credit =
                                                                creditValue;
                                                          }
                                                        },
                                                      );
                                                    },
                                                    inputFormatters: <TextInputFormatter>[
                                                      FilteringTextInputFormatter
                                                          .allow(
                                                        RegExp(
                                                          r'[0-9.]',
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            )
                                          : BorderlessTextField(
                                              controller: creditController,
                                              labelWidget: RichText(
                                                text: TextSpan(
                                                  children: <InlineSpan>[
                                                    TextSpan(
                                                      text: LocaleKeys
                                                          .amount_paid
                                                          .tr(),
                                                      style: textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                        color:
                                                            kDarkWhiteColor500,
                                                      ),
                                                    ),
                                                    kMandatoryField,
                                                  ],
                                                ),
                                              ),
                                              onChanged: (String value) {
                                                final double creditValue =
                                                    double.tryParse(
                                                          value,
                                                        ) ??
                                                        0;

                                                setState(
                                                  () {
                                                    if (creditValue >
                                                        actualPrice) {
                                                      creditController.text =
                                                          actualPrice
                                                              .toString();
                                                      credit = actualPrice;
                                                    } else {
                                                      credit = creditValue;
                                                    }
                                                  },
                                                );
                                              },
                                              keyboardType: const TextInputType
                                                  .numberWithOptions(
                                                decimal: true,
                                              ),
                                              suffixWidget: Text(
                                                currency,
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                  color: kDarkWhiteColor500,
                                                ),
                                              ),
                                              inputFormatters: <TextInputFormatter>[
                                                FilteringTextInputFormatter
                                                    .allow(
                                                  RegExp(r'[0-9.]'),
                                                ),
                                              ],
                                            ),
                                      const Spacer(),

                                      // Confirm button
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16.0,
                                        ),
                                        child: ElevatedButton(
                                          onPressed: () {
                                            if (selectedPaymentMethod
                                                .isCashAndCredit) {
                                              isFormValid = cashController
                                                      .text.isNotEmpty &&
                                                  creditController
                                                      .text.isNotEmpty;
                                            } else {
                                              isFormValid = creditController
                                                  .text.isNotEmpty;
                                            }

                                            if (isFormValid) {
                                              Navigator.of(context).pop();
                                            } else {
                                              context.showWarningSnackBar(
                                                message: LocaleKeys
                                                    .please_fill_out_the_form
                                                    .tr(),
                                              );
                                            }
                                          },
                                          child: Text(
                                            LocaleKeys.confirm.tr(),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ).then(
                                (value) {
                                  final double totalPaid = cash + credit;
                                  return isFormValid
                                      ? context
                                          .read<ReservationConfirmCubit>()
                                          .createReservation(
                                            context,
                                            widget.reservation.copyWith(
                                              paymentMethod:
                                                  selectedPaymentMethod,
                                              totalPriceCash: cash,
                                              totalPriceCredit: credit,
                                              discount:
                                                  actualPrice - (cash + credit),
                                              totalPrice: totalPaid,
                                              totalTax: totalPaid *
                                                  (salonSettings.tax),
                                              tax: salonSettings.tax,
                                            ),
                                          )
                                      : null;
                                },
                              );
                            } else {
                              context
                                  .read<ReservationConfirmCubit>()
                                  .createReservation(
                                    context,
                                    widget.reservation,
                                  );
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
