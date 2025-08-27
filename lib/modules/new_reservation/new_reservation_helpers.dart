part of 'new_reservation_view.dart';

final class NewReservationHelpers {
  NewReservationHelpers._();

  static final ShareekEventTags _eventTags = ShareekEventTags.instance;
  static final EventSender? _eventSender =
      GetIt.I.isRegistered<EventSender>() ? GetIt.I<EventSender>() : null;

  static Future<void> handleCreatedReservation({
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
    reservation.status.isCompleted || reservation.paymentStatus == PaymentStatus.succeeded
        ? CustomBottomSheet.show(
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
          )
        : context.showSuccessSnackBar(
            message: isEdit
                ? LocaleKeys.reservation_updated.tr()
                : LocaleKeys.reservation_created_successfully.tr(),
          );
  }

  static Future<String?> handleNearPayPayment({
    required BuildContext context,
    required Reservation reservation,
  }) async {
    // 1- Bind reservation ID with Transaction UUID
    final String? transactionId = await context
        .read<NewReservationCubit>()
        .bindTransactionUuidWithReservation(
          reservationId: reservation.id,
        )
        .then(
          (Either<String, String> value) => value.fold(
            (String error) {
              context.showErrorSnackBar(message: error);
              return null;
            },
            (String transactionId) => transactionId,
          ),
        );

    if (transactionId == null || context.mounted == false) {
      return LocaleKeys.error_happened.tr();
    }

    // 2- Start NearPay payment
    return context
        .read<NewReservationCubit>()
        .createNearPayPurchaseRequest(
          context: context,
          transactionUuid: transactionId,
        )
        .then(
          (Either<String, bool> value) => value.fold(
            (String error) => error,
            (bool success) => success ? null : LocaleKeys.error_happened.tr(),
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
    }) handleCreatedReservation,
    Function(Reservation)? onReservationCreated,
    PaymentMethod? defaultPaymentMethod,
    bool isRetrying = false,
  }) async {
    // Send reservation create/update attempt event
    _eventSender?.addEvent(
      AnalyticsEvent(
        isEdit
            ? _eventTags.reservationUpdateAttempt
            : _eventTags.reservationCreateAttempt,
        properties: <String, dynamic>{
          'is_retrying': isRetrying,
        },
      ),
    );

    final String currency =
        salonSettings.currency.symbol ?? salonSettings.currency.code;
    final StackRouter appRouter = context.appRouter;

    final NewReservationCubit cubit = context.read<NewReservationCubit>();
    final NewReservationState state = cubit.state;

    // Handle retry case for failed payment
    if (isRetrying && state.reservation != null) {
      final Reservation existingReservation = state.reservation!;

      // Check if the reservation has a failed payment status
      if (existingReservation.paymentStatus == PaymentStatus.failed ||
          existingReservation.paymentStatus == PaymentStatus.pending) {
        // Calculate updated total price
        final double totalPrice = state.selectedServices.getTotalPrice +
            state.selectedServicesPackages.getTotalPrice;

        // Create updated reservation with current form data
        final Reservation updatedReservation = existingReservation.copyWith(
          specialistId: state.selectedSpecialistId,
          startTime: state.selectedTime,
          finishTime: state.selectedTime.add(const Duration(minutes: 10)),
          paidPrice: totalPrice,
          totalPrice: totalPrice,
          services: state.selectedServices,
          servicesPackage: state.selectedServicesPackages,
          status: state.isDone ? ElementStatus.completed : ElementStatus.active,
        );

        // Check if there are any changes to the reservation data
        if (state.isDifferentFromStateReservation(
          updatedReservation,
          ignoreStatus: true,
        )) {
          // Get the specialist info
          final User specialist = state.availableUsers.firstWhere(
            (User user) => user.id == state.selectedSpecialistId,
            orElse: () => kNullUser,
          );

          // Update the reservation first
          bool updateSuccess = false;
          await context
              .read<NewReservationCubit>()
              .updateReservation(updatedReservation, payViaNearpay: true)
              .then((Either<String, Reservation> result) {
            result.fold(
              (String error) {
                context.showErrorSnackBar(message: error);
                updateSuccess = false;
              },
              (Reservation reservation) {
                updateSuccess = true;
                // Update the state with the new reservation
                // The cubit should handle this internally
              },
            );
          });

          if (!updateSuccess || !context.mounted) {
            return; // Stop if update failed
          }

          // Get the updated reservation from state
          final Reservation finalReservation =
              context.read<NewReservationCubit>().state.reservation!;

          // Now retry payment with updated reservation
          final String? paymentError = await handleNearPayPayment(
            context: context,
            reservation: finalReservation,
          );

          logger.i('Retrying payment for reservation: ${finalReservation.id}');

          if (paymentError == null && context.mounted) {
            // Payment succeeded on retry
            await handleCreatedReservation(
              context: context,
              reservation: finalReservation.copyWith(
                paymentStatus: PaymentStatus.succeeded,
              ),
              appRouter: appRouter,
              onReservationCreated: onReservationCreated,
              currency: currency,
              specialist: specialist,
            );
            return;
          } else {
            // Payment failed again on retry
            if (context.mounted) {
              context.showErrorSnackBar(
                message: paymentError ?? LocaleKeys.error_happened.tr(),
              );
            }
            return;
          }
        } else {
          // No changes, just retry payment with existing reservation
          final String? paymentError = await handleNearPayPayment(
            context: context,
            reservation: existingReservation,
          );

          if (paymentError == null) {
            // Payment succeeded on retry
            final User specialist = state.availableUsers.firstWhere(
              (User user) => user.id == existingReservation.specialistId,
              orElse: () => kNullUser,
            );

            await handleCreatedReservation(
              context: context,
              reservation: existingReservation.copyWith(
                paymentStatus: PaymentStatus.succeeded,
              ),
              appRouter: appRouter,
              onReservationCreated: onReservationCreated,
              currency: currency,
              specialist: specialist,
            );
            return;
          } else {
            // Payment failed again on retry
            if (context.mounted) {
              context.showErrorSnackBar(message: paymentError);
            }
            return;
          }
        }
      }
    }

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
    Reservation newReservation = state.reservation != null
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
      // Confirmed reservation
      final double totalServicesPrice = state.selectedServices.getTotalPrice;
      final double totalServicesPackagePrice =
          state.selectedServicesPackages.getTotalPrice;
      final double actualPrice = totalServicesPrice + totalServicesPackagePrice;

      PaymentMethod selectedPaymentMethod =
          defaultPaymentMethod ?? PaymentMethod.credit;
      double cash = 0;
      double credit = actualPrice;

      bool enableNearpay =
          await context.read<NewReservationCubit>().isCurrentDevicePos().then(
                (Either<String, bool> value) => value.fold(
                  (String error) => false,
                  (bool isPos) => isPos,
                ),
              );

      if (!context.mounted) {
        return;
      }

      final Tuple4<PaymentMethod, double, double, bool>? paymentResult =
          await CustomBottomSheet.showPaymentSheet(
        context: context,
        currency: currency,
        actualPrice: actualPrice,
        defaultPaymentMethod: defaultPaymentMethod,
        enableNearpay: enableNearpay,
        timeout: enableNearpay ? const Duration(minutes: 3) : null,
      );

      if (paymentResult == null) {
        return;
      }

      // Map returned values back to local variables used below
      selectedPaymentMethod = paymentResult.value1;
      cash = paymentResult.value2;
      credit = paymentResult.value3;
      final bool useNearpay = paymentResult.value4;
      final double totalPaid = cash + credit;

      if (!context.mounted) {
        return;
      }

      // Proceed with reservation creation/update (same logic as before)

      bool isSuccess = false;
      if (isEdit) {
        await context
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
              payViaNearpay: useNearpay,
            )
            .then(
          (Either<String, Reservation> value) {
            value.fold(
              (String message) => context.showErrorSnackBar(
                message: message,
              ),
              (Reservation reservation) {
                isSuccess = true;
                newReservation = reservation;
              },
            );
          },
        );
      } else {
        await context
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
              payViaNearpay: useNearpay,
            )
            .then(
          (Either<String, Reservation> value) {
            value.fold(
              (String message) => context.showErrorSnackBar(
                message: message,
              ),
              (Reservation reservation) {
                isSuccess = true;
                newReservation = reservation;
              },
            );
          },
        );
      }

      if (isSuccess && context.mounted) {
        if (useNearpay) {
          // Handle NearPay payment
          await handleNearPayPayment(
            context: context,
            reservation: newReservation,
          ).then(
            (String? error) => error == null
                ? handleCreatedReservation(
                    context: context,
                    reservation: newReservation,
                    appRouter: appRouter,
                    onReservationCreated: onReservationCreated,
                    currency: currency,
                    specialist: specialist,
                  )
                : CustomBottomSheet.show(
                    context,
                    title: LocaleKeys.payment_failed.tr(),
                    height: 620,
                    widget: (BuildContext sheetContext) => Column(
                      spacing: 20,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        const Spacer(),
                        // Error icon
                        Lottie.asset(
                          AppStrings.errorLottie,
                          repeat: false,
                          frameRate: FrameRate.max,
                          fit: BoxFit.fitHeight,
                          height: 300,
                        ),

                        // Error message
                        AutoSizeText(
                          error,
                          textAlign: TextAlign.center,
                          softWrap: true,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          minFontSize: 14,
                          maxFontSize: 18,
                          style: const TextStyle(
                            color: kRedColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),

                        // Buttons
                        SafeArea(
                          top: false,
                          child: Row(
                            spacing: 16,
                            children: <Widget>[
                              // Cancel button
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () =>
                                      Navigator.of(sheetContext).maybePop(),
                                  child: Text(LocaleKeys.cancel.tr()),
                                ),
                              ),

                              // Retry button
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    await Navigator.of(sheetContext).maybePop();
                                    if (!context.mounted) return;

                                    logger.i(
                                      'Retrying NearPay payment for reservation ID: ${newReservation.id}',
                                    );

                                    // Attempt to (re)initialize NearPay so retry can trigger
                                    // permission prompts or NFC checks if needed.
                                    final NewReservationCubit cubit =
                                        context.read<NewReservationCubit>();
                                    await cubit.initNearPay();

                                    if (cubit.nearpayHelper == null) {
                                      // Initialization failed (permissions/NFC missing)
                                      // Surface a clear error to the user.
                                      if (context.mounted) {
                                        context.showErrorSnackBar(
                                          message: LocaleKeys
                                              .you_dont_have_permission_to_use_this_feature
                                              .tr(),
                                        );
                                      }
                                      logger.e(
                                        'NearPay initialization failed on retry. Aborting payment.',
                                      );
                                      return;
                                    }

                                    // Proceed with payment and await the result.
                                    final String? value =
                                        await handleNearPayPayment(
                                      context: context,
                                      reservation: newReservation,
                                    );

                                    if (value != null) {
                                      logger.e(
                                        'Error retrying NearPay payment: $value',
                                      );
                                      if (context.mounted) {
                                        context.showErrorSnackBar(
                                          message: value,
                                        );
                                      }
                                    }
                                  },
                                  child: Text(LocaleKeys.retry.tr()),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          );
        } else {
          // Handle non-NearPay payment
          await handleCreatedReservation(
            context: context,
            reservation: newReservation,
            appRouter: appRouter,
            onReservationCreated: onReservationCreated,
            currency: currency,
            specialist: specialist,
          );
        }
      }
    } else {
      // Unconfirmed reservation
      if (isEdit) {
        context
            .read<NewReservationCubit>()
            .updateReservation(
              newReservation,
              payViaNearpay: false,
            )
            .then(
              (
                Either<String, Reservation> value,
              ) =>
                  value.fold(
                (String message) => context.showErrorSnackBar(
                  message: message,
                ),
                (Reservation reservation) => handleCreatedReservation(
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
            .createReservation(newReservation, payViaNearpay: false)
            .then(
              (
                Either<String, Reservation> value,
              ) =>
                  value.fold(
                (String message) => context.showErrorSnackBar(
                  message: message,
                ),
                (Reservation reservation) => handleCreatedReservation(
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
