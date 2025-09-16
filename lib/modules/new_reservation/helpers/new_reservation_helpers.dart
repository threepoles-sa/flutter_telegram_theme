part of '../new_reservation_view.dart';

final class NewReservationHelpers {
  NewReservationHelpers._();

  static final ShareekEventTags _eventTags = ShareekEventTags.instance;
  static final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;

  /// Scrolls to a specific widget using its index in the ScrollablePositionedList
  static Future<void> _scrollToWidget({
    required ItemScrollController? itemScrollController,
    required GlobalKey? widgetKey,
    GlobalKey? servicesKey,
    GlobalKey? specialistKey,
    GlobalKey? clientKey,
    bool? isEdit,
    bool? isAndroid,
    bool? isTablet,
    bool? isNotSpecialist,
  }) async {
    logger.i('Attempting to scroll to widget ${widgetKey?.toString()}');
    if (itemScrollController == null || widgetKey == null) {
      return;
    }

    try {
      // Calculate dynamic index based on actual widget order
      int targetIndex;
      String? sectionName;

      // Use object reference comparison to identify which key is being targeted
      if (widgetKey == servicesKey) {
        final int? calculatedIndex = _calculateServicesIndex(
          isEdit: isEdit ?? false,
          isAndroid: isAndroid ?? true,
          isTablet: isTablet ?? false,
          isNotSpecialist: isNotSpecialist ?? true,
        );
        if (calculatedIndex == null || calculatedIndex < 0) {
          logger.w('Services section is not available for scrolling');
          return;
        }
        targetIndex = calculatedIndex;
        sectionName = 'services';
      } else if (widgetKey == specialistKey) {
        final int? calculatedIndex = _calculateSpecialistIndex(
          isEdit: isEdit ?? false,
          isAndroid: isAndroid ?? true,
          isNotSpecialist: isNotSpecialist ?? true,
        );
        if (calculatedIndex == null || calculatedIndex < 0) {
          logger.w('Specialist section is not available for scrolling');
          return;
        }
        targetIndex = calculatedIndex;
        sectionName = 'specialist';
      } else if (widgetKey == clientKey) {
        targetIndex = _calculateClientIndex(
          isEdit: isEdit ?? false,
          isAndroid: isAndroid ?? true,
        );
        sectionName = 'client';
      } else {
        // Fallback: if no key reference provided, try to identify by context
        logger.w(
          'No key references provided for comparison, using fallback logic',
        );
        // Default to client section
        targetIndex = _calculateClientIndex(
          isEdit: isEdit ?? false,
          isAndroid: isAndroid ?? true,
        );
        sectionName = 'default-client';
      }

      logger.i('Scrolling to $sectionName section at index: $targetIndex');
      await itemScrollController.scrollTo(
        index: targetIndex,
        duration: kTransitionDuration,
        curve: Curves.easeInOut,
        alignment: 0.2, // Position the item 20% from the top of the viewport
      );
    } catch (e, s) {
      logger.e('Failed to scroll to widget', error: e, stackTrace: s);
    }
  }

  /// Calculates the index for the Client section
  static int _calculateClientIndex({
    required bool isEdit,
    required bool isAndroid,
  }) {
    int index = 0;

    // POS Readiness Card (index 0)
    if (isAndroid) {
      index++;
    }

    // Cashier mode (index 1 if POS exists, index 0 if not)
    if (!isEdit) {
      index++;
    }

    // Client section comes next
    return index;
  }

  /// Calculates the index for the Specialist section
  static int? _calculateSpecialistIndex({
    required bool isEdit,
    required bool isAndroid,
    required bool isNotSpecialist,
  }) {
    if (!isNotSpecialist) {
      return null; // Specialist section is not shown for specialists
    }

    int index = _calculateClientIndex(isEdit: isEdit, isAndroid: isAndroid);

    // Client section comes before Specialist
    index++;

    return index;
  }

  /// Calculates the index for the Services section
  static int? _calculateServicesIndex({
    required bool isEdit,
    required bool isAndroid,
    required bool isTablet,
    required bool isNotSpecialist,
  }) {
    if (isTablet) {
      return null; // Services section is not in the list for tablets (it's in sidebar)
    }

    int index = _calculateClientIndex(isEdit: isEdit, isAndroid: isAndroid);

    // Client section comes before Services
    index++;

    // Specialist section comes before Services (if shown)
    if (isNotSpecialist) {
      index++;
    }

    return index;
  }

