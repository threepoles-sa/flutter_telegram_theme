import 'package:auto_route/auto_route.dart';
import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:overflow_view/overflow_view.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/helper/invoice_helper.dart';
import 'package:salon_template/helper/numerical_range_formatter.dart';
import 'package:salon_template/helper/price_input_formatter.dart';
import 'package:salon_template/modules/new_reservation/cubit/new_reservation_cubit.dart';
import 'package:salon_template/modules/new_reservation/widgets/service_list_tile.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:salon_template/widgets/custom_auto_complete_text_field/custom_auto_complete_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/widgets/info_card.dart';
import 'package:salon_template/widgets/outline_radio_button.dart';
import 'package:salon_template/widgets/simple_table_row.dart';
import 'package:salon_template/widgets/small_specialist_card.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/invoice_data.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/widgets/animated_sliding_switcher.dart';
import 'package:three_poles_core_app/widgets/dial_picker.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

part 'widgets/client_form.dart';

@RoutePage()
class NewReservationView extends StatefulWidget {
  final String? reservationId;
  final Reservation? initReservation;
  final bool isEdit;

  /// On reservation created or updated.
  final void Function(Reservation)? onReservationCreated;

  const NewReservationView({
    super.key,
    @PathParam('id') this.reservationId,
    this.initReservation,
    this.onReservationCreated,
  }) : isEdit = initReservation != null || reservationId != null;

  @override
  State<NewReservationView> createState() => _NewReservationViewState();
}

class _NewReservationViewState extends State<NewReservationView> {
  final UserSettingsCubit userSettingsCubit = GetIt.I<UserSettingsCubit>();
  late final TextEditingController dateFieldController = TextEditingController(
    text: (widget.initReservation?.startTime ?? DateTime.now()).formatDate(
      dateFormat: userSettingsCubit.state.userPreferences.dateFormat,
    ),
  );

  late final TextEditingController clientNameController =
      TextEditingController(text: widget.initReservation?.client?.name);

  late final TextEditingController clientPhoneController =
      TextEditingController(text: widget.initReservation?.client?.phoneNumber);

  final FocusNode clientPhoneFocusNode = FocusNode();

  final AppServices appServices = GetIt.I.get<AppServices>();

  final ApiBaseHelper apiBaseHelper = GetIt.I.get<ApiBaseHelper>();

  late final User user = appServices.user ?? kNullUser;

  late final bool isDemoMode = appServices.salon?.status.isDemo ?? false;

  final GlobalKey<FormState> clientFormKey = GlobalKey<FormState>();

  // final GlobalKey<AutoCompleteTextFieldState<Client?>>
  //     clientNameAutoCompleteKey =
  //     GlobalKey<AutoCompleteTextFieldState<Client?>>();
  // final GlobalKey<AutoCompleteTextFieldState<Client?>>
  //     clientPhoneAutoCompleteKey =
  //     GlobalKey<AutoCompleteTextFieldState<Client?>>();

  @override
  void dispose() {
    dateFieldController.dispose();
    clientNameController.dispose();
    clientPhoneController.dispose();
    clientPhoneFocusNode.dispose();

    super.dispose();
  }

