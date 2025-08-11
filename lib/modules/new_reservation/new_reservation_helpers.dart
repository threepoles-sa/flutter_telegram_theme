part of 'new_reservation_view.dart';

final class NewReservationHelpers {
  NewReservationHelpers._();

  static final ShareekEventTags _eventTags = ShareekEventTags.instance;
  static final EventSender? _eventSender =
      GetIt.I.isRegistered<EventSender>() ? GetIt.I<EventSender>() : null;

  static Future<void> handleReservationCreated({
    required BuildContext context,
    required StackRouter appRouter,
    required User specialist,
    required String currency,
    required Reservation reservation,
    required bool isEdit,
    required AppServices appServices,
    required TextEditingController clientNameController,
    required TextEditingController clientPhoneController,
    required FocusNode clientPhoneFocusNode,
    required GlobalKey<FormState> clientFormKey,
    Function(Reservation)? onReservationCreated,
  }) async {
    // Send reservation create/update success event
    _eventSender?.addEvent(
      AnalyticsEvent(
        isEdit
            ? _eventTags.reservationUpdateSuccess
            : _eventTags.reservationCreateSuccess,
        properties: <String, dynamic>{
          'reservation_id': reservation.id,
          'specialist_id': specialist.id,
        },
      ),
    );

    onReservationCreated?.call(reservation);

    final bool cashierMode =
        context.read<NewReservationCubit>().state.cashierMode;

    if (cashierMode) {
      clientNameController.clear();
      clientPhoneController.clear();
      clientPhoneFocusNode.unfocus();
      clientFormKey.currentState?.reset();
      context.read<NewReservationCubit>().resetForm();

      _showReservationSuccessSheet(
        context: context,
        isEdit: isEdit,
        appRouter: appRouter,
        appServices: appServices,
        specialist: specialist,
        currency: currency,
        reservation: reservation,
      );

      return;
    }

    await appRouter.maybePop().then(
      (bool value) {
        context.mounted
            ? _showReservationSuccessSheet(
                context: context,
                isEdit: isEdit,
                appRouter: appRouter,
                appServices: appServices,
                specialist: specialist,
                currency: currency,
                reservation: reservation,
              )
            : null;
      },
    );
  }

  static Future<void> _showReservationSuccessSheet({
    required BuildContext context,
    required StackRouter appRouter,
    required AppServices appServices,
    required User specialist,
    required String currency,
    required Reservation reservation,
    required bool isEdit,
  }) async {
    bool isGeneratingInvoice = false;
    !reservation.status.isCompleted
        ? context.showSuccessSnackBar(
            message: isEdit
                ? LocaleKeys.reservation_updated.tr()
                : LocaleKeys.reservation_created_successfully.tr(),
          )
        : CustomBottomSheet.show(
            context,
            height: 380,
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
                        ? LocaleKeys.reservation_confirmed_successfully.tr()
                        : isEdit
                            ? LocaleKeys.reservation_updated.tr()
                            : LocaleKeys.reservation_created_successfully.tr(),
                    style: context.textTheme.titleLarge,
                  ),
                  const Spacer(),

                  // Actions buttons
                  SafeArea(
                    top: false,
                    bottom: true,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: 14,
                      children: <Widget>[
                        // Button to close the sheet
                        Expanded(
                          child: ElevatedButton(
                            style: kElevatedOutlinedButtonTheme,
                            onPressed: () => appRouter.maybePop(),
                            child: Text(
                              LocaleKeys.close.tr(),
                            ),
                          ),
                        ),

                        // If the reservation is completed and invoice generation is enabled
                        // show the button to generate invoice
                        if (reservation.status.isCompleted &&
                            FirebaseRemoteConfig.instance.getBool(
                              RemoteConfigKeys.isInvoiceGenerationEnabled,
                            ))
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
                                  final InvoiceData invoiceData = InvoiceData(
                                    salonName: appServices.salon?.name ?? '',
                                    creatorName: specialist.name,
                                    reservation: reservation,
                                    user: appServices.user!,
                                    currency: currency,
                                  );
                                  final InvoiceHelper invoiceHelper =
                                      await InvoiceHelper.init(
                                    invoiceData: invoiceData,
                                    salonImage: appServices
                                                .salon?.imagePath.isNotBlank ??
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
                                    await context.maybePop();
                                  }
                                } catch (e, s) {
                                  logger.e(
                                    'Error generating invoice: $e',
                                    stackTrace: s,
                                  );
                                  if (context.mounted) {
                                    context.showErrorSnackBar(
                                      message: LocaleKeys.error_happened.tr(),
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
                                          LoadingAnimationWidget.discreteCircle(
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
                                            style: context.textTheme.titleMedium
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
                  ),
                ],
              ),
            ),
          );
  }

