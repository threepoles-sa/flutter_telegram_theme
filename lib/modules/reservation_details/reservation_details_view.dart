import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/numerical_range_formatter.dart';
import 'package:salon_template/helper/price_input_formatter.dart';
import 'package:salon_template/modules/reservation_details/cubit/reservation_details_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/outline_radio_button.dart';
import 'package:salon_template/widgets/simple_table_row.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_service.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/CustomListTile.dart';
import 'package:sharik_app_core/widgets/info_card.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/widgets/animated_sliding_switcher.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';

@RoutePage()
class ReservationDetailsView extends StatefulWidget {
  final String id;
  final Reservation? reservation;
  final User? specialist;
  final User? createdBy;
  final Function(Reservation reservation)? onReservationUpdated;

  const ReservationDetailsView({
    @PathParam() required this.id,
    this.reservation,
    this.specialist,
    this.createdBy,
    this.onReservationUpdated,
    super.key,
  });

  @override
  State<ReservationDetailsView> createState() => _ReservationDetailsViewState();
}

class _ReservationDetailsViewState extends State<ReservationDetailsView> {
  final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();
  final AppServices appServices = GetIt.I<AppServices>();
  late final User currentUser;
  final bool isInvoiceGenerationEnabled = FirebaseRemoteConfig.instance
      .getBool(RemoteConfigKeys.isInvoiceGenerationEnabled);

  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  final EventSender? _eventSender =
      GetIt.I.isRegistered<EventSender>() ? GetIt.I<EventSender>() : null;

  final UserSettingsCubit userSettingsCubit = GetIt.I<UserSettingsCubit>();

  @override
  void initState() {
    super.initState();
    currentUser = appServices.user ?? kNullUser;
  }