  Future<void> handleReservationCreated({
    required BuildContext context,
    required StackRouter appRouter,
    required User specialist,
    required String currency,
    required Reservation reservation,
    Function(Reservation)? onReservationCreated,
  }) async {
    onReservationCreated?.call(reservation);

    final bool cashierMode =
        context.read<NewReservationCubit>().state.cashierMode;

    if (cashierMode) {
      // Reset the form and cubit state for a new reservation
      clientNameController.clear();
      clientPhoneController.clear();
      clientPhoneFocusNode.unfocus();
      clientFormKey.currentState?.reset();
      context.read<NewReservationCubit>().resetForm();
      setState(() {});
      context.showSuccessSnackBar(
        message: widget.isEdit
            ? LocaleKeys.reservation_updated.tr()
            : LocaleKeys.reservation_created_successfully.tr(),
      );
      return;
    }

    await appRouter.maybePop().then(
      (bool value) {
        bool isGeneratingInvoice = false;
        context.mounted
            ? !reservation.status.isCompleted
                ? context.showSuccessSnackBar(
                    message: widget.isEdit
                        ? LocaleKeys.reservation_updated.tr()
                        : LocaleKeys.reservation_created_successfully.tr(),
                  )
                : CustomBottomSheet.show(
                    context,
                    height: 350,
                    widget: (BuildContext context) => StatefulBuilder(
                      builder: (BuildContext context, setState) => Column(
                        children: <Widget>[
                          Lottie.asset(
                            AppStrings.successLottie,
                            repeat: false,
                            frameRate: FrameRate.max,
                          ),
                          Text(
                            reservation.status.isCompleted
                                ? LocaleKeys.reservation_confirmed_successfully
                                    .tr()
                                : widget.isEdit
                                    ? LocaleKeys.reservation_updated.tr()
                                    : LocaleKeys
                                        .reservation_created_successfully
                                        .tr(),
                            style: context.textTheme.titleLarge,
                          ),
                          const Spacer(),

                          // Close button & Print invoice button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            spacing: 14,
                            children: <Widget>[
                              // Close button
                              Expanded(
                                child: ElevatedButton(
                                  style: kElevatedOutlinedButtonTheme,
                                  onPressed: () => appRouter.maybePop(),
                                  child: Text(
                                    LocaleKeys.close.tr(),
                                  ),
                                ),
                              ),

                              // Print invoice button
                              if (reservation.status.isCompleted)
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      try {
                                        if (isGeneratingInvoice) {
                                          return;
                                        }

                                        setState(
                                          () => isGeneratingInvoice = true,
                                        );

                                        final InvoiceData invoiceData =
                                            InvoiceData(
                                          salonName:
                                              appServices.salon?.name ?? '',
                                          creatorName: specialist.name,
                                          reservation: reservation,
                                          user: appServices.user!,
                                          currency: currency,
                                        );

                                        final InvoiceHelper invoiceHelper =
                                            await InvoiceHelper.init(
                                          invoiceData: invoiceData,
                                          salonImage: appServices.salon
                                                      ?.imagePath.isNotBlank ??
                                                  false
                                              ? NetworkImage(
                                                  appServices.salon!.imagePath!,
                                                )
                                              : null,
                                        );

                                        if (context.mounted) {
                                          await invoiceHelper
                                              .buildPdfReservationInvoice(
                                            context,
                                            invoiceData: invoiceData,
                                            language: kArLocale.languageCode,
                                            printDirectly: true,
                                          );
                                        }
                                        if (context.mounted) {
                                          // Close the bottom sheet
                                          await context.maybePop();
                                        }
                                      } catch (e, s) {
                                        logger.e(
                                          'Error generating invoice: $e',
                                          stackTrace: s,
                                        );

                                        if (context.mounted) {
                                          context.showErrorSnackBar(
                                            message:
                                                LocaleKeys.error_happened.tr(),
                                          );
                                        }
                                      } finally {
                                        setState(
                                          () => isGeneratingInvoice = false,
                                        );
                                      }
                                    },
                                    child: AnimatedSlidingSwitcher(
                                      child: isGeneratingInvoice
                                          ? Row(
                                              key: const Key(
                                                'generate_invoice_loading',
                                              ),
                                              spacing: 10,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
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
                                                  secondRingColor: kBlueColor,
                                                  thirdRingColor: kOrangeColor,
                                                ),
                                              ],
                                            )
                                          : Row(
                                              key: const Key(
                                                'generate_invoice',
                                              ),
                                              spacing: 8,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: <Widget>[
                                                const Icon(
                                                  Icons.print_outlined,
                                                  size: 24,
                                                  color: kWhiteColor,
                                                ),
                                                Text(
                                                  LocaleKeys.print_invoice.tr(),
                                                  style: context
                                                      .textTheme.titleMedium
                                                      ?.copyWith(
                                                    color: kWhiteColor,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
            : null;
      },
    );
  }

  bool isFunctionActionAccessible(BuildContext context) =>
      appServices.isFunctionAccessible(
        action: FunctionAction.addReservation,
        showSheet: true,
        context: context,
      );

  Future<void> onConfirmReservation(
    BuildContext context,
    SalonSettings salonSettings,
  ) async {
    final String currency =
        salonSettings.currency.symbol ?? salonSettings.currency.code;
    final StackRouter appRouter = context.appRouter;
    final TextTheme textTheme = context.textTheme;
    final NewReservationCubit cubit = context.read<NewReservationCubit>();
    final NewReservationState state = cubit.state;

    if (widget.isEdit && !state.isThereAnyChanges) {
      return context.showWarningSnackBar(
        message: LocaleKeys.there_are_no_changes_to_save.tr(),
      );
    }

    final User specialist = state.availableUsers.firstWhere(
      (User user) => user.id == state.selectedSpecialistId,
      orElse: () => kNullUser,
    );

    // Validate the reservation form: ensure services, specialist, and client data are properly filled
    final bool isServiceSelectionInvalid = state.selectedServices.isEmpty &&
        state.selectedServicesPackages.isEmpty &&
        state.isDone;

    final bool isSpecialistNotSelected = state.selectedSpecialistId == null;

    final bool isServiceRequiredButNotSelected =
        !(salonSettings.enableBookWithoutService) &&
            state.selectedServices.isEmpty &&
            state.selectedServicesPackages.isEmpty;

    final bool isClientPhoneMissing =
        state.isClintDataEnabled && clientPhoneController.text.isEmpty;

    if (isServiceSelectionInvalid) {
      return context.showWarningSnackBar(
        message: LocaleKeys.you_should_select_service_or_package.tr(),
      );
    }

    if (isSpecialistNotSelected ||
        isServiceRequiredButNotSelected ||
        isClientPhoneMissing) {
      return context.showWarningSnackBar(
        message: LocaleKeys.please_fill_out_the_form.tr(),
      );
    }

    final double totalPrice = state.selectedServices.getTotalPrice +
        state.selectedServicesPackages.getTotalPrice;
    final Reservation newReservation = state.reservation != null
        ? state.reservation!.copyWith(
            specialistId: state.selectedSpecialistId,
            startTime: state.selectedTime,
            finishTime: state.selectedTime.add(
              const Duration(minutes: 10),
            ),
            paidPrice: totalPrice,
            status:
                state.isDone ? ElementStatus.completed : ElementStatus.active,
            services: state.selectedServices,
            servicesPackage: state.selectedServicesPackages,
          )
        : Reservation(
            id: '0',
            createdBy: appServices.user?.id ?? '0',
            specialistId: state.selectedSpecialistId ?? '0',
            closingCause: '',
            totalPriceCredit: 0,
            totalPriceCash: 0,
            totalPrice: 0,
            paidPrice: totalPrice,
            discount: 0,
            totalTax: totalPrice * 0.15,
            tax: 0.15,
            startTime: state.selectedTime,
            finishTime: state.selectedTime.add(
              const Duration(minutes: 10),
            ),
            status:
                state.isDone ? ElementStatus.completed : ElementStatus.active,
            services: state.selectedServices,
            servicesPackage: state.selectedServicesPackages,
            timeCreated: DateTime.now(),
            paymentMethod: PaymentMethod.credit,
          );

    if (state.isDone) {
      // // Check of the time isn't in the past
      // if (state.selectedTime.isAfter(DateTime.now())) {
      //   return context.showWarningSnackBar(
      //     message: LocaleKeys
      //         .you_cannot_create_a_completed_reservation_in_the_future
      //         .tr(),
      //   );
      // }

      // Show payment sheet
      final double totalServicesPrice = state.selectedServices.getTotalPrice;
      final double totalServicesPackagePrice =
          state.selectedServicesPackages.getTotalPrice;
      final double actualPrice = totalServicesPrice + totalServicesPackagePrice;
      PaymentMethod selectedPaymentMethod = PaymentMethod.credit;
      final TextEditingController cashController = TextEditingController();
      final TextEditingController creditController = TextEditingController(
        text: actualPrice.toString(),
      );
      final FocusNode creditFocusNode = FocusNode();
      final GlobalKey<FormState> formKey = GlobalKey<FormState>();
      double cash = 0;
      double credit = actualPrice;
      bool isSubmitReady = false;

      void changePaymentMethod(
        PaymentMethod paymentMethod,
      ) {
        // Reset all data
        cashController.clear();
        creditController.clear();
        cash = 0;
        credit = 0;

        selectedPaymentMethod = paymentMethod;
      }

      await CustomBottomSheet.show(
        context,
        title: LocaleKeys.payment_method.tr(),
        height: 500,
        widget: (BuildContext sheetContext) => StatefulBuilder(
          builder: (
            BuildContext context,
            setState,
          ) =>
              Column(
            children: <Widget>[
              // Payment methods
              Padding(
                padding: const EdgeInsets.only(
                  top: 30.0,
                  bottom: 8,
                ),
                child: SizedBox(
                  height: 54,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: PaymentMethod.values.map((
                      PaymentMethod paymentMethod,
                    ) {
                      final bool isSelected =
                          selectedPaymentMethod == paymentMethod;

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(
                          () => changePaymentMethod(
                            paymentMethod,
                          ),
                        ),
                        child: Container(
                          margin: const EdgeInsetsDirectional.only(
                            bottom: 12.0,
                            end: 8,
                          ),
                          decoration: kContainerDecoration.copyWith(
                            color: isSelected ? kPrimaryColor100 : kWhiteColor,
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
                                groupValue: selectedPaymentMethod,
                                onChanged: (
                                  PaymentMethod? paymentMethod,
                                ) =>
                                    paymentMethod == null
                                        ? null
                                        : setState(() {
                                            changePaymentMethod(
                                              paymentMethod,
                                            );
                                          }),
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
              ),

              // Total cost editing
              Form(
                key: formKey,
                child: selectedPaymentMethod.isCashAndCredit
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
                              onEditingComplete: () =>
                                  creditFocusNode.requestFocus(),
                              onChanged: (String value) {
                                final double cashValue = double.tryParse(
                                      value,
                                    ) ??
                                    0;

                                setState(() => cash = cashValue);
                              },
                              inputFormatters: <TextInputFormatter>[
                                PriceInputFormatter(),
                                NumericalRangeFormatter(
                                  min: 0,
                                  max: actualPrice - credit,
                                ),
                              ],
                              validator: (
                                String? value,
                              ) =>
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
                              onChanged: (
                                String value,
                              ) {
                                final double creditValue = double.tryParse(
                                      value,
                                    ) ??
                                    0;

                                setState(
                                  () {
                                    credit = creditValue;
                                  },
                                );
                              },
                              inputFormatters: <TextInputFormatter>[
                                PriceInputFormatter(),
                                NumericalRangeFormatter(
                                  min: 0,
                                  max: actualPrice - cash,
                                ),
                              ],
                              validator: (
                                String? value,
                              ) =>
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
                          final double priceValue = double.tryParse(
                                value,
                              ) ??
                              0;

                          setState(
                            () {
                              selectedPaymentMethod.isCash
                                  ? cash = priceValue
                                  : credit = priceValue;
                            },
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
                        validator: (
                          String? value,
                        ) =>
                            FormValidator.required(
                          value,
                          selectedPaymentMethod.isCash
                              ? LocaleKeys.enter_total_cash_cost.tr()
                              : LocaleKeys.enter_total_credit_cost.tr(),
                        ),
                      ),
              ),
              const Spacer(),

              // Confirm button
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 16.0,
                ),
                child: ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      isSubmitReady = true;
                      Navigator.pop(context);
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
          isSubmitReady
              ? widget.isEdit
                  ? context
                      .read<NewReservationCubit>()
                      .updateReservation(
                        newReservation.copyWith(
                          paymentMethod: selectedPaymentMethod,
                          totalPriceCash: cash,
                          totalPriceCredit: credit,
                          totalPrice: totalPaid,
                          paidPrice: actualPrice,
                          discount: actualPrice - (cash + credit),
                        ),
                      )
                      .then(
                      (
                        Either<String, Reservation> value,
                      ) {
                        value.fold(
                          (String message) => context.showErrorSnackBar(
                            message: message,
                          ),
                          (
                            Reservation reservation,
                          ) =>
                              handleReservationCreated(
                            context: context,
                            reservation: reservation,
                            appRouter: appRouter,
                            onReservationCreated: widget.onReservationCreated,
                            currency: currency,
                            specialist: specialist,
                          ),
                        );
                      },
                    )
                  : context
                      .read<NewReservationCubit>()
                      .createReservation(
                        newReservation.copyWith(
                          paymentMethod: selectedPaymentMethod,
                          totalPriceCash: cash,
                          totalPriceCredit: credit,
                          totalPrice: totalPaid,
                          paidPrice: actualPrice,
                          discount: actualPrice - (cash + credit),
                        ),
                      )
                      .then((
                      Either<String, Reservation> value,
                    ) {
                      value.fold(
                        (String message) => context.showErrorSnackBar(
                          message: message,
                        ),
                        (Reservation reservation) => handleReservationCreated(
                          context: context,
                          reservation: reservation,
                          appRouter: appRouter,
                          onReservationCreated: widget.onReservationCreated,
                          currency: currency,
                          specialist: specialist,
                        ),
                      );
                    })
              : null;
        },
      );
    } else {
      widget.isEdit
          ? context
              .read<NewReservationCubit>()
              .updateReservation(newReservation)
              .then(
                (
                  Either<String, Reservation> value,
                ) =>
                    value.fold(
                  (String message) => context.showErrorSnackBar(
                    message: message,
                  ),
                  (Reservation reservation) => handleReservationCreated(
                    context: context,
                    reservation: reservation,
                    appRouter: appRouter,
                    onReservationCreated: widget.onReservationCreated,
                    currency: currency,
                    specialist: specialist,
                  ),
                ),
              )
          : context
              .read<NewReservationCubit>()
              .createReservation(newReservation)
              .then(
                (
                  Either<String, Reservation> value,
                ) =>
                    value.fold(
                  (String message) => context.showErrorSnackBar(
                    message: message,
                  ),
                  (Reservation reservation) => handleReservationCreated(
                    context: context,
                    reservation: reservation,
                    appRouter: appRouter,
                    onReservationCreated: widget.onReservationCreated,
                    currency: currency,
                    specialist: specialist,
                  ),
                ),
              );
    }
  }

  Future<void> pickServices({
    required BuildContext context,
    required NewReservationState state,
    required String currency,
  }) async {
    final Size size = context.mediaQuery.size;
    final TextTheme textTheme = context.textTheme;

    String searchQuery = '';
    final List<Service> selectedService = state.selectedServices.toList();
    final List<ServicesPackage> selectedServicesPackages =
        state.selectedServicesPackages.toList();
    final List<Service> availableServices = state.availableServices;
    final List<ServicesPackage> availableServicesPackages =
        state.availableServicesPackages;

    final PageController pageController = PageController();
    int pageIndex = 0;

    await CustomBottomSheet.show(
      context,
      height: size.height * 0.8,
      title: LocaleKeys.select_service_and_package.tr(),
      widget: (BuildContext sheetContext) => StatefulBuilder(
        builder: (
          BuildContext context,
          setter,
        ) {
          final List<Service> foundedServices =
              availableServices.search(searchQuery);
          final List<ServicesPackage> foundedServicesPackages =
              availableServicesPackages.search(searchQuery);

          return Column(
            children: <Widget>[
              // Services & packages toggle buttons
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12.0,
                ),
                child: LayoutBuilder(
                  builder: (
                    BuildContext context,
                    BoxConstraints constraints,
                  ) =>
                      ToggleButtons(
                    isSelected: <bool>[
                      pageIndex == 0,
                      pageIndex == 1,
                    ],
                    constraints: BoxConstraints.expand(
                      width: constraints.maxWidth * 0.45,
                    ),
                    onPressed: (int selected) {
                      pageIndex = selected;
                      searchQuery = selected == 0 ? '' : searchQuery;
                      pageController.animateToPage(
                        selected,
                        duration: kThemeAnimationDuration,
                        curve: Curves.easeInOut,
                      );
                    },
                    children: <Widget>[
                      ToggleOption(
                        isSelected: pageIndex == 0,
                        title: LocaleKeys.services.tr(),
                      ),
                      ToggleOption(
                        isSelected: pageIndex == 1,
                        title: LocaleKeys.services_packages.tr(),
                      ),
                    ],
                  ),
                ),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 18.0,
                ),
                child: BorderlessTextField(
                  labelWidget: Text(
                    LocaleKeys.search_by_service_or_package_name.tr(),
                    style: textTheme.bodyLarge?.copyWith(
                      color: kDarkWhiteColor400,
                      fontSize: 17,
                    ),
                  ),
                  onChanged: (String value) => setter(
                    () => searchQuery = value,
                  ),
                  suffixWidget: const Icon(
                    Icons.search,
                    color: kBlackColor,
                  ),
                ),
              ),

              // Services & packages list
              Expanded(
                child: Material(
                  elevation: 0,
                  child: PageView(
                    controller: pageController,
                    onPageChanged: (int page) {
                      setter(
                        () {
                          pageIndex = page;
                          searchQuery = page == 0 ? '' : searchQuery;
                        },
                      );
                    },
                    children: <Widget>[
                      // Services
                      ListView(
                        children: <Widget>[
                          for (Service service in foundedServices)
                            ServiceListTile(
                              currency: currency,
                              service: service,
                              isSelected: selectedService.contains(
                                service,
                              ),
                              onTap: () => setter(
                                () => selectedService.onSelect(
                                  service,
                                ),
                              ),
                            ),
                        ],
                      ),

                      // Services packages
                      ListView(
                        children: <Widget>[
                          for (ServicesPackage servicePackage
                              in foundedServicesPackages)
                            ServiceListTile(
                              currency: currency,
                              service: servicePackage,
                              isSelected: selectedServicesPackages.contains(
                                servicePackage,
                              ),
                              onTap: () => setter(
                                () => selectedServicesPackages.onSelect(
                                  servicePackage,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Confirm button
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 18.0,
                ),
                child: ElevatedButton(
                  child: Text(
                    LocaleKeys.save_options.tr(),
                  ),
                  onPressed: () =>
                      Navigator.pop(context, <String, List<Object>>{
                    'selectedServices': selectedService,
                    'selectedServicesPackages': selectedServicesPackages,
                  }),
                ),
              ),
            ],
          );
        },
      ),
    ).then((value) {
      if (!context.mounted) {
        return;
      }

      final Map<String, List<Object>>? data = value;

      if (data != null) {
        context.read<NewReservationCubit>().updateSelectedServices(
              data['selectedServices'] as List<Service>,
            );
        context.read<NewReservationCubit>().updateSelectedServicesPackages(
              data['selectedServicesPackages'] as List<ServicesPackage>,
            );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    const EdgeInsetsGeometry widgetPadding =
        EdgeInsets.symmetric(vertical: 12, horizontal: 26);
    final Size size = context.mediaQuery.size;

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isEdit
                ? LocaleKeys.editing_reservation.tr()
                : LocaleKeys.adding_reservation.tr(),
          ),
          automaticallyImplyLeading: true,
        ),
        body: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<NewReservationCubit>(
              create: (BuildContext context) {
                final NewReservationCubit cubit = NewReservationCubit(
                  ReservationRepository(
                    salonId: appServices.salon?.id,
                    userId: appServices.user?.id,
                    apiBaseHelper: apiBaseHelper,
                  ),
                  ServicesRepository(
                    salonId: appServices.salon?.id,
                    userId: appServices.user?.id,
                    apiBaseHelper: apiBaseHelper,
                  ),
                  UserRepository(
                    salonId: appServices.salon?.id,
                    userId: appServices.user?.id,
                    apiBaseHelper: apiBaseHelper,
                  ),
                  reservationId: widget.reservationId,
                  isDemoMode: isDemoMode,
                  reservation: widget.initReservation,
                  client: widget.initReservation?.client,
                  availableServices:
                      isDemoMode ? DummyData.services : <Service>[],
                  availableServicesPackages: isDemoMode
                      ? DummyData.servicesPackages
                      : <ServicesPackage>[],
                  availableUsers:
                      isDemoMode ? DummyData.usersWithoutAdmin : <User>[],
                );
                cubit
                    .insertSalonData(
                      userPreferences:
                          GetIt.I<UserSettingsCubit>().state.userPreferences,
                      currentSpecialistId:
                          user.role.isSpecialist ? user.id : null,
                    )
                    .then(
                      (Either<String, Reservation?> value) => value.fold(
                        (String l) => CustomSnackBar.error(context, message: l),
                        (Reservation? r) {
                          if (r != null) {
                            // Set client data, if it exists
                            dateFieldController.text = r.startTime.formatDate(
                              dateFormat: context
                                  .read<UserSettingsCubit>()
                                  .state
                                  .userPreferences
                                  .dateFormat,
                            );
                            if (r.client != null) {
                              clientNameController.text = r.client?.name ?? '';
                              clientPhoneController.text =
                                  r.client?.phoneNumber ?? '';
                            }
                          }
                        },
                      ),
                    );
                return cubit;
              },
            ),
            BlocProvider<UserSettingsCubit>.value(
              value: GetIt.I<UserSettingsCubit>(),
            ),
          ],
          child: BlocSelector<UserSettingsCubit, UserSettingsState,
              Tuple2<String, SalonSettings>>(
            selector: (UserSettingsState state) =>
                Tuple2<String, SalonSettings>(
              state.userPreferences.dateFormat,
              state.salonSettings ?? const SalonSettings(),
            ),
            builder: (
              BuildContext context,
              Tuple2<String, SalonSettings> settings,
            ) {
              final String dateFormat = settings.value1;
              final SalonSettings salonSettings = settings.value2;
              final String currency =
                  salonSettings.currency.symbol ?? salonSettings.currency.code;

              return BlocBuilder<NewReservationCubit, NewReservationState>(
                buildWhen: (
                  NewReservationState previous,
                  NewReservationState current,
                ) =>
                    previous.moduleStatus != current.moduleStatus,
                builder: (BuildContext context, NewReservationState state) =>
                    state.moduleStatus.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : Column(
                            children: <Widget>[
                              Expanded(
                                child: ListView(
                                  padding: const EdgeInsets.only(bottom: 70),
                                  children: <Widget>[
                                    BlocBuilder<NewReservationCubit,
                                        NewReservationState>(
                                      buildWhen: (
                                        NewReservationState previous,
                                        NewReservationState current,
                                      ) =>
                                          previous.cashierMode !=
                                          current.cashierMode,
                                      builder: (
                                        BuildContext context,
                                        NewReservationState state,
                                      ) =>
                                          GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => context
                                            .read<NewReservationCubit>()
                                            .setCashierMode(!state.cashierMode),
                                        child: Padding(
                                          padding: kScaffoldPadding.copyWith(
                                            bottom: 0,
                                          ),
                                          child: ListTile(
                                            tileColor: kTransparent,
                                            leading: Checkbox(
                                              value: state.cashierMode,
                                              onChanged: (bool? value) {
                                                context
                                                    .read<NewReservationCubit>()
                                                    .setCashierMode(
                                                      value ?? false,
                                                    );
                                              },
                                            ),
                                            title: Text(
                                              LocaleKeys.cashier_mode.tr(),
                                              style:
                                                  context.textTheme.titleMedium,
                                            ),
                                            subtitle: Text(
                                              LocaleKeys
                                                  .cashier_mode_description
                                                  .tr(),
                                              style: context
                                                  .textTheme.bodyMedium
                                                  ?.copyWith(
                                                color: kDarkWhiteColor400,
                                              ),
                                            ),
                                            onTap: () => context
                                                .read<NewReservationCubit>()
                                                .setCashierMode(
                                                  !state.cashierMode,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Time picker & reservation status
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      margin: const EdgeInsets.fromLTRB(
                                        14,
                                        0,
                                        14,
                                        14,
                                      ),
                                      decoration: const BoxDecoration(
                                        borderRadius: kDefaultRadius,
                                        border: Border.fromBorderSide(
                                          BorderSide(
                                            color: kWhiteColor100,
                                          ),
                                        ),
                                      ),
                                      child: Column(
                                        children: <Widget>[
                                          // Reservation status is done or not
                                          Center(
                                            child: BlocBuilder<
                                                NewReservationCubit,
                                                NewReservationState>(
                                              buildWhen: (
                                                NewReservationState previous,
                                                NewReservationState current,
                                              ) =>
                                                  previous.isDone !=
                                                  current.isDone,
                                              builder: (
                                                BuildContext context,
                                                NewReservationState state,
                                              ) =>
                                                  Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 14,
                                                ),
                                                child: ToggleButtons(
                                                  isSelected: <bool>[
                                                    state.isDone,
                                                    !state.isDone,
                                                  ],
                                                  onPressed: (int selected) => context
                                                      .read<
                                                          NewReservationCubit>()
                                                      .updateReservationStatus(
                                                        selected == 0,
                                                      ),
                                                  children: <Widget>[
                                                    ToggleOption(
                                                      isSelected: state.isDone,
                                                      title: LocaleKeys
                                                          .completed
                                                          .tr(),
                                                      minWidth:
                                                          size.width * .25,
                                                    ),
                                                    ToggleOption(
                                                      isSelected: !state.isDone,
                                                      title: LocaleKeys.new_word
                                                          .tr(),
                                                      minWidth:
                                                          size.width * .25,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),

                                          // Reservation date
                                          Padding(
                                            padding: widgetPadding,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                BlocBuilder<NewReservationCubit,
                                                    NewReservationState>(
                                                  builder: (
                                                    BuildContext context,
                                                    NewReservationState state,
                                                  ) {
                                                    final DateTime startDate =
                                                        state.selectedTime;
                                                    return BorderlessTextField(
                                                      enabled: false,
                                                      controller:
                                                          dateFieldController,
                                                      onTap: () async {
                                                        final DateTime?
                                                            pickedDate =
                                                            await DateTimeHelper
                                                                .datePicker(
                                                          context: context,
                                                          title: LocaleKeys
                                                              .reservation_date
                                                              .tr(),
                                                          initialDate:
                                                              startDate,
                                                          maxDate:
                                                              DateTime.now(),
                                                        );
                                                        dateFieldController
                                                            .text = pickedDate
                                                                ?.formatDate(
                                                              dateFormat:
                                                                  dateFormat,
                                                            ) ??
                                                            dateFieldController
                                                                .text;

                                                        if (pickedDate !=
                                                                null &&
                                                            context.mounted) {
                                                          context
                                                              .read<
                                                                  NewReservationCubit>()
                                                              .updateSelectedDate(
                                                                DateTime(
                                                                  pickedDate
                                                                      .year,
                                                                  pickedDate
                                                                      .month,
                                                                  pickedDate
                                                                      .day,
                                                                ),
                                                              );
                                                        }
                                                      },
                                                      labelWidget: RichText(
                                                        text: TextSpan(
                                                          text: LocaleKeys
                                                              .reservation_date
                                                              .tr(),
                                                          style: textTheme
                                                              .titleSmall
                                                              ?.copyWith(
                                                            color:
                                                                kWhiteColor300,
                                                          ),
                                                          children: const <InlineSpan>[
                                                            kMandatoryField,
                                                          ],
                                                        ),
                                                      ),
                                                      suffixWidget: const Icon(
                                                        Icons
                                                            .calendar_today_rounded,
                                                        color: kBlackColor,
                                                      ),
                                                      validator: (
                                                        String? value,
                                                      ) =>
                                                          value.isBlank
                                                              ? LocaleKeys
                                                                  .add_purchase_date
                                                                  .tr()
                                                              : null,
                                                    );
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),

                                          // Time
                                          Theme(
                                            data: ThemeData(
                                              cupertinoOverrideTheme:
                                                  CupertinoThemeData(
                                                primaryColor: kPrimaryColor,
                                                brightness: Brightness.light,
                                                textTheme:
                                                    CupertinoTextThemeData(
                                                  textStyle: textTheme
                                                      .titleLarge
                                                      ?.copyWith(
                                                    color: kRedColor,
                                                  ),
                                                  dateTimePickerTextStyle:
                                                      textTheme.titleLarge
                                                          ?.copyWith(
                                                    color: kPrimaryColor,
                                                    decorationColor:
                                                        kPrimaryColor,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            child: Localizations(
                                              locale: kEnLocale,
                                              delegates: const <LocalizationsDelegate<
                                                  dynamic>>[
                                                GlobalMaterialLocalizations
                                                    .delegate,
                                                GlobalWidgetsLocalizations
                                                    .delegate,
                                                GlobalCupertinoLocalizations
                                                    .delegate,
                                              ],
                                              child: SizedBox(
                                                height: 300,
                                                child: ScrollConfiguration(
                                                  behavior: kIsWeb
                                                      ? const ScrollBehavior()
                                                          .copyWith(
                                                          dragDevices: <PointerDeviceKind>{
                                                            PointerDeviceKind
                                                                .mouse,
                                                          },
                                                        )
                                                      : const ScrollBehavior(),
                                                  child: BlocBuilder<
                                                      NewReservationCubit,
                                                      NewReservationState>(
                                                    buildWhen: (
                                                      NewReservationState
                                                          previous,
                                                      NewReservationState
                                                          current,
                                                    ) =>
                                                        previous.selectedTime !=
                                                            current
                                                                .selectedTime ||
                                                        previous.isSelectedTimeAuto !=
                                                            current
                                                                .isSelectedTimeAuto,
                                                    builder: (
                                                      BuildContext context,
                                                      NewReservationState state,
                                                    ) =>
                                                        NotificationListener<
                                                            ScrollNotification>(
                                                      child:
                                                          CupertinoDatePicker(
                                                        key: state
                                                                .isSelectedTimeAuto
                                                            ? ValueKey<
                                                                DateTime>(
                                                                state
                                                                    .selectedTime,
                                                              )
                                                            : const ValueKey<
                                                                String>(
                                                                'timePicker',
                                                              ),
                                                        initialDateTime:
                                                            state.selectedTime,
                                                        use24hFormat: false,
                                                        mode:
                                                            CupertinoDatePickerMode
                                                                .time,
                                                        onDateTimeChanged: (
                                                          DateTime dateTime,
                                                        ) =>
                                                            context
                                                                .read<
                                                                    NewReservationCubit>()
                                                                .updateSelectedTime(
                                                                  dateTime,
                                                                ),
                                                      ),
                                                      onNotification: (
                                                        ScrollNotification
                                                            value,
                                                      ) {
                                                        value is ScrollUpdateNotification ||
                                                                value
                                                                    is ScrollStartNotification ||
                                                                value
                                                                    is OverscrollNotification
                                                            ? context
                                                                .read<
                                                                    NewReservationCubit>()
                                                                .onTimeChange()
                                                            : context
                                                                .read<
                                                                    NewReservationCubit>()
                                                                .validateForm(
                                                                  null,
                                                                );
                                                        return false;
                                                      },
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Specialist picker if the user is admin or supervisor
                                    if (user.role.isNotSpecialist) ...<Widget>[
                                      // User title
                                      Padding(
                                        padding: widgetPadding,
                                        child: RichText(
                                          text: TextSpan(
                                            text: LocaleKeys.select_specialist
                                                .tr(),
                                            style:
                                                textTheme.titleMedium?.copyWith(
                                              color: kBlackColor,
                                            ),
                                            children: <InlineSpan>[
                                              TextSpan(
                                                text: ' *',
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                  color: kRedColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      // User list
                                      SizedBox(
                                        height: 110,
                                        child: BlocBuilder<NewReservationCubit,
                                            NewReservationState>(
                                          buildWhen: (
                                            NewReservationState previous,
                                            NewReservationState current,
                                          ) =>
                                              previous.availableUsers !=
                                                  current.availableUsers ||
                                              previous.selectedSpecialistId !=
                                                  current.selectedSpecialistId,
                                          builder: (
                                            BuildContext context,
                                            NewReservationState state,
                                          ) =>
                                              state.availableUsers.isEmpty
                                                  ? Center(
                                                      child: Text(
                                                        LocaleKeys
                                                            .you_dont_have_specialists_in_your_salon
                                                            .tr(),
                                                        softWrap: true,
                                                        maxLines: 3,
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: textTheme
                                                            .titleMedium
                                                            ?.copyWith(
                                                          color: kGrayColor500,
                                                        ),
                                                      ),
                                                    )
                                                  : ListView(
                                                      scrollDirection:
                                                          Axis.horizontal,
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 18,
                                                      ),
                                                      children:
                                                          state.availableUsers
                                                              .map(
                                                                (User specialist) =>
                                                                    SmallSpecialistCard(
                                                                  specialist:
                                                                      specialist,
                                                                  isSelected: state
                                                                          .selectedSpecialistId ==
                                                                      specialist
                                                                          .id,
                                                                  onTap: () => context
                                                                      .read<
                                                                          NewReservationCubit>()
                                                                      .onSelectSpecialist(
                                                                        specialist.id ??
                                                                            '0',
                                                                      ),
                                                                ),
                                                              )
                                                              .toList(),
                                                    ),
                                        ),
                                      ),
                                    ],

                                    // Services picker
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        24,
                                        24,
                                        24,
                                        16,
                                      ),
                                      child: BlocBuilder<NewReservationCubit,
                                          NewReservationState>(
                                        buildWhen: (
                                          NewReservationState previous,
                                          NewReservationState current,
                                        ) =>
                                            previous.selectedServicesPackages !=
                                                current
                                                    .selectedServicesPackages ||
                                            previous.selectedServices !=
                                                current.selectedServices,
                                        builder: (
                                          BuildContext context,
                                          NewReservationState state,
                                        ) =>
                                            GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () => pickServices(
                                            context: context,
                                            state: state,
                                            currency: currency,
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: <Widget>[
                                              // Title & Selected services list
                                              Flexible(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: <Widget>[
                                                    // Title
                                                    RichText(
                                                      text: TextSpan(
                                                        text: LocaleKeys
                                                            .select_service_and_package
                                                            .tr(),
                                                        style: textTheme
                                                            .titleMedium
                                                            ?.copyWith(
                                                          color: kBlackColor,
                                                        ),
                                                        children: <InlineSpan>[
                                                          TextSpan(
                                                            text: ' *',
                                                            style: textTheme
                                                                .titleMedium
                                                                ?.copyWith(
                                                              color: kRedColor,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),

                                                    // Selected services list
                                                    OverflowView.flexible(
                                                      spacing: 6,
                                                      direction:
                                                          Axis.horizontal,
                                                      children: <Widget>[
                                                        for (ServicesPackage service
                                                            in state
                                                                .selectedServicesPackages)
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(
                                                              4,
                                                            ),
                                                            decoration:
                                                                BoxDecoration(
                                                              color:
                                                                  kWhiteColor100,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                50,
                                                              ),
                                                            ),
                                                            child: Text(
                                                              service.name,
                                                              style: textTheme
                                                                  .bodyMedium!
                                                                  .copyWith(
                                                                color:
                                                                    kGrayColor500,
                                                              ),
                                                            ),
                                                          ),
                                                        for (Service service
                                                            in state
                                                                .selectedServices)
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(
                                                              4,
                                                            ),
                                                            decoration:
                                                                BoxDecoration(
                                                              color:
                                                                  kWhiteColor100,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                50,
                                                              ),
                                                            ),
                                                            child: Text(
                                                              service.name,
                                                              style: textTheme
                                                                  .bodyMedium!
                                                                  .copyWith(
                                                                color:
                                                                    kGrayColor500,
                                                              ),
                                                            ),
                                                          ),
                                                      ],
                                                      builder: (
                                                        BuildContext context,
                                                        int remainingItemCount,
                                                      ) =>
                                                          Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(4),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: kWhiteColor100,
                                                          shape:
                                                              BoxShape.circle,
                                                          border: Border.all(
                                                            color:
                                                                kCardBorderColor,
                                                            width: 1,
                                                          ),
                                                        ),
                                                        child: Text(
                                                          '+$remainingItemCount',
                                                          style: textTheme
                                                              .bodyMedium!
                                                              .copyWith(
                                                            color:
                                                                kGrayColor500,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              // Arrow icon
                                              const Icon(
                                                Icons.arrow_forward_ios,
                                                size: 16,
                                                color: kDarkWhiteColor400,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Client
                                    ClientForm(
                                      widgetPadding: widgetPadding,
                                      clientFormKey: clientFormKey,
                                      clientNameController:
                                          clientNameController,
                                      clientPhoneController:
                                          clientPhoneController,
                                      clientPhoneFocusNode:
                                          clientPhoneFocusNode,
                                      // clientNameAutoCompleteKey:
                                      //     clientNameAutoCompleteKey,
                                      // clientPhoneAutoCompleteKey:
                                      //     clientPhoneAutoCompleteKey,
                                    ),
                                  ],
                                ),
                              ),

                              // Confirm button
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  8,
                                  14,
                                  20,
                                ),
                                child: BlocBuilder<NewReservationCubit,
                                    NewReservationState>(
                                  builder: (
                                    BuildContext context,
                                    NewReservationState state,
                                  ) =>
                                      IndicatorButton(
                                    text: LocaleKeys.confirm.tr(),
                                    isLoading: state.requestStatus.isLoading,
                                    onLoadingText: widget.isEdit
                                        ? LocaleKeys.saving_changes.tr()
                                        : LocaleKeys.confirming.tr(),
                                    onPressed: () async {
                                      if (state.requestStatus.isLoading) {
                                        return;
                                      }

                                      if (!isFunctionActionAccessible(
                                        context,
                                      )) {
                                        return;
                                      }

                                      if (!state.requestStatus.isLoading) {
                                        // Check if the client data is enabled and validate the form
                                        if (state.isClintDataEnabled) {
                                          if (!clientFormKey.currentState!
                                              .validate()) {
                                            return;
                                          }
                                        }
                                        onConfirmReservation(
                                          context,
                                          salonSettings,
                                        );
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
              );
            },
          ),
        ),
      ),
    );
  }
}