  static Future<void> onConfirmReservation({
    required BuildContext context,
    required SalonSettings salonSettings,
    required bool isEdit,
    required AppServices appServices,
    required TextEditingController clientNameController,
    required TextEditingController clientPhoneController,
    required FocusNode clientPhoneFocusNode,
    required GlobalKey<FormState> clientFormKey,
    required TextEditingController dateFieldController,
    required Future<void> Function({
      required BuildContext context,
      required StackRouter appRouter,
      required User specialist,
      required String currency,
      required Reservation reservation,
      Function(Reservation)? onReservationCreated,
    }) handleReservationCreated,
    Function(Reservation)? onReservationCreated,
    PaymentMethod? defaultPaymentMethod,
  }) async {
    // Send reservation create/update attempt event
    _eventSender?.addEvent(
      AnalyticsEvent(
        isEdit
            ? _eventTags.reservationUpdateAttempt
            : _eventTags.reservationCreateAttempt,
        properties: <String, dynamic>{},
      ),
    );

    final String currency =
        salonSettings.currency.symbol ?? salonSettings.currency.code;
    final StackRouter appRouter = context.appRouter;
    final TextTheme textTheme = context.textTheme;
    final NewReservationCubit cubit = context.read<NewReservationCubit>();
    final NewReservationState state = cubit.state;

    if (isEdit && !state.isThereAnyChanges) {
      // Send reservation create/update failure event (no changes)
      _eventSender?.addEvent(
        AnalyticsEvent(
          isEdit
              ? _eventTags.reservationUpdateFailure
              : _eventTags.reservationCreateFailure,
          properties: <String, dynamic>{
            'reason': 'no_changes',
          },
        ),
      );
      context.showWarningSnackBar(
        message: LocaleKeys.there_are_no_changes_to_save.tr(),
      );
      return;
    }

    final User specialist = state.availableUsers.firstWhere(
      (User user) => user.id == state.selectedSpecialistId,
      orElse: () => kNullUser,
    );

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
      _eventSender?.addEvent(
        AnalyticsEvent(
          isEdit
              ? _eventTags.reservationUpdateFailure
              : _eventTags.reservationCreateFailure,
          properties: <String, dynamic>{
            'reason': 'service_selection_invalid',
          },
        ),
      );
      context.showWarningSnackBar(
        message: LocaleKeys.you_should_select_service_or_package.tr(),
      );
      return;
    }

    if (isSpecialistNotSelected) {
      _eventSender?.addEvent(
        AnalyticsEvent(
          isEdit
              ? _eventTags.reservationUpdateFailure
              : _eventTags.reservationCreateFailure,
          properties: <String, dynamic>{
            'reason': 'specialist_not_selected',
          },
        ),
      );
      context.showWarningSnackBar(
        message: LocaleKeys.please_select_specialist.tr(),
      );
      return;
    }

    if (isServiceRequiredButNotSelected) {
      _eventSender?.addEvent(
        AnalyticsEvent(
          isEdit
              ? _eventTags.reservationUpdateFailure
              : _eventTags.reservationCreateFailure,
          properties: <String, dynamic>{
            'reason': 'service_required_but_not_selected',
          },
        ),
      );
      context.showWarningSnackBar(
        message: LocaleKeys.you_should_select_service_or_package.tr(),
      );
      return;
    }

    if (isClientPhoneMissing) {
      _eventSender?.addEvent(
        AnalyticsEvent(
          isEdit
              ? _eventTags.reservationUpdateFailure
              : _eventTags.reservationCreateFailure,
          properties: <String, dynamic>{
            'reason': 'client_phone_missing',
          },
        ),
      );
      context.showWarningSnackBar(
        message: LocaleKeys.please_enter_client_phone_number.tr(),
      );
      return;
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
      final double totalServicesPrice = state.selectedServices.getTotalPrice;
      final double totalServicesPackagePrice =
          state.selectedServicesPackages.getTotalPrice;
      final double actualPrice = totalServicesPrice + totalServicesPackagePrice;
      PaymentMethod selectedPaymentMethod =
          defaultPaymentMethod ?? PaymentMethod.credit;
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
        cashController.clear();
        creditController.clear();
        cash = 0;
        credit = 0;
        selectedPaymentMethod = paymentMethod;
      }