  Future<void> onCancel(BuildContext context) async {
    final TextTheme textTheme = context.textTheme;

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
              LocaleKeys.are_you_sure_to_cancel_reservation.tr(),
              maxLines: 3,
              style: textTheme.headlineSmall?.copyWith(
                color: kBlackColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Spacer(),

          BlocProvider<ReservationDetailsCubit>.value(
            value: context.read<ReservationDetailsCubit>(),
            child:
                BlocBuilder<ReservationDetailsCubit, ReservationDetailsState>(
              builder: (BuildContext context, ReservationDetailsState state) =>
                  Row(
                children: <Widget>[
                  // Confirm button
                  Expanded(
                    child: IndicatorButton(
                      text: LocaleKeys.confirm.tr(),
                      onLoadingText: LocaleKeys.confirming.tr(),
                      isLoading: state.requestStatus.isLoading,
                      onPressed: () async {
                        if (!state.requestStatus.isLoading)
                          // ignore: curly_braces_in_flow_control_structures
                          context
                              .read<ReservationDetailsCubit>()
                              .cancelReservation()
                              .then(
                                (Either<String, Reservation> value) =>
                                    value.fold(
                                  (String message) => context.showErrorSnackBar(
                                    message: message,
                                  ),
                                  (Reservation reservation) {
                                    widget.onReservationUpdated
                                        ?.call(reservation);
                                    CustomSnackBar.successful(
                                      context,
                                      message: LocaleKeys
                                          .the_reservation_successfully_canceled
                                          .tr(),
                                    );
                                    sheetContext.appRouter.maybePop();
                                  },
                                ),
                              );
                      },
                    ),
                  ),
                  kHorizontalSpace,

                  // Cancel button
                  Expanded(
                    child: ElevatedButton(
                      style: kElevatedOutlinedButtonTheme,
                      child: Text(
                        LocaleKeys.cancel.tr(),
                        textAlign: TextAlign.center,
                        style: kElevatedOutlinedButtonTheme.textStyle
                            ?.resolve(WidgetState.values.toSet())
                            ?.copyWith(color: kBlackColor),
                      ),
                      onPressed: () => sheetContext.appRouter.maybePop(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> onConfirmReservation(BuildContext context) async {
    final TextTheme textTheme = context.textTheme;
    final ReservationDetailsCubit cubit =
        context.read<ReservationDetailsCubit>();
    final ReservationDetailsState state = cubit.state;
    final SalonSettings? salonSettings =
        context.read<UserSettingsCubit>().state.salonSettings;
    final String currency =
        salonSettings?.currency.symbol ?? salonSettings?.currency.code ?? '';

    final Reservation? reservation = state.reservation;

    // Early return if reservation is not loaded
    if (reservation == null) {
      context.showErrorSnackBar(message: 'Reservation data not available');
      return;
    }

    // Check if the reservation is already has services or services packages
    // If no, then the user should route to the edit reservation page to add the services
    if (reservation.services.isEmpty && reservation.servicesPackage.isEmpty) {
      context.appRouter.push(
        NewReservationRoute(
          initReservation: reservation,
          onReservationCreated: (Reservation reservation) {
            cubit.setReservation(reservation);
            widget.onReservationUpdated?.call(reservation);
          },
        ),
      );
      return;
    }

    final double totalServicesPrice = reservation.services.getTotalPrice;
    final double totalServicesPackagePrice =
        reservation.servicesPackage.getTotalPrice;
    final double actualPrice = totalServicesPrice + totalServicesPackagePrice;
    final TextEditingController cashController = TextEditingController(
      text: state.cashValue > 0 ? state.cashValue.toStringAsFixed(0) : null,
    );
    final TextEditingController creditController = TextEditingController(
      text: state.creditValue > 0 ? state.creditValue.toStringAsFixed(0) : null,
    );
    final FocusNode creditFocusNode = FocusNode();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    // Update the default payment method
    cubit.changePaymentMethod(
      userSettingsCubit.state.userPreferences.defaultPaymentMethod,
    );

    await CustomBottomSheet.show(
      context,
      title: LocaleKeys.payment_method.tr(),
      height: 500,
      widget: (BuildContext sheetContext) =>
          BlocProvider<ReservationDetailsCubit>.value(
        value: context.read<ReservationDetailsCubit>(),
        child: Column(
          children: <Widget>[
            // Payment methods
            Padding(
              padding: const EdgeInsets.only(
                top: 30.0,
                bottom: 8,
              ),
              child: SizedBox(
                height: 54,
                child: BlocBuilder<ReservationDetailsCubit,
                    ReservationDetailsState>(
                  buildWhen: (
                    ReservationDetailsState previous,
                    ReservationDetailsState current,
                  ) =>
                      previous.paymentMethod != current.paymentMethod,
                  builder:
                      (BuildContext context, ReservationDetailsState state) =>
                          ListView(
                    scrollDirection: Axis.horizontal,
                    children:
                        PaymentMethod.values.map((PaymentMethod paymentMethod) {
                      final bool isSelected =
                          state.paymentMethod == paymentMethod;

                      return IgnorePointer(
                        ignoring: state.requestStatus.isLoading,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            cashController.clear();
                            creditController.clear();

                            context
                                .read<ReservationDetailsCubit>()
                                .changePaymentMethod(paymentMethod);
                          },
                          child: Container(
                            margin: const EdgeInsetsDirectional.only(
                              bottom: 12.0,
                              end: 8,
                            ),
                            decoration: kContainerDecoration.copyWith(
                              color:
                                  isSelected ? kPrimaryColor100 : kWhiteColor,
                              border: Border.all(
                                color:
                                    isSelected ? kPrimaryColor : kWhiteColor200,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                // CheckBox widget
                                OutlineRadioButton<PaymentMethod>(
                                  value: paymentMethod,
                                  groupValue: state.paymentMethod,
                                  onChanged: (PaymentMethod? paymentMethod) {
                                    if (paymentMethod != null) {
                                      context
                                          .read<ReservationDetailsCubit>()
                                          .changePaymentMethod(paymentMethod);
                                    }
                                  },
                                ),
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    end: 8.0,
                                  ),
                                  child: Text(
                                    paymentMethod.name.tr(),
                                    style: textTheme.titleMedium?.copyWith(
                                      color: kDarkWhiteColor500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),

            // Financial details
            BlocBuilder<ReservationDetailsCubit, ReservationDetailsState>(
              buildWhen: (
                ReservationDetailsState previous,
                ReservationDetailsState current,
              ) =>
                  previous.requestStatus != current.requestStatus ||
                  previous.paymentMethod != current.paymentMethod ||
                  previous.cashValue != current.cashValue ||
                  previous.creditValue != current.creditValue,
              builder: (BuildContext context, ReservationDetailsState state) {
                final double cash = state.cashValue;
                final double credit = state.creditValue;

                return Padding(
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
                            value: actualPrice - (cash + credit),
                          ),
                        ),

                        // Total amount
                        SimpleTableRow(
                          title: LocaleKeys.actual_price.tr(),
                          valueWidget: MoneyText(
                            currency: currency,
                            value: actualPrice,
                          ),
                          isDark: true,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            // Total cost editing
            Form(
              key: formKey,
              child:
                  BlocBuilder<ReservationDetailsCubit, ReservationDetailsState>(
                buildWhen: (
                  ReservationDetailsState previous,
                  ReservationDetailsState current,
                ) =>
                    previous.requestStatus != current.requestStatus ||
                    previous.paymentMethod != current.paymentMethod ||
                    previous.cashValue != current.cashValue ||
                    previous.creditValue != current.creditValue,
                builder: (BuildContext context, ReservationDetailsState state) {
                  final bool enableEditing = !state.requestStatus.isLoading;
                  final PaymentMethod selectedPaymentMethod =
                      state.paymentMethod;
                  final double cash = state.cashValue;
                  final double credit = state.creditValue;

                  return state.paymentMethod.isCashAndCredit
                      ? Row(
                          children: <Widget>[
                            // Cash
                            Expanded(
                              flex: 1,
                              child: BorderlessTextField(
                                controller: cashController,
                                enabled: enableEditing,
                                labelWidget: RichText(
                                  text: TextSpan(
                                    children: <InlineSpan>[
                                      TextSpan(
                                        text: LocaleKeys.cash.tr(),
                                        style: textTheme.titleMedium?.copyWith(
                                          color: kDarkWhiteColor500,
                                        ),
                                      ),
                                      kMandatoryField,
                                    ],
                                  ),
                                ),
                                suffixWidget: Text(
                                  currency,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: kDarkWhiteColor500,
                                  ),
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                textInputAction: TextInputAction.next,
                                onEditingComplete: () {
                                  creditFocusNode.requestFocus();
                                },
                                onChanged: (String value) {
                                  final double cashValue =
                                      double.tryParse(value) ?? 0;

                                  context
                                      .read<ReservationDetailsCubit>()
                                      .updateCashValue(cashValue);
                                },
                                inputFormatters: <TextInputFormatter>[
                                  PriceInputFormatter(),
                                  NumericalRangeFormatter(
                                    min: 0,
                                    max: actualPrice - credit,
                                  ),
                                ],
                                validator: (String? value) =>
                                    FormValidator.required(
                                  value,
                                  LocaleKeys.enter_total_cash_cost.tr(),
                                ),
                              ),
                            ),
                            kHorizontalSpace,

                            // Credit
                            Expanded(
                              flex: 1,
                              child: BorderlessTextField(
                                focusNode: creditFocusNode,
                                controller: creditController,
                                enabled: enableEditing,
                                labelWidget: RichText(
                                  text: TextSpan(
                                    children: <InlineSpan>[
                                      TextSpan(
                                        text: LocaleKeys.credit.tr(),
                                        style: textTheme.titleMedium?.copyWith(
                                          color: kDarkWhiteColor500,
                                        ),
                                      ),
                                      kMandatoryField,
                                    ],
                                  ),
                                ),
                                suffixWidget: Text(
                                  currency,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: kDarkWhiteColor500,
                                  ),
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                onChanged: (String value) {
                                  final double creditValue =
                                      double.tryParse(value) ?? 0;

                                  context
                                      .read<ReservationDetailsCubit>()
                                      .updateCreditValue(creditValue);
                                },
                                inputFormatters: <TextInputFormatter>[
                                  PriceInputFormatter(),
                                  NumericalRangeFormatter(
                                    min: 0,
                                    max: actualPrice - cash,
                                  ),
                                ],
                                validator: (String? value) =>
                                    FormValidator.required(
                                  value,
                                  LocaleKeys.enter_total_credit_cost.tr(),
                                ),
                              ),
                            ),
                          ],
                        )
                      : BorderlessTextField(
                          controller: creditController,
                          enabled: enableEditing,
                          labelWidget: RichText(
                            text: TextSpan(
                              children: <InlineSpan>[
                                TextSpan(
                                  text: LocaleKeys.amount_paid.tr(),
                                  style: textTheme.titleMedium?.copyWith(
                                    color: kDarkWhiteColor500,
                                  ),
                                ),
                                kMandatoryField,
                              ],
                            ),
                          ),
                          onChanged: (String value) {
                            final double priceValue =
                                double.tryParse(value) ?? 0;

                            context
                                .read<ReservationDetailsCubit>()
                                .updatePaymentValue(
                                  priceValue,
                                  selectedPaymentMethod,
                                );
                          },
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          suffixWidget: Text(
                            currency,
                            style: textTheme.titleMedium?.copyWith(
                              color: kDarkWhiteColor500,
                            ),
                          ),
                          inputFormatters: <TextInputFormatter>[
                            PriceInputFormatter(),
                            NumericalRangeFormatter(
                              min: 0,
                              max: actualPrice,
                            ),
                          ],
                          validator: (String? value) => FormValidator.required(
                            value,
                            selectedPaymentMethod.isCash
                                ? LocaleKeys.enter_total_cash_cost.tr()
                                : LocaleKeys.enter_total_credit_cost.tr(),
                          ),
                        );
                },
              ),
            ),
            const Spacer(),

            // Confirm button
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 16.0,
              ),
              child:
                  BlocBuilder<ReservationDetailsCubit, ReservationDetailsState>(
                buildWhen: (
                  ReservationDetailsState previous,
                  ReservationDetailsState current,
                ) =>
                    previous.requestStatus != current.requestStatus,
                builder:
                    (BuildContext context, ReservationDetailsState state) =>
                        IndicatorButton(
                  text: LocaleKeys.confirm.tr(),
                  onLoadingText: LocaleKeys.confirming.tr(),
                  isLoading: state.requestStatus.isLoading,
                  onPressed: () {
                    if (formKey.currentState!.validate() &&
                        !state.requestStatus.isLoading) {
                      context
                          .read<ReservationDetailsCubit>()
                          .completeReservation()
                          .then(
                            (Either<String, Reservation> value) => value.fold(
                              (String message) => context.showErrorSnackBar(
                                message: message,
                              ),
                              (Reservation reservation) {
                                context.showSuccessSnackBar(
                                  message:
                                      LocaleKeys.reservation_confirmed.tr(),
                                );
                                widget.onReservationUpdated?.call(reservation);
                                sheetContext.appRouter.maybePop();
                              },
                            ),
                          );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool isFunctionActionAccessible() => appServices.isFunctionAccessible(
        action: FunctionAction.other,
        showSheet: true,
        context: context,
      );

  Widget getServiceCard(
    TextTheme textTheme,
    AbstractService service,
    String currency,
  ) =>
      SizedBox(
        width: 280,
        child: CustomListTile(
          selectable: false,
          padding: EdgeInsets.zero,
          elevation: 0,
          leadingHeight: 80,
          trailingMargin: 0,
          imageWidget: CircleAvatar(
            radius: 24,
            backgroundColor: kWhiteColor200,
            backgroundImage: service.imgUrl != null
                ? CachedNetworkImageProvider(service.imgUrl ?? '')
                : kServicePlaceholder.image,
          ),
          title: Flexible(
            child: Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                service is ServicesPackage
                    ? const Icon(
                        Icons.redeem_rounded,
                        color: kPrimaryColor,
                        size: 24,
                      )
                    : const Icon(
                        Icons.content_cut_rounded,
                        color: kBlueColor,
                        size: 24,
                      ),
                Flexible(
                  child: Text(
                    service.name,
                    textAlign: TextAlign.start,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                    style: textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          subTitle1: MoneyText(
            currency: currency,
            value: service.price,
            valueStyle: textTheme.titleMedium?.copyWith(
              color: kDarkWhiteColor400,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      );
  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final String languageCode = context.languageCode;
    final StackRouter appRouter = context.appRouter;

    return Container(
      decoration: kLinearGradientDecoration,
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<ReservationDetailsCubit>(
            create: (_) => ReservationDetailsCubit(
              ReservationRepository(
                salonId: appServices.salon?.id,
                userId: appServices.user?.id,
                apiBaseHelper: apiBaseHelper,
              ),
              UserRepository(
                salonId: appServices.salon?.id,
                userId: appServices.user?.id,
                apiBaseHelper: apiBaseHelper,
              ),
              ServicesRepository(
                salonId: appServices.salon?.id,
                userId: appServices.user?.id,
                apiBaseHelper: apiBaseHelper,
              ),
              userSettingsCubit,
            )..init(
                id: widget.id,
                reservation: widget.reservation,
                specialist: widget.specialist,
                createdBy: widget.createdBy,
              ),
          ),
          BlocProvider<UserSettingsCubit>.value(
            value: GetIt.I<UserSettingsCubit>(),
          ),
        ],
        child: BlocSelector<UserSettingsCubit, UserSettingsState,
            Tuple3<String, String, Currency?>>(
          selector: (UserSettingsState state) =>
              Tuple3<String, String, Currency?>(
            state.userPreferences.timeFormat,
            state.userPreferences.dateFormat,
            state.salonSettings?.currency,
          ),
          builder: (
            BuildContext context,
            Tuple3<String, String, Currency?> settings,
          ) {
            final String timeFormat = settings.value1;
            final String dateFormat = settings.value2;

            final String currency =
                settings.value3?.symbol ?? settings.value3?.code ?? '';
            return Scaffold(
              appBar: AppBar(
                title: Text(
                  LocaleKeys.reservation_details.tr(),
                ),
                actions: <Widget>[
                  // Edit button
                  BlocBuilder<ReservationDetailsCubit, ReservationDetailsState>(
                    builder: (
                      BuildContext context,
                      ReservationDetailsState state,
                    ) =>
                        state.reservation?.status.isActive == true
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
                                                .setReservation(reservation);
                                            widget.onReservationUpdated
                                                ?.call(reservation);
                                          },
                                        ),
                                      )
                                    : null,
                                child: RichText(
                                  text: TextSpan(
                                    children: <InlineSpan>[
                                      const WidgetSpan(
                                        child: Padding(
                                          padding: EdgeInsetsDirectional.only(
                                            end: 8.0,
                                          ),
                                          child: Icon(
                                            Icons.edit_outlined,
                                            color: kDarkWhiteColor500,
                                          ),
                                        ),
                                      ),
                                      TextSpan(
                                        text: LocaleKeys.edit.tr(),
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: kDarkWhiteColor500,
                                        ),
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
              body: Column(
                children: <Widget>[
                  Expanded(
                    child: BlocBuilder<ReservationDetailsCubit,
                        ReservationDetailsState>(
                      builder: (
                        BuildContext context,
                        ReservationDetailsState state,
                      ) {
                        // Handle error state
                        if (state.requestStatus == RequestStatus.failure) {
                          return ErrorStateWidget(
                            onRetry: () => context
                                .read<ReservationDetailsCubit>()
                                .init(id: widget.id),
                          );
                        }

                        final Reservation? reservation = state.reservation;

                        // Show loading state if reservation is not loaded yet
                        if (reservation == null) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final Client? client = reservation.client;
                        final bool isCash = reservation.paymentMethod.isCash;
                        final bool isCredit =
                            reservation.paymentMethod.isCredit;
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
                                        '${reservation.startTime.getDayName(languageCode)} ${reservation.startTime.formatDate(dateFormat: dateFormat)} | ${reservation.startTime.formatDateToTime(timeFormat: timeFormat)}',
                                    isDark: true,
                                  ),

                                  // Created at
                                  SimpleTableRow(
                                    title: LocaleKeys.created_at.tr(),
                                    value:
                                        '${reservation.startTime.getDayName(languageCode)} ${reservation.timeCreated.formatDate(dateFormat: dateFormat)} | ${reservation.timeCreated.formatDateToTime(timeFormat: timeFormat)}',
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
                                          padding:
                                              const EdgeInsetsDirectional.only(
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
                                  if (state.createdBy != null)
                                    SimpleTableRow(
                                      title: LocaleKeys.created_by.tr(),
                                      value: state.createdBy!.name,
                                    ),
                                ],
                              ),
                            ),
                            kVerticalSpace,

                            // Specialist details
                            if (state.specialist != null)
                              InfoCard(
                                bodyPadding: EdgeInsets.zero,
                                title: Text(LocaleKeys.specialist_details.tr()),
                                body: ListTile(
                                  leading: CircleAvatar(
                                    radius: 24,
                                    backgroundColor: kWhiteColor200,
                                    backgroundImage:
                                        state.specialist!.imgUrl != null
                                            ? CachedNetworkImageProvider(
                                                state.specialist!.imgUrl!,
                                              )
                                            : kPersonPlaceholder.image,
                                  ),
                                  title: Text(
                                    state.specialist!.name,
                                    style: textTheme.titleLarge!.copyWith(
                                      color: kBlackColor,
                                    ),
                                  ),
                                  subtitle: Text(
                                    state.specialist!.role.isSupervisor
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
                                    if (client.name != null)
                                      SimpleTableRow(
                                        title: LocaleKeys.name.tr(),
                                        value: '${client.name}',
                                      ),

                                    // Reservation date and time
                                    if (client.phoneNumber != null)
                                      SimpleTableRow(
                                        title: LocaleKeys.phone_number.tr(),
                                        valueWidget: Text(
                                          client.fullPhoneNumber
                                              .formatPhoneNumber,
                                          textDirection: TextDirection.ltr,
                                        ),
                                        isDark: client.name != null,
                                      ),
                                  ],
                                ),
                              ),
                            kVerticalSpace,

                            // Services
                            InfoCard(
                              bodyPadding: EdgeInsets.zero,
                              title: Text(LocaleKeys.services.tr()),
                              body: reservation.services.isEmpty &&
                                      reservation.servicesPackage.isEmpty
                                  ? Padding(
                                      padding: kScaffoldPadding,
                                      child: Text(
                                        LocaleKeys.there_are_no_services.tr(),
                                        style: textTheme.titleMedium?.copyWith(
                                          color: kDarkWhiteColor500,
                                        ),
                                      ),
                                    )
                                  : ResponsiveGridList(
                                      listViewBuilderOptions:
                                          kStaticListViewOptionsRGL,
                                      minItemWidth: 120,
                                      maxItemsPerRow: 2,
                                      horizontalGridMargin: 12,
                                      verticalGridMargin: 12,
                                      verticalGridSpacing: 12,
                                      horizontalGridSpacing: 12,
                                      children: <Widget>[
                                        ...reservation.servicesPackage.map(
                                          (ServicesPackage service) =>
                                              getServiceCard(
                                            textTheme,
                                            service,
                                            currency,
                                          ),
                                        ),
                                        ...reservation.services.map(
                                          (Service service) => getServiceCard(
                                            textTheme,
                                            service,
                                            currency,
                                          ),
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
                              body: !reservation.status.isCompleted
                                  ? Padding(
                                      padding: kScaffoldPadding,
                                      child: Text(
                                        LocaleKeys.reservation_not_completed
                                            .tr(),
                                        style: textTheme.titleMedium?.copyWith(
                                          color: kDarkWhiteColor500,
                                        ),
                                      ),
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        SimpleTableRow(
                                          title: LocaleKeys.payment_method.tr(),
                                          value: reservation.paymentMethod.name
                                              .tr(),
                                        ),
                                        if (isCredit || isCashCredit)
                                          SimpleTableRow(
                                            title: LocaleKeys.credit.tr(),
                                            valueWidget: MoneyText(
                                              currency: currency,
                                              value:
                                                  reservation.totalPriceCredit,
                                            ),
                                            isDark: true,
                                          ),
                                        if (isCash || isCashCredit)
                                          SimpleTableRow(
                                            title: LocaleKeys.cash.tr(),
                                            valueWidget: MoneyText(
                                              currency: currency,
                                              value: reservation.totalPriceCash,
                                            ),
                                            isDark: !(isCredit || isCashCredit),
                                          ),
                                        if (reservation.discount >
                                            0) ...<Widget>[
                                          SimpleTableRow(
                                            title: LocaleKeys.actual_price.tr(),
                                            valueWidget: MoneyText(
                                              currency: currency,
                                              value: reservation.paidPrice,
                                            ),
                                            isDark: isCashCredit,
                                          ),
                                          SimpleTableRow(
                                            title: LocaleKeys.discount.tr(),
                                            valueWidget: MoneyText(
                                              currency: currency,
                                              value: reservation.discount,
                                            ),
                                            isDark: !isCashCredit,
                                          ),
                                        ],
                                        SimpleTableRow(
                                          title: LocaleKeys.tax.tr(),
                                          valueWidget: Text(
                                            '% ${(reservation.tax * 100)}',
                                            textDirection: TextDirection.ltr,
                                          ),
                                          isDark: isCashCredit,
                                        ),
                                        SimpleTableRow(
                                          title: LocaleKeys.total_amount.tr(),
                                          valueWidget: MoneyText(
                                            currency: currency,
                                            value: reservation.totalPrice,
                                          ),
                                          isDark: !isCashCredit,
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  // Reservation actions
                  SafeArea(
                    top: false,
                    child: BlocBuilder<ReservationDetailsCubit, ReservationDetailsState>(
                      buildWhen: (
                        ReservationDetailsState previous,
                        ReservationDetailsState current,
                      ) =>
                          previous.reservation != current.reservation ||
                          previous.specialist != current.specialist ||
                          previous.requestStatus != current.requestStatus,
                      builder: (
                        BuildContext context,
                        ReservationDetailsState state,
                      ) {
                        final Reservation? reservation = state.reservation;
                    
                        // Don't show actions if reservation is not loaded yet
                        if (reservation == null) {
                          return const SizedBox.shrink();
                        }
                    
                        return Padding(
                          padding: kScaffoldPadding,
                          child: Row(
                            spacing: 14,
                            children: <Widget>[
                              // Cancel button outline
                              // Shows only if the reservation is active or completed and the user is admin.
                              if ((currentUser.role.isAdmin &&
                                      reservation.status.isCompleted) ||
                                  reservation.status.isActive)
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton(
                                    style: kRedElevatedOutlinedButtonTheme,
                                    onPressed: () {
                                      _eventSender?.addItemClickEvent(
                                        properties: <String, dynamic>{
                                          'item_type': 'reservation_action',
                                          'action': 'cancel',
                                          'reservation_id': reservation.id,
                                          'specialist_id':
                                              reservation.specialistId,
                                        },
                                      );
                    
                                      if (isFunctionActionAccessible()) {
                                        onCancel(context);
                                      }
                                    },
                                    child: Text(
                                      LocaleKeys.cancel_reservation.tr(),
                                      textAlign: TextAlign.center,
                                      style: textTheme.titleMedium?.copyWith(
                                        color: kRedColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                    
                              // Confirm button or Print invoice button
                              if ((reservation.status.isCompleted &&
                                      isInvoiceGenerationEnabled) ||
                                  reservation.status.isActive)
                                Expanded(
                                  flex: 3,
                                  child: reservation.status.isCompleted &&
                                          isInvoiceGenerationEnabled
                                      ? BlocBuilder<ReservationDetailsCubit,
                                          ReservationDetailsState>(
                                          buildWhen: (
                                            ReservationDetailsState previous,
                                            ReservationDetailsState current,
                                          ) =>
                                              previous.generateInvoiceStatus !=
                                              current.generateInvoiceStatus,
                                          builder: (
                                            BuildContext context,
                                            ReservationDetailsState state,
                                          ) =>
                                              ElevatedButton(
                                            onPressed: () {
                                              _eventSender?.addItemClickEvent(
                                                properties: <String, dynamic>{
                                                  'item_type':
                                                      'reservation_action',
                                                  'action': 'print_invoice',
                                                  'reservation_id':
                                                      reservation.id,
                                                  'specialist_id':
                                                      reservation.specialistId,
                                                },
                                              );
                    
                                              context
                                                  .read<ReservationDetailsCubit>()
                                                  .generateInvoice(
                                                    context: context,
                                                    appServices: appServices,
                                                    currency: currency,
                                                    salon: appServices.salon ??
                                                        kNullSalon,
                                                  )
                                                  .then(
                                                    (String? message) => message
                                                                .isNotBlank &&
                                                            context.mounted
                                                        ? context
                                                            .showErrorSnackBar(
                                                            message: message ??
                                                                LocaleKeys
                                                                    .error_occurred_while_generating_invoice
                                                                    .tr(),
                                                          )
                                                        : null,
                                                  );
                                            },
                                            child: AnimatedSlidingSwitcher(
                                              child: state.generateInvoiceStatus
                                                      .isLoading
                                                  ? Row(
                                                      key: const Key(
                                                        'generate_invoice_loading',
                                                      ),
                                                      spacing: 10,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: <Widget>[
                                                        const Icon(
                                                          Icons.print_outlined,
                                                          size: 24,
                                                          color: kWhiteColor,
                                                        ),
                                                        LoadingAnimationWidget
                                                            .discreteCircle(
                                                          size: 24,
                                                          color: kWhiteColor,
                                                          secondRingColor:
                                                              kBlueColor,
                                                          thirdRingColor:
                                                              kOrangeColor,
                                                        ),
                                                      ],
                                                    )
                                                  : Row(
                                                      key: const Key(
                                                        'generate_invoice',
                                                      ),
                                                      spacing: 8,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: <Widget>[
                                                        const Icon(
                                                          Icons.print_outlined,
                                                          size: 24,
                                                          color: kWhiteColor,
                                                        ),
                                                        Text(
                                                          LocaleKeys.print_invoice
                                                              .tr(),
                                                          style: textTheme
                                                              .titleMedium
                                                              ?.copyWith(
                                                            color: kWhiteColor,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                            ),
                                          ),
                                        )
                                      : reservation.status.isActive
                                          ? IndicatorButton(
                                              text: LocaleKeys.confirm.tr(),
                                              onLoadingText:
                                                  LocaleKeys.confirming.tr(),
                                              isLoading: false,
                                              onPressed: () {
                                                _eventSender?.addItemClickEvent(
                                                  properties: <String, dynamic>{
                                                    'item_type':
                                                        'confirm_reservation',
                                                    'action': 'confirm',
                                                    'reservation_id':
                                                        reservation.id,
                                                    'specialist_id':
                                                        reservation.specialistId,
                                                  },
                                                );
                    
                                                if (isFunctionActionAccessible() &&
                                                    !state.requestStatus
                                                        .isLoading) {
                                                  onConfirmReservation(context);
                                                }
                                              },
                                            )
                                          : kEmptyWidget,
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