  static Future<void> handleConfirmedReservation({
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

    final bool cashierMode = context
        .read<NewReservationCubit>()
        .state
        .cashierMode;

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

    await appRouter.maybePop().then((bool value) {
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
    });
  }

  static Future<void> _showReservationSuccessSheet({
    required BuildContext context,
    required StackRouter appRouter,
    required AppServices appServices,
    required User specialist,
    required String currency,
    required Reservation reservation,
    required bool isEdit,
  }) async => CustomBottomSheet.showReservationSuccessSheet(
    context: context,
    appRouter: appRouter,
    appServices: appServices,
    specialist: specialist,
    currency: currency,
    reservation: reservation,
    isEdit: isEdit,
  );

  static Future<String?> handleNearPayPayment({
    required BuildContext context,
    required Reservation reservation,
    Function(String message)? onSendTransactionFailure,
    Function(TransactionResponse response)? onSendTransactionCompleted,
  }) async {
    // Set loading state when starting NearPay payment
    _updateRequestStatus(context, RequestStatus.loading);

    try {
      final String?
      result = await PaymentService.instance.processNearPayPayment(
        context: context,
        reservation: reservation,
        onReaderFinished: () {
          // Update reservation payment status to failed when reader finishes
          _updateReservationPaymentStatus(
            context,
            reservation,
            PaymentStatus.failed,
          );
          // Set request status back to ready after reader finishes
          _updateRequestStatus(context, RequestStatus.ready);
        },
        onSendTransactionFailure: (String message) {
          // Update reservation payment status to failed when reader finishes
          _updateReservationPaymentStatus(
            context,
            reservation,
            PaymentStatus.failed,
          );
          // Set request status to ready on failure
          _updateRequestStatus(context, RequestStatus.ready);
          onSendTransactionFailure?.call(message);
        },
        onSendTransactionCompleted: (TransactionResponse response) {
          // Set request status to ready on success
          _updateRequestStatus(context, RequestStatus.success);
          onSendTransactionCompleted?.call(response);
        },
      );

      return result;
    } catch (e) {
      // Reset request status on exception
      if (context.mounted) {
        _updateRequestStatus(context, RequestStatus.ready);
      }
      rethrow;
    }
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
    })
    handleConfirmedReservation,
    required void Function(Reservation reservation) handleCreatedReservation,
    Function(Reservation)? onReservationCreated,
    PaymentMethod? defaultPaymentMethod,
    bool isRetrying = false,
    ItemScrollController? itemScrollController,
    GlobalKey? servicesKey,
    GlobalKey? specialistKey,
    GlobalKey? clientKey,
  }) async {
    final NewReservationCubit cubit = context.read<NewReservationCubit>();
    final NewReservationState state = cubit.state;

    // Prevent multiple simultaneous invocations
    if (state.requestStatus.isLoading) {
      return;
    }

    // Set loading state at the beginning of the operation
    _updateRequestStatus(context, RequestStatus.loading);

    try {
      // Send reservation create/update attempt event
      _eventSender?.addEvent(
        AnalyticsEvent(
          isEdit
              ? _eventTags.reservationUpdateAttempt
              : _eventTags.reservationCreateAttempt,
          properties: <String, dynamic>{'is_retrying': isRetrying},
        ),
      );

      final String currency =
          salonSettings.currency.symbol ?? salonSettings.currency.code;
      final StackRouter appRouter = context.appRouter;

      // Handle retry case for failed payment
      if (isRetrying && state.reservation != null) {
        final Reservation existingReservation = state.reservation!;

        // Check if the reservation has a failed payment status
        if (existingReservation.paymentStatus == PaymentStatus.failed ||
            existingReservation.paymentStatus == PaymentStatus.pending) {
          // Calculate updated total price
          final double totalPrice =
              state.selectedServices.getTotalPrice +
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
            status: state.isDone
                ? ElementStatus.completed
                : ElementStatus.active,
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
                .updateReservation(
                  updatedReservation,
                  compareWithOriginal: false,
                  payViaNearpay: true,
                )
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
              // Reset request status before returning
              if (context.mounted) {
                _updateRequestStatus(context, RequestStatus.ready);
              }
              return; // Stop if update failed
            }

            // Get the updated reservation from state
            final Reservation finalReservation = context
                .read<NewReservationCubit>()
                .state
                .reservation!;

            // Calculate the new actual price after changes
            final double totalServicesPrice =
                state.selectedServices.getTotalPrice;
            final double totalServicesPackagePrice =
                state.selectedServicesPackages.getTotalPrice;
            final double actualPrice =
                totalServicesPrice + totalServicesPackagePrice;

            // Check if device supports NearPay
            final bool enableNearpay = await context
                .read<NewReservationCubit>()
                .isCurrentDevicePos()
                .then(
                  (Either<String, bool> value) => value.fold(
                    (String error) => false,
                    (bool isPos) => isPos,
                  ),
                );

            if (!context.mounted) {
              _updateRequestStatus(context, RequestStatus.ready);
              return;
            }

            // Ask for payment information again since there are changes
            final Tuple4<PaymentMethod, double, double, bool>? paymentResult =
                await CustomBottomSheet.showPaymentSheet(
                  context: context,
                  currency: currency,
                  actualPrice: actualPrice,
                  defaultPaymentMethod: finalReservation.paymentMethod,
                  enableNearpay: enableNearpay,
                  timeout: enableNearpay ? const Duration(minutes: 3) : null,
                  onConfirmAsync: (PaymentSheetResult r) async {
                    // Update reservation with new payment information first
                    final Reservation paymentUpdatedReservation =
                        finalReservation.copyWith(
                          paymentMethod: r.method,
                          totalPriceCash: r.cash,
                          totalPriceCredit: r.credit,
                          totalPrice: r.cash + r.credit,
                          paidPrice: actualPrice,
                          discount: actualPrice - (r.cash + r.credit),
                        );

                    bool paymentUpdateSuccess = false;
                    await context
                        .read<NewReservationCubit>()
                        .updateReservation(
                          paymentUpdatedReservation,
                          compareWithOriginal: false,
                          payViaNearpay: r.useNearpay,
                        )
                        .then((Either<String, Reservation> result) {
                          result.fold(
                            (String error) {
                              context.showErrorSnackBar(message: error);
                              paymentUpdateSuccess = false;
                            },
                            (Reservation reservation) {
                              paymentUpdateSuccess = true;
                            },
                          );
                        });

                    if (!paymentUpdateSuccess || !context.mounted) {
                      return LocaleKeys.error_happened.tr();
                    }

                    final Reservation finalUpdatedReservation = context
                        .read<NewReservationCubit>()
                        .state
                        .reservation!;

                    if (r.useNearpay) {
                      final String? error = await handleNearPayPayment(
                        context: context,
                        reservation: finalUpdatedReservation,
                        onSendTransactionFailure: (String message) {
                          // Let the sheet show inline error
                          return;
                        },
                        onSendTransactionCompleted:
                            (TransactionResponse response) async {
                              if (context.mounted) {
                                await handleConfirmedReservation(
                                  context: context,
                                  reservation: finalUpdatedReservation.copyWith(
                                    status: ElementStatus.completed,
                                    paymentStatus: PaymentStatus.succeeded,
                                  ),
                                  appRouter: appRouter,
                                  onReservationCreated: onReservationCreated,
                                  currency: currency,
                                  specialist: specialist,
                                );
                              }
                            },
                      );
                      return error; // null on success
                    }
                    // Non-Nearpay success
                    await handleConfirmedReservation(
                      context: context,
                      reservation: finalUpdatedReservation,
                      appRouter: appRouter,
                      onReservationCreated: onReservationCreated,
                      currency: currency,
                      specialist: specialist,
                    );
                    return null;
                  },
                );

            if (paymentResult == null) {
              _updateRequestStatus(context, RequestStatus.ready);
              return;
            }

            // Extract payment information
            final PaymentMethod selectedPaymentMethod = paymentResult.value1;
            final double cash = paymentResult.value2;
            final double credit = paymentResult.value3;
            final bool useNearpay = paymentResult.value4;
            final double totalPaid = cash + credit;

            if (!context.mounted) {
              _updateRequestStatus(context, RequestStatus.ready);
              return;
            }

            // Update reservation with new payment information
            final Reservation paymentUpdatedReservation = finalReservation
                .copyWith(
                  paymentMethod: selectedPaymentMethod,
                  totalPriceCash: cash,
                  totalPriceCredit: credit,
                  totalPrice: totalPaid,
                  paidPrice: actualPrice,
                  discount: actualPrice - (cash + credit),
                );

            // Update the reservation with payment information
            bool paymentUpdateSuccess = false;
            await context
                .read<NewReservationCubit>()
                .updateReservation(
                  paymentUpdatedReservation,
                  compareWithOriginal: false,
                  payViaNearpay: useNearpay,
                )
                .then((Either<String, Reservation> result) {
                  result.fold(
                    (String error) {
                      context.showErrorSnackBar(message: error);
                      paymentUpdateSuccess = false;
                    },
                    (Reservation reservation) {
                      paymentUpdateSuccess = true;
                    },
                  );
                });

            if (!paymentUpdateSuccess || !context.mounted) {
              if (context.mounted) {
                _updateRequestStatus(context, RequestStatus.ready);
              }
              return;
            }

            // Get the final updated reservation
            final Reservation finalUpdatedReservation = context
                .read<NewReservationCubit>()
                .state
                .reservation!;

            if (useNearpay) {
              // Handle NearPay payment
              await handleNearPayPayment(
                context: context,
                reservation: finalUpdatedReservation,
                onSendTransactionFailure: (String message) {
                  if (context.mounted) {
                    PaymentRetryBottomSheet.show(
                      context: context,
                      reservation: finalUpdatedReservation,
                      errorMessage: message,
                      onSuccess: () => handleConfirmedReservation(
                        context: context,
                        reservation: finalUpdatedReservation.copyWith(
                          status: ElementStatus.completed,
                          paymentStatus: PaymentStatus.succeeded,
                        ),
                        appRouter: appRouter,
                        onReservationCreated: onReservationCreated,
                        currency: currency,
                        specialist: specialist,
                      ),
                    );
                  }
                },
                onSendTransactionCompleted:
                    (TransactionResponse response) async {
                      if (context.mounted) {
                        await handleConfirmedReservation(
                          context: context,
                          reservation: finalUpdatedReservation.copyWith(
                            status: ElementStatus.completed,
                            paymentStatus: PaymentStatus.succeeded,
                          ),
                          appRouter: appRouter,
                          onReservationCreated: onReservationCreated,
                          currency: currency,
                          specialist: specialist,
                        );
                      }
                    },
              );
            } else {
              // Handle non-NearPay payment (direct completion)
              await handleConfirmedReservation(
                context: context,
                reservation: finalUpdatedReservation,
                appRouter: appRouter,
                onReservationCreated: onReservationCreated,
                currency: currency,
                specialist: specialist,
              );
            }
          } else {
            // Get the specialist info
            final User specialist = state.availableUsers.firstWhere(
              (User user) => user.id == state.selectedSpecialistId,
              orElse: () => kNullUser,
            );
            // No changes, just retry payment with existing reservation
            await handleNearPayPayment(
              context: context,
              reservation: existingReservation,
              onSendTransactionFailure: (String message) {
                if (context.mounted) {
                  PaymentRetryBottomSheet.show(
                    context: context,
                    reservation: existingReservation,
                    errorMessage: message,
                    onSuccess: () => handleConfirmedReservation(
                      context: context,
                      reservation: existingReservation.copyWith(
                        status: ElementStatus.completed,
                        paymentStatus: PaymentStatus.succeeded,
                      ),
                      appRouter: appRouter,
                      onReservationCreated: onReservationCreated,
                      currency: currency,
                      specialist: specialist,
                    ),
                  );
                }
              },
              onSendTransactionCompleted: (TransactionResponse response) async {
                if (context.mounted) {
                  await handleConfirmedReservation(
                    context: context,
                    reservation: existingReservation.copyWith(
                      status: ElementStatus.completed,
                      paymentStatus: PaymentStatus.succeeded,
                    ),
                    appRouter: appRouter,
                    onReservationCreated: onReservationCreated,
                    currency: currency,
                    specialist: specialist,
                  );
                }
              },
            );
          }
        }
      } else {
        if (isEdit && !state.isThereAnyChanges) {
          // Send reservation create/update failure event (no changes)
          _eventSender?.addEvent(
            AnalyticsEvent(
              isEdit
                  ? _eventTags.reservationUpdateFailure
                  : _eventTags.reservationCreateFailure,
              properties: <String, dynamic>{'reason': 'no_changes'},
            ),
          );

          // Reset request status before returning
          _updateRequestStatus(context, RequestStatus.ready);

          context.showWarningSnackBar(
            message: LocaleKeys.there_are_no_changes_to_save.tr(),
          );
          return;
        }
        final User specialist = state.availableUsers.firstWhere(
          (User user) => user.id == state.selectedSpecialistId,
          orElse: () => kNullUser,
        );

        final bool isServiceSelectionInvalid =
            state.selectedServices.isEmpty &&
            state.selectedServicesPackages.isEmpty &&
            state.isDone;

        final bool isSpecialistNotSelected = state.selectedSpecialistId == null;

        final bool isServiceRequiredButNotSelected =
            !(salonSettings.enableBookWithoutService) &&
            state.selectedServices.isEmpty &&
            state.selectedServicesPackages.isEmpty;

        final bool isClientPhoneMissing =
            state.isClintDataEnabled && clientPhoneController.text.isEmpty;

        if (isClientPhoneMissing) {
          _eventSender?.addEvent(
            AnalyticsEvent(
              isEdit
                  ? _eventTags.reservationUpdateFailure
                  : _eventTags.reservationCreateFailure,
              properties: <String, dynamic>{'reason': 'client_phone_missing'},
            ),
          );
          CustomSnackBar.warning(
            context,
            message: LocaleKeys.please_enter_client_phone_number.tr(),
            actionText: LocaleKeys.edit.tr(),
            callbacks: ToastificationCallbacks(
              onTap: (ToastificationItem snackBar) async {
                toastification.dismiss(snackBar);
                await _scrollToWidget(
                  itemScrollController: itemScrollController,
                  widgetKey: clientKey,
                  servicesKey: servicesKey,
                  specialistKey: specialistKey,
                  clientKey: clientKey,
                  isEdit: isEdit,
                  isAndroid: Platform.isAndroid,
                  isTablet: context.mediaQuery.size.width > 768,
                  isNotSpecialist:
                      appServices.user?.role.isNotSpecialist ?? true,
                );
                // Focus on the phone field after scrolling
                if (clientPhoneFocusNode.canRequestFocus) {
                  clientPhoneFocusNode.requestFocus();
                }
              },
            ),
          );

          // Reset request status before returning
          _updateRequestStatus(context, RequestStatus.ready);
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
          CustomSnackBar.warning(
            context,
            message: LocaleKeys.please_select_specialist.tr(),
            actionText: LocaleKeys.select.tr(),
            callbacks: ToastificationCallbacks(
              onTap: (ToastificationItem snackBar) async {
                toastification.dismiss(snackBar);
                await _scrollToWidget(
                  itemScrollController: itemScrollController,
                  widgetKey: specialistKey,
                  servicesKey: servicesKey,
                  specialistKey: specialistKey,
                  clientKey: clientKey,
                  isEdit: isEdit,
                  isAndroid: Platform.isAndroid,
                  isTablet: context.mediaQuery.size.width > 768,
                  isNotSpecialist:
                      appServices.user?.role.isNotSpecialist ?? true,
                );
              },
            ),
          );

          // Reset request status before returning
          _updateRequestStatus(context, RequestStatus.ready);
          return;
        }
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
          CustomSnackBar.warning(
            context,
            message: LocaleKeys.you_should_select_service_or_package.tr(),
            actionText: LocaleKeys.select.tr(),
            callbacks: ToastificationCallbacks(
              onTap: (ToastificationItem snackBar) async {
                toastification.dismiss(snackBar);
                await _scrollToWidget(
                  itemScrollController: itemScrollController,
                  widgetKey: servicesKey,
                  servicesKey: servicesKey,
                  specialistKey: specialistKey,
                  clientKey: clientKey,
                  isEdit: isEdit,
                  isAndroid: Platform.isAndroid,
                  isTablet: context.mediaQuery.size.width > 768,
                  isNotSpecialist:
                      appServices.user?.role.isNotSpecialist ?? true,
                );
              },
            ),
          );

          // Reset request status before returning
          _updateRequestStatus(context, RequestStatus.ready);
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
          CustomSnackBar.warning(
            context,
            message: LocaleKeys.you_should_select_service_or_package.tr(),
            actionText: LocaleKeys.select.tr(),
            callbacks: ToastificationCallbacks(
              onTap: (ToastificationItem snackBar) async {
                toastification.dismiss(snackBar);
                await _scrollToWidget(
                  itemScrollController: itemScrollController,
                  widgetKey: servicesKey,
                  servicesKey: servicesKey,
                  specialistKey: specialistKey,
                  clientKey: clientKey,
                  isEdit: isEdit,
                  isAndroid: Platform.isAndroid,
                  isTablet: context.mediaQuery.size.width > 768,
                  isNotSpecialist:
                      appServices.user?.role.isNotSpecialist ?? true,
                );
              },
            ),
          );

          // Reset request status before returning
          _updateRequestStatus(context, RequestStatus.ready);
          return;
        }

        final double totalPrice =
            state.selectedServices.getTotalPrice +
            state.selectedServicesPackages.getTotalPrice;
        Reservation newReservation = state.reservation != null
            ? state.reservation!.copyWith(
                specialistId: state.selectedSpecialistId,
                startTime: state.selectedTime,
                finishTime: state.selectedTime.add(const Duration(minutes: 10)),
                paidPrice: totalPrice,
                status: state.isDone
                    ? ElementStatus.completed
                    : ElementStatus.active,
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
                finishTime: state.selectedTime.add(const Duration(minutes: 10)),
                status: state.isDone
                    ? ElementStatus.completed
                    : ElementStatus.active,
                services: state.selectedServices,
                servicesPackage: state.selectedServicesPackages,
                timeCreated: DateTime.now(),
                paymentMethod: PaymentMethod.credit,
              );

        if (state.isDone) {
          // Confirmed reservation
          final double totalServicesPrice =
              state.selectedServices.getTotalPrice;
          final double totalServicesPackagePrice =
              state.selectedServicesPackages.getTotalPrice;
          final double actualPrice =
              totalServicesPrice + totalServicesPackagePrice;

          PaymentMethod selectedPaymentMethod =
              defaultPaymentMethod ?? PaymentMethod.credit;
          double cash = 0;
          double credit = actualPrice;

          final bool enableNearpay = await context
              .read<NewReservationCubit>()
              .isCurrentDevicePos()
              .then(
                (Either<String, bool> value) =>
                    value.fold((String error) => false, (bool isPos) => isPos),
              );

          if (!context.mounted) {
            _updateRequestStatus(context, RequestStatus.ready);
            return;
          }

          // Track async confirm result so we can show success after the sheet closes
          bool asyncFlowSucceeded = false;
          bool asyncFlowUsedNearpay = false;

          final Tuple4<PaymentMethod, double, double, bool>?
          paymentResult = await CustomBottomSheet.showPaymentSheet(
            context: context,
            currency: currency,
            actualPrice: actualPrice,
            defaultPaymentMethod: defaultPaymentMethod,
            enableNearpay: enableNearpay,
            timeout: enableNearpay ? const Duration(minutes: 3) : null,
            // Keep the payment sheet open until the operation (and Nearpay if any)
            // completes. Close it only on success, then show the success sheet
            // and navigate back.
            onConfirmAsync: (PaymentSheetResult r) async {
              // Map selected values to local vars to reuse below if needed
              selectedPaymentMethod = r.method;
              cash = r.cash;
              credit = r.credit;
              final bool useNearpay = r.useNearpay;
              asyncFlowUsedNearpay = useNearpay;

              // We will set this flag on success and handle the success sheet
              // after the payment sheet is closed (see below).
              bool opSucceeded = false;

              // Proceed with reservation creation/update (same logic as before)
              if (isEdit) {
                bool updateOk = false;
                await context
                    .read<NewReservationCubit>()
                    .updateReservation(
                      newReservation.copyWith(
                        paymentMethod: selectedPaymentMethod,
                        totalPriceCash: cash,
                        totalPriceCredit: credit,
                        totalPrice: cash + credit,
                        paidPrice: actualPrice,
                        discount: actualPrice - (cash + credit),
                      ),
                      compareWithOriginal: true,
                      payViaNearpay: useNearpay,
                    )
                    .then((Either<String, Reservation> value) {
                      value.fold(
                        (String message) {
                          updateOk = false;
                          // Return inline error to keep sheet open
                        },
                        (Reservation reservation) {
                          updateOk = true;
                          newReservation = reservation;
                          if (useNearpay) {
                            handleCreatedReservation(reservation);
                          }
                        },
                      );
                    });

                if (!updateOk) {
                  return LocaleKeys.error_happened.tr();
                }
              } else {
                bool createOk = false;
                await context
                    .read<NewReservationCubit>()
                    .createReservation(
                      newReservation.copyWith(
                        paymentMethod: selectedPaymentMethod,
                        totalPriceCash: cash,
                        totalPriceCredit: credit,
                        totalPrice: cash + credit,
                        paidPrice: actualPrice,
                        discount: actualPrice - (cash + credit),
                      ),
                      payViaNearpay: useNearpay,
                    )
                    .then((Either<String, Reservation> value) {
                      value.fold(
                        (String message) {
                          createOk = false;
                          // Return inline error to keep sheet open
                        },
                        (Reservation reservation) {
                          createOk = true;
                          newReservation = reservation;
                          if (useNearpay) {
                            handleCreatedReservation(reservation);
                          }
                        },
                      );
                    });

                if (!createOk) {
                  return LocaleKeys.error_happened.tr();
                }
              }

              if (useNearpay) {
                // Run Nearpay and keep the sheet open until it finishes.
                final String? error = await handleNearPayPayment(
                  context: context,
                  reservation: newReservation,
                  onSendTransactionFailure: (String message) {
                    // Show inline error through the sheet
                    return;
                  },
                  onSendTransactionCompleted:
                      (TransactionResponse response) async {
                        opSucceeded = true;
                      },
                );

                if (error != null) {
                  return error; // keep sheet open with error
                }
                if (!opSucceeded) {
                  return LocaleKeys.error_happened.tr();
                }
              } else {
                // Non-Nearpay path: operation already completed successfully
                opSucceeded = true;
              }

              // Mark success; we'll show the success sheet after the payment
              // sheet is closed (handled below after awaiting showPaymentSheet).
              if (opSucceeded) {
                asyncFlowSucceeded = true;
                return null; // triggers sheet close
              }
              return LocaleKeys.error_happened.tr();
            },
          );

          // If async flow succeeded, show success now (sheet is closed already)
          if (asyncFlowSucceeded) {
            if (context.mounted) {
              await handleConfirmedReservation(
                context: context,
                reservation: asyncFlowUsedNearpay
                    ? newReservation.copyWith(
                        status: ElementStatus.completed,
                        paymentStatus: PaymentStatus.succeeded,
                      )
                    : newReservation,
                appRouter: appRouter,
                onReservationCreated: onReservationCreated,
                currency: currency,
                specialist: specialist,
              );
            }
            return;
          }

          // If user dismissed the sheet or async failed returning an error (and kept it open),
          // this call returns null; just reset and exit.
          if (paymentResult == null) {
            _updateRequestStatus(context, RequestStatus.ready);
            return;
          }

          // Map returned values back to local variables used below
          selectedPaymentMethod = paymentResult.value1;
          cash = paymentResult.value2;
          credit = paymentResult.value3;
          final bool useNearpay = paymentResult.value4;
          final double totalPaid = cash + credit;

          if (!context.mounted) {
            if (context.mounted) {
              _updateRequestStatus(context, RequestStatus.ready);
            }
            return;
          }

          // Proceed with reservation creation/update (same logic as before)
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
                  compareWithOriginal: true,
                  payViaNearpay: useNearpay,
                )
                .then((Either<String, Reservation> value) {
                  value.fold(
                    (String message) =>
                        context.showErrorSnackBar(message: message),
                    (Reservation reservation) {
                      newReservation = reservation;
                      if (useNearpay) {
                        handleCreatedReservation(reservation);
                      }
                    },
                  );
                });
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
                .then((Either<String, Reservation> value) {
                  value.fold(
                    (String message) =>
                        context.showErrorSnackBar(message: message),
                    (Reservation reservation) {
                      newReservation = reservation;
                      if (useNearpay) {
                        handleCreatedReservation(reservation);
                      }
                    },
                  );
                });
          }

          // Legacy immediate-close path continues below when paymentResult != null
        } else {
          // Unconfirmed reservation
          if (isEdit) {
            await context
                .read<NewReservationCubit>()
                .updateReservation(
                  newReservation,
                  compareWithOriginal: true,
                  payViaNearpay: false,
                )
                .then(
                  (Either<String, Reservation> value) => value.fold(
                    (String message) =>
                        context.showErrorSnackBar(message: message),
                    (Reservation reservation) => handleConfirmedReservation(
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
            await context
                .read<NewReservationCubit>()
                .createReservation(newReservation, payViaNearpay: false)
                .then(
                  (Either<String, Reservation> value) => value.fold(
                    (String message) =>
                        context.showErrorSnackBar(message: message),
                    (Reservation reservation) => handleConfirmedReservation(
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
    } catch (e, stackTrace) {
      // Log the error and reset request status on any exception
      logger.e(
        'Error in onConfirmReservation',
        error: e,
        stackTrace: stackTrace,
      );

      // Reset request status to ready on error
      if (context.mounted) {
        _updateRequestStatus(context, RequestStatus.ready);
      }

      // Re-throw the error to maintain existing error handling behavior
      rethrow;
    } finally {
      // Ensure request status is reset even if there's an early return
      if (context.mounted) {
        final NewReservationState currentState = context
            .read<NewReservationCubit>()
            .state;
        if (currentState.requestStatus.isLoading) {
          _updateRequestStatus(context, RequestStatus.ready);
        }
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
    final List<ServicesPackage> selectedServicesPackages = state
        .selectedServicesPackages
        .toList();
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
        builder: (BuildContext context, setter) {
          final List<Service> foundedServices = availableServices.search(
            searchQuery,
          );
          final List<ServicesPackage> foundedServicesPackages =
              availableServicesPackages.search(searchQuery);
          final bool hasPackagesWithNegativeDiscount = foundedServicesPackages
              .any((ServicesPackage package) => package.hasNegativeDiscount);

          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) =>
                      ToggleButtons(
                        isSelected: <bool>[pageIndex == 0, pageIndex == 1],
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
                padding: const EdgeInsets.symmetric(vertical: 18.0),
                child: BorderlessTextField(
                  labelWidget: Text(
                    LocaleKeys.search_by_service_or_package_name.tr(),
                    style: textTheme.bodyLarge?.copyWith(
                      color: kBlackColor900,
                      fontSize: 17,
                    ),
                  ),
                  onChanged: (String value) =>
                      setter(() => searchQuery = value),
                  suffixWidget: state.searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            context
                                .read<NewReservationCubit>()
                                .updateSearchQuery('');
                            searchController.clear();
                          },
                          icon: const Icon(Icons.close, color: kBlackColor),
                        )
                      : const Icon(Icons.search, color: kBlackColor),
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
                      setter(() {
                        pageIndex = page;
                        // searchQuery = page == 0 ? '' : searchQuery;
                      });
                    },
                    children: <Widget>[
                      ListView.builder(
                        itemCount: foundedServices.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Service service = foundedServices[index];
                          final bool isSelected = selectedService.any(
                            (Service s) => s.id == service.id,
                          );
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: ServiceListTile(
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
                            ),
                          );
                        },
                      ),

                      ListView.builder(
                        itemCount: foundedServicesPackages.length,
                        itemBuilder: (BuildContext context, int index) {
                          final ServicesPackage servicePackage =
                              foundedServicesPackages[index];
                          final bool isSelected = selectedServicesPackages.any(
                            (ServicesPackage s) => s.id == servicePackage.id,
                          );
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: ServiceListTile(
                              currency: currency,
                              service: servicePackage,
                              isSelected: isSelected,
                              onTap: () => setter(
                                () => isSelected
                                    ? selectedServicesPackages.removeWhere(
                                        (ServicesPackage s) =>
                                            s.id == servicePackage.id,
                                      )
                                    : selectedServicesPackages.add(
                                        servicePackage,
                                      ),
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
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18.0),
                child: ElevatedButton(
                  child: Text(LocaleKeys.save_options.tr()),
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

  /// Updates the reservation payment status in the cubit state
  static void _updateReservationPaymentStatus(
    BuildContext context,
    Reservation reservation,
    PaymentStatus status,
  ) {
    if (context.mounted) {
      try {
        final NewReservationCubit cubit = context.read<NewReservationCubit>();

        if (cubit.state.reservation == null ||
            cubit.state.reservation?.paymentStatus == PaymentStatus.succeeded) {
          return;
        }

        final Reservation updatedReservation = reservation.copyWith(
          paymentStatus: status,
        );

        // Force a state update by calling setReservation with the updated reservation
        cubit.setReservation(updatedReservation);
      } catch (e) {
        // Silently handle any errors to avoid breaking the payment flow
        logger.w('Failed to update reservation payment status: $e');
      }
    }
  }

  /// Updates the request status in the cubit state
  static void _updateRequestStatus(BuildContext context, RequestStatus status) {
    if (context.mounted) {
      try {
        final NewReservationCubit cubit = context.read<NewReservationCubit>();
        // Force a state update with the new request status
        cubit.updateRequestStatus(status);
      } catch (e) {
        // Silently handle any errors to avoid breaking the payment flow
        logger.w('Failed to update request status: $e');
      }
    }
  }
}