      await CustomBottomSheet.show(
        context,
        title: LocaleKeys.payment_method.tr(),
        height: 800,
        widget: (BuildContext sheetContext) => StatefulBuilder(
          builder: (
            BuildContext context,
            setState,
          ) =>
              Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(
                  top: 30.0,
                  bottom: 8,
                ),
                child: Column(
                  spacing: 12,
                  children: PaymentMethod.values.map((
                    PaymentMethod paymentMethod,
                  ) {
                    final bool isSelected =
                        selectedPaymentMethod == paymentMethod;

                    IconData icon;
                    switch (paymentMethod) {
                      case PaymentMethod.cash:
                        icon = Icons.attach_money;
                        break;
                      case PaymentMethod.credit:
                        icon = Icons.credit_card;
                        break;
                      case PaymentMethod.cash_and_credit:
                        icon = Icons.swap_horiz;
                        break;
                    }

                    return AnimatedContainer(
                      duration: kFastAnimationDuration,
                      curve: Curves.easeInOut,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color:
                              isSelected ? kPrimaryColor : kDarkWhiteColor400,
                          width: 1,
                        ),
                        color: isSelected
                            ? kPrimaryColor.withOpacity(0.1)
                            : Colors.transparent,
                      ),
                      child: ListTile(
                        leading: AnimatedOpacity(
                          duration: kFastAnimationDuration,
                          opacity: isSelected ? 1.0 : 0.6,
                          child: Icon(
                            icon,
                            color:
                                isSelected ? kPrimaryColor : kDarkWhiteColor500,
                          ),
                        ),
                        title: Text(
                          paymentMethod.name.tr(),
                          style: textTheme.titleMedium?.copyWith(
                            color:
                                isSelected ? kPrimaryColor : kDarkWhiteColor500,
                          ),
                        ),
                        trailing: OutlineRadioButton<PaymentMethod>(
                          value: paymentMethod,
                          groupValue: selectedPaymentMethod,
                          onChanged: (
                            PaymentMethod? paymentMethod,
                          ) {
                            if (paymentMethod != null) {
                              setState(
                                () => changePaymentMethod(paymentMethod),
                              );
                            }
                          },
                        ),
                        onTap: () =>
                            setState(() => changePaymentMethod(paymentMethod)),
                      ),
                    );
                  }).toList(),
                ),
              ),
              kGap30,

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
              Form(
                key: formKey,
                child: selectedPaymentMethod.isCashAndCredit
                    ? Row(
                        children: <Widget>[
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
              SafeArea(
                top: false,
                bottom: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16.0,
                  ),
                  child: Row(
                    spacing: 16,
                    children: <Widget>[
                      Flexible(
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
                      if (!selectedPaymentMethod.isCash)
                        Flexible(
                          child: ElevatedButton(
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                isSubmitReady = true;
                                Navigator.pop(context);
                              }
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              spacing: 8,
                              children: <Widget>[
                                SvgPicture.asset(
                                  AppStrings.contactlessPaymentImage,
                                  height: 30,
                                  colorFilter: const ColorFilter.mode(
                                    kWhiteColor,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                Text(
                                  LocaleKeys.pay_via_nfc.tr(),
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
      ).then(
        (value) async {
          final double totalPaid = cash + credit;
          if (isSubmitReady) {
            if (isEdit) {
              context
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
                (Either<String, Reservation> value) {
                  value.fold(
                    (String message) => context.showErrorSnackBar(
                      message: message,
                    ),
                    (Reservation reservation) => handleReservationCreated(
                      context: context,
                      reservation: reservation,
                      appRouter: appRouter,
                      onReservationCreated: onReservationCreated,
                      currency: currency,
                      specialist: specialist,
                    ),
                  );
                },
              );
            } else {
              // context
              //     .read<NewReservationCubit>()
              //     .createReservation(
              //       newReservation.copyWith(
              //         paymentMethod: selectedPaymentMethod,
              //         totalPriceCash: cash,
              //         totalPriceCredit: credit,
              //         totalPrice: totalPaid,
              //         paidPrice: actualPrice,
              //         discount: actualPrice - (cash + credit),
              //       ),
              //     )
              //     .then(
              //   (Either<String, Reservation> value) {
              //     value.fold(
              //       (String message) => context.showErrorSnackBar(
              //         message: message,
              //       ),
              //       (Reservation reservation) => handleReservationCreated(
              //         context: context,
              //         reservation: reservation,
              //         appRouter: appRouter,
              //         onReservationCreated: onReservationCreated,
              //         currency: currency,
              //         specialist: specialist,
              //       ),
              //     );
              //   },
              // );

              final NearpayHelper? nearpayHelper =
                  GetIt.I.getSafe<NearpayHelper>();

              if (nearpayHelper != null) {
                final Either<String, NearpayUser> nearPay =
                    await nearpayHelper.authenticateWithOtp(
                  context,
                  mobile: '+966598507600',
                );

                nearPay.fold(
                  (String message) => context.showErrorSnackBar(
                    message: message,
                  ),
                  (NearpayUser user) async {
                    final Either<String, TerminalConnectionModel> response   =
                        await nearpayHelper.connectTerminal();

                        response.fold(
                          (String message) => context.showErrorSnackBar(
                            message: message,
                          ),
                          (TerminalConnectionModel terminal) async {
                            await nearpayHelper.createPurchase(amount: 100);
                          },
                        );
                      },
                    );
                  }
            }
          }
        },
      );
      return;
    } else {
      if (isEdit) {
        context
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
                  onReservationCreated: onReservationCreated,
                  currency: currency,
                  specialist: specialist,
                ),
              ),
            );
      } else {
        context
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
                  onReservationCreated: onReservationCreated,
                  currency: currency,
                  specialist: specialist,
                ),
              ),
            );
      }
    }
  }

  static Future<void> pickServices({
    required BuildContext context,
    required NewReservationState state,
    required String currency,
    required TextEditingController clientNameController,
    required TextEditingController clientPhoneController,
  }) async {
    // ...full function code from previous pickServices...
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
    final TextEditingController searchController = TextEditingController();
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
          final bool hasPackagesWithNegativeDiscount = foundedServicesPackages
              .any((ServicesPackage package) => package.hasNegativeDiscount);

          return Column(
            children: <Widget>[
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
                      // searchQuery = selected == 0 ? '' : searchQuery;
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
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 18.0,
                ),
                child: BorderlessTextField(
                  labelWidget: Text(
                    LocaleKeys.search_by_service_or_package_name.tr(),
                    style: textTheme.bodyLarge?.copyWith(
                      color: kBlackColor900,
                      fontSize: 17,
                    ),
                  ),
                  onChanged: (String value) => setter(
                    () => searchQuery = value,
                  ),
                  suffixWidget: state.searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            context
                                .read<NewReservationCubit>()
                                .updateSearchQuery('');
                            searchController.clear();
                          },
                          icon: const Icon(
                            Icons.close,
                            color: kBlackColor,
                          ),
                        )
                      : const Icon(
                          Icons.search,
                          color: kBlackColor,
                        ),
                ),
              ),

              // Pricing warning info message
              if (hasPackagesWithNegativeDiscount && pageIndex == 1)
                Container(
                  margin: const EdgeInsets.fromLTRB(0, 0, 0, 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.orange.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.info_outline,
                        color: Colors.orange,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          LocaleKeys.packages_negative_discount_warning.tr(),
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: Material(
                  elevation: 0,
                  child: PageView(
                    controller: pageController,
                    onPageChanged: (int page) {
                      setter(
                        () {
                          pageIndex = page;
                          // searchQuery = page == 0 ? '' : searchQuery;
                        },
                      );
                    },
                    children: <Widget>[
                      ListView(
                        children: foundedServices.map(
                          (Service service) {
                            final bool isSelected = selectedService.any(
                              (Service s) => s.id == service.id,
                            );
                            return ServiceListTile(
                              currency: currency,
                              service: service,
                              isSelected: isSelected,
                              onTap: () => setter(
                                () => isSelected
                                    ? selectedService.removeWhere(
                                        (Service s) => s.id == service.id,
                                      )
                                    : selectedService.add(service),
                              ),
                            );
                          },
                        ).toList(),
                      ),
                      ListView(
                        children: foundedServicesPackages.map(
                          (ServicesPackage servicePackage) {
                            final bool isSelected =
                                selectedServicesPackages.any(
                              (ServicesPackage s) => s.id == servicePackage.id,
                            );
                            return ServiceListTile(
                              currency: currency,
                              service: servicePackage,
                              isSelected: isSelected,
                              onTap: () => setter(
                                () => isSelected
                                    ? selectedServicesPackages.removeWhere(
                                        (ServicesPackage s) =>
                                            s.id == servicePackage.id,
                                      )
                                    : selectedServicesPackages
                                        .add(servicePackage),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(
                                  color: servicePackage.hasNegativeDiscount
                                      ? Colors.orange
                                      : Colors.white,
                                  width: servicePackage.hasNegativeDiscount
                                      ? 1
                                      : 0,
                                ),
                              ),
                            );
                          },
                        ).toList(),
                      ),
                    ],
                  ),
                ),
              ),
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
}
