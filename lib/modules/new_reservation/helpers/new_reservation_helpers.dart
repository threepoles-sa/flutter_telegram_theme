part of '../new_reservation_view.dart';

final class NewReservationHelpers {
  NewReservationHelpers._();

  static final ShareekEventTags _eventTags = ShareekEventTags.instance;
  static final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;

  /// Compute finish time based on selected specialist's average time (in minutes).
  static DateTime _computeFinishTimeFromState(NewReservationState s) {
    final User specialist = (s.availableUsers ?? const <User>[]).firstWhere(
      (User user) => user.id == s.selectedSpecialistId,
      orElse: () => kNullUser,
    );

    final int minutes = int.tryParse(specialist.aveTime) ?? 30;
    return s.selectedTime.add(Duration(minutes: minutes > 0 ? minutes : 30));
  }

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
      // Determine which section index to scroll to depending on the requested key.
      final bool android = isAndroid ?? true;
      final bool editMode = isEdit ?? false;
      final bool tablet = isTablet ?? false;
      final bool notSpecialist = isNotSpecialist ?? false;

      int targetIndex;
      String sectionName;

      if (widgetKey == clientKey) {
        targetIndex = _calculateClientIndex(
          isEdit: editMode,
          isAndroid: android,
        );
        sectionName = 'client';
      } else if (widgetKey == specialistKey) {
        targetIndex = _calculateSpecialistIndex(
          isEdit: editMode,
          isAndroid: android,
          isNotSpecialist: notSpecialist,
        );
        sectionName = 'specialist';
      } else if (widgetKey == servicesKey) {
        targetIndex = _calculateServicesIndex(
          isEdit: editMode,
          isAndroid: android,
          isTablet: tablet,
          isNotSpecialist: notSpecialist,
        );
        sectionName = 'services';
      } else {
        // Fallback to client section if we don't recognize the key.
        targetIndex = _calculateClientIndex(
          isEdit: editMode,
          isAndroid: android,
        );
        sectionName = 'client';
      }

      logger.i('Scrolling to $sectionName section at index: $targetIndex');
      await itemScrollController.scrollTo(
        index: targetIndex,
        duration: kTransitionDuration,
        curve: Curves.easeInOut,
        alignment: 0.2,
      );

      // After the list has scrolled, ensure the exact widget is visible and
      // focused if we can access its BuildContext. This helps when layout
      // changes or when sections have variable height.
      if (widgetKey.currentContext != null) {
        try {
          await Scrollable.ensureVisible(
            widgetKey.currentContext!,
            duration: kTransitionDuration,
            curve: Curves.easeInOut,
            alignment: 0.2,
          );
          // Attempt to move focus to the widget so keyboard/focus-aware widgets
          // behave correctly. If the widget has no Focus, this is a no-op.
          FocusScope.of(
            widgetKey.currentContext!,
          ).requestFocus(FocusScope.of(widgetKey.currentContext!).focusedChild);
        } catch (_) {
          // Non-fatal: ensureVisible/focus may throw if the element is not mounted
          // by the time we call it. Swallow any errors and continue.
        }
      }
    } catch (e, s) {
      logger.e('Failed to scroll to widget', error: e, stackTrace: s);
    }
  }

  /// Calculates the index for the Specialist section
  static int _calculateSpecialistIndex({
    required bool isEdit,
    required bool isAndroid,
    required bool isNotSpecialist,
  }) {
    // Start from the client index then account for whether the specialist
    // section is present.
    int index = _calculateClientIndex(isEdit: isEdit, isAndroid: isAndroid);
    if (isNotSpecialist) {
      // Specialist section follows the client section
      index += 1;
    }
    return index;
  }

  /// Calculates the index for the Services section
  static int _calculateServicesIndex({
    required bool isEdit,
    required bool isAndroid,
    required bool isTablet,
    required bool isNotSpecialist,
  }) {
    // Services come after client and optionally after specialist (if present).
    int index = _calculateClientIndex(isEdit: isEdit, isAndroid: isAndroid);
    if (isNotSpecialist) {
      index += 1; // specialist occupies one slot
    }
    // If the layout shows services (i.e., not tablet), they appear next
    if (!isTablet) {
      index += 1;
    }
    return index;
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

  static Future<void> handleConfirmedReservation({
    required BuildContext context,
    required NewReservationCubit cubit,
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
    final Reservation reservationWithSpecialist = reservation.copyWith(
      specialistId: specialist.id,
    );
    onReservationCreated?.call(reservationWithSpecialist);

    // Mark screens as dirty to force refresh
    if (GetIt.I.isRegistered<RefreshManager>()) {
      GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
        StaleKey.home,
        StaleKey.reservationManagement,
      ]);
    }

    final bool cashierMode = cubit.state.cashierMode;

    if (cashierMode) {
      clientNameController.clear();
      clientPhoneController.clear();
      clientPhoneFocusNode.unfocus();
      clientFormKey.currentState?.reset();
      cubit.resetForm();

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

    // Non-cashier mode: close the reservation view and return the created
    // reservation as the pop result. Use the router's global context after
    // popping to show the success sheet (so we don't rely on a context
    // that may be unmounted by the pop).
    try {
      // Pass the created reservation as the result for callers awaiting the route
      // (some callers may rely on the callback, others may await the route result).
      appRouter.pop(reservationWithSpecialist);
    } catch (_) {
      try {
        await appRouter.maybePop();
      } catch (_) {}
    }

    final BuildContext? globalContext =
        appRouter.globalRouterKey.currentContext;
    if (globalContext?.mounted == true) {
      await _showReservationSuccessSheet(
        context: globalContext!,
        isEdit: isEdit,
        appRouter: appRouter,
        appServices: appServices,
        specialist: specialist,
        currency: currency,
        reservation: reservation,
      );
    } else if (context.mounted) {
      await _showReservationSuccessSheet(
        context: context,
        isEdit: isEdit,
        appRouter: appRouter,
        appServices: appServices,
        specialist: specialist,
        currency: currency,
        reservation: reservation,
      );
    }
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
    final invoiceTemplate = await InvoiceTemplateType.loadSelectedTemplate();
    return CustomBottomSheet.showReservationSuccessSheet(
      context: context,
      appRouter: appRouter,
      appServices: appServices,
      specialist: specialist,
      currency: currency,
      reservation: reservation,
      isEdit: isEdit,
      invoiceTemplate: invoiceTemplate,
    );
  }

  /// Centralized handler for payment-sheet confirmations.
  ///
  /// This method encapsulates creation/update of the reservation and
  /// orchestrates NearPay or non-NearPay payment flows. It returns `true`
  /// when the sheet should close (payment succeeded), or `false` when it
  /// should remain open (failure or cancellation).
  static Future<bool> _onPaymentSheetConfirm({
    required BuildContext sheetContext,
    required BuildContext outerContext,
    required NewReservationCubit cubit,
    required Reservation newReservation,
    required double actualPrice,
    required bool isEdit,
    required StackRouter appRouter,
    required User specialist,
    required String currency,
    required void Function(Reservation reservation) handleCreatedReservation,
    required Future<void> Function({
      required BuildContext context,
      required StackRouter appRouter,
      required User specialist,
      required String currency,
      required Reservation reservation,
      Function(Reservation)? onReservationCreated,
    })
    handleConfirmedReservation,
    required Tuple5<PaymentMethod, double, double, bool, bool> result,
    Function(Reservation)? onReservationCreated,
    bool isConfirm = false,
  }) async {
    final NewReservationState state = cubit.state;
    Reservation createdReservation = newReservation.copyWith();
    final Completer<bool> flowCompleter = Completer<bool>();

    if (!sheetContext.mounted) {
      if (!flowCompleter.isCompleted) {
        flowCompleter.complete(false);
      }
      return false;
    }

    final PaymentMethod selectedPaymentMethod = result.value1;
    final double cash = result.value2;
    final double credit = result.value3;
    bool useNearpay = result.value4;
    final bool isRetrying = result.value5;

    Reservation buildReservationWithPayment({required bool payViaNearpay}) =>
        createdReservation.copyWith(
          status: payViaNearpay ? null : ElementStatus.completed,
          paymentMethod: selectedPaymentMethod,
          totalPriceCash: cash,
          totalPriceCredit: credit,
          totalPrice: cash + credit,
          paidPrice: actualPrice,
          discount: actualPrice - (cash + credit),
        );

    // If user selected NearPay, validate POS activation first.
    // If the POS is not activated, ask the user to continue without NearPay
    // or cancel the operation.
    if (useNearpay) {
      final Either<String, bool> activationResult = await cubit
          .isCurrentPosActivated();
      final bool? isActivated = activationResult.fold((String message) {
        sheetContext.showErrorSnackBar(message: message);
        return null;
      }, (bool value) => value);

      if (isActivated == null) {
        return false;
      }

      if (!isActivated) {
        final bool? continueWithoutNearpay =
            await CustomBottomSheet.showNearpayNotConnectedConfirmationSheet(
              context: sheetContext,
            );

        // Cancel: keep the payment sheet open and stop the flow.
        if (continueWithoutNearpay != true) {
          return false;
        }

        // Continue without NearPay.
        useNearpay = false;
      }
    }

    final Reservation reservationWithPayment = buildReservationWithPayment(
      payViaNearpay: useNearpay,
    );

    bool opSuccess = false;

    // Persist reservation: update when editing or when existing reservation
    // needs changes; otherwise create a new reservation.
    Future<Either<String, Reservation>>? operation;

    // Helper to fold result and update state variables consistently
    Future<void> handleOperationResult(
      Future<Either<String, Reservation>> op,
    ) async {
      // Await the operation result
      final Either<String, Reservation> value = await op;
      value.fold(
        (String message) => sheetContext.showErrorSnackBar(message: message),
        (Reservation reservation) {
          opSuccess = true;
          // Always use the server-returned reservation going forward
          createdReservation = reservation;
          if (useNearpay) {
            handleCreatedReservation(
              reservation.copyWith(specialistId: specialist.id),
            );
          }
        },
      );
    }

    final String? existingReservationId =
        reservationWithPayment.id ??
        state.reservation?.id ??
        createdReservation.id;

    // In retry mode we must have an existing reservation ID. Creating a new
    // reservation on retry can lead to duplicates and desynchronized payment
    // state.
    if (isRetrying && existingReservationId == null) {
      sheetContext.showErrorSnackBar(message: LocaleKeys.error_happened.tr());
      cubit.updateRequestStatus(RequestStatus.ready);
      if (!flowCompleter.isCompleted) {
        flowCompleter.complete(false);
      }
      return false;
    }

    if ((isEdit || isRetrying) && existingReservationId != null) {
      final Reservation existingReservation = reservationWithPayment.copyWith(
        id: existingReservationId,
      );
      operation = cubit.updateReservation(
        existingReservation,
        // In retry mode, always compare with original to catch any changes
        compareWithOriginal: isRetrying == false,
        payViaNearpay: useNearpay,
        isConfirm: isConfirm,
      );
      await handleOperationResult(operation);
    } else {
      if (createdReservation.id != null) {
        // If payment-related fields changed, update existing reservation.
        final Reservation? existing = state.reservation;
        final bool paymentChanged = existing == null
            ? true
            : (existing.paymentMethod != reservationWithPayment.paymentMethod ||
                  existing.totalPriceCash !=
                      reservationWithPayment.totalPriceCash ||
                  existing.totalPriceCredit !=
                      reservationWithPayment.totalPriceCredit ||
                  existing.totalPrice != reservationWithPayment.totalPrice);

        if (paymentChanged) {
          operation = cubit.updateReservation(
            reservationWithPayment,
            compareWithOriginal: false,
            payViaNearpay: useNearpay,
            isConfirm: isConfirm,
          );
          await handleOperationResult(operation);
        } else {
          // No payment-related changes -> treat as success
          opSuccess = true;
          if (useNearpay) {
            handleCreatedReservation(
              createdReservation.copyWith(specialistId: specialist.id),
            );
          }
        }
      } else {
        operation = cubit.createReservation(
          reservationWithPayment,
          payViaNearpay: useNearpay,
        );
        await handleOperationResult(operation);
      }
    }

    if (!opSuccess) {
      if (!flowCompleter.isCompleted) {
        flowCompleter.complete(false);
      }
      return false;
    }

    // Payment orchestration
    if (useNearpay) {
      logger.i(
        'Starting NearPay payment for reservation ID '
        '${createdReservation.id}',
      );
      handleNearPayPayment(
        context: outerContext,
        reservation: createdReservation,
        // onReaderFinished: () {
        //   Future<void>.delayed(const Duration(seconds: 2), () {
        //     if (!flowCompleter.isCompleted) {
        //       // Close the payment sheet and show the retry sheet instead.
        //       // Returning `true` from the confirm callback closes the payment sheet.
        //       flowCompleter.complete(true);

        //       try {
        //         if (sheetContext.mounted) {
        //           Navigator.maybePop(sheetContext);
        //         } else if (outerContext.mounted) {
        //           Navigator.maybePop(outerContext);
        //         }
        //       } catch (_) {}

        //       final BuildContext? globalContext =
        //           appRouter.globalRouterKey.currentContext;
        //       if (sheetContext.mounted || (globalContext?.mounted == true)) {
        //         cubit.updateRequestStatus(RequestStatus.failure);
        //         PaymentRetryBottomSheet.show(
        //           context: sheetContext.mounted ? sheetContext : globalContext!,
        //           reservation: createdReservation,
        //           errorMessage: LocaleKeys.payment_was_not_completed.tr(),
        //           onSuccess: () => handleConfirmedReservation(
        //             context: outerContext,
        //             reservation: createdReservation.copyWith(
        //               status: ElementStatus.completed,
        //               paymentStatus: PaymentStatus.succeeded,
        //             ),
        //             appRouter: appRouter,
        //             onReservationCreated: onReservationCreated,
        //             currency: currency,
        //             specialist: specialist,
        //           ),
        //         );
        //       }
        //     }
        //   });
        // },
        onSendTransactionCompleted: (PurchaseResponse response) async {
          if (!flowCompleter.isCompleted) {
            flowCompleter.complete(true);
          }

          await Future<void>.delayed(kTransitionDuration, () {});

          final BuildContext? globalContext =
              appRouter.globalRouterKey.currentContext;

          if (outerContext.mounted || (globalContext?.mounted == true)) {
            final Reservation completedReservation = createdReservation
                .copyWith(
                  status: ElementStatus.completed,
                  paymentStatus: PaymentStatus.succeeded,
                );

            await handleConfirmedReservation(
              context: outerContext.mounted ? outerContext : globalContext!,
              reservation: completedReservation,
              appRouter: appRouter,
              onReservationCreated: onReservationCreated,
              currency: currency,
              specialist: specialist,
            );
          }
        },
        onSendTransactionFailure: (String message) async {
          logger.e(
            'NearPay payment failed for reservation ID '
            '${createdReservation.id}: $message',
          );
          if (!flowCompleter.isCompleted) {
            // Keep the payment sheet visible. We'll show the retry sheet over it.
            flowCompleter.complete(false);

            final BuildContext? globalContext =
                appRouter.globalRouterKey.currentContext;
            final BuildContext? retryContext = sheetContext.mounted
                ? sheetContext
                : (globalContext?.mounted == true ? globalContext : null);

            if (retryContext != null) {
              // Defer showing the retry sheet so the payment sheet can exit
              // its loading state cleanly.
              Future<void>.delayed(kTransitionDuration, () {
                if (!retryContext.mounted) {
                  return;
                }
                cubit.updateRequestStatus(RequestStatus.failure);

                PaymentRetryBottomSheet.show(
                  context: retryContext,
                  actionContext: retryContext,
                  reservation: createdReservation,
                  errorMessage: message,
                  onSuccess: () async {
                    // Payment succeeded after retry: close the payment sheet
                    // (still open underneath), then proceed with success flow.
                    try {
                      if (retryContext.mounted) {
                        await Navigator.maybePop(retryContext);
                      }
                    } catch (_) {}

                    await handleConfirmedReservation(
                      context: outerContext.mounted
                          ? outerContext
                          : (globalContext?.mounted == true
                                ? globalContext!
                                : retryContext),
                      reservation: createdReservation.copyWith(
                        status: ElementStatus.completed,
                        paymentStatus: PaymentStatus.succeeded,
                      ),
                      appRouter: appRouter,
                      onReservationCreated: onReservationCreated,
                      currency: currency,
                      specialist: specialist,
                    );
                  },
                );
              });
            }
          }
        },
      );
    } else {
      if (!flowCompleter.isCompleted) {
        flowCompleter.complete(true);
      }

      if (appRouter.globalRouterKey.currentContext?.mounted == true) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (appRouter.globalRouterKey.currentContext?.mounted == true) {
            await handleConfirmedReservation(
              context: appRouter.globalRouterKey.currentContext!,
              reservation: createdReservation,
              appRouter: appRouter,
              onReservationCreated: onReservationCreated,
              currency: currency,
              specialist: specialist,
            );
          }
        });
      }
    }

    final bool flowResult = await flowCompleter.future;
    logger.i('Flow result: $flowResult');
    return flowResult;
  }

  static Future<String?> handleNearPayPayment({
    required BuildContext context,
    required Reservation reservation,
    Function()? onReaderFinished,
    Function(String message)? onSendTransactionFailure,
    Function(PurchaseResponse response)? onSendTransactionCompleted,
  }) async {
    // Set loading state when starting NearPay payment
    _updateRequestStatus(context, RequestStatus.loading);

    final Completer<String?> resultCompleter = Completer<String?>();

    bool didInvokeFailureCallback = false;
    bool didInvokeSuccessCallback = false;
    bool didInvokeReaderFinishedCallback = false;

    try {
      // IMPORTANT: Do not await the NearPay SDK Future here.
      // Some SDK paths can invoke callbacks but never complete the Future.
      unawaited(
        PaymentService.instance
            .processNearPayPayment(
              context: context,
              reservation: reservation,
              onReaderFinished: () {
                didInvokeReaderFinishedCallback = true;
                onReaderFinished?.call();

                // Reader finished can happen on success or cancellation.
                // Only treat it as failure if no success/failure arrives shortly.
                Future<void>.delayed(const Duration(seconds: 2), () {
                  if (didInvokeSuccessCallback || didInvokeFailureCallback) {
                    return;
                  }
                  _updateReservationPaymentStatus(
                    context,
                    reservation,
                    PaymentStatus.failed,
                  );
                  _updateRequestStatus(context, RequestStatus.ready);
                  if (!resultCompleter.isCompleted) {
                    resultCompleter.complete(
                      LocaleKeys.payment_was_not_completed.tr(),
                    );
                  }
                });
              },
              onSendTransactionFailure: (String message) {
                didInvokeFailureCallback = true;
                _updateReservationPaymentStatus(
                  context,
                  reservation,
                  PaymentStatus.failed,
                );
                _updateRequestStatus(context, RequestStatus.ready);
                onSendTransactionFailure?.call(message);
                if (!resultCompleter.isCompleted) {
                  resultCompleter.complete(message);
                }
              },
              onSendTransactionCompleted: (PurchaseResponse response) {
                didInvokeSuccessCallback = true;
                _updateRequestStatus(context, RequestStatus.success);
                onSendTransactionCompleted?.call(response);
                if (!resultCompleter.isCompleted) {
                  resultCompleter.complete(null);
                }
              },
            )
            .then((String? result) {
              // If NearPay returns an error string without callbacks.
              if (result != null && context.mounted) {
                _updateReservationPaymentStatus(
                  context,
                  reservation,
                  PaymentStatus.failed,
                );
                _updateRequestStatus(context, RequestStatus.ready);

                if (!didInvokeFailureCallback &&
                    !didInvokeSuccessCallback &&
                    !didInvokeReaderFinishedCallback) {
                  onSendTransactionFailure?.call(result);
                  if (!resultCompleter.isCompleted) {
                    resultCompleter.complete(result);
                  }
                }
              }

              // If it returned success without callbacks.
              if (result == null && !resultCompleter.isCompleted) {
                _updateRequestStatus(context, RequestStatus.success);
                resultCompleter.complete(null);
              }
            })
            .catchError((Object e, StackTrace s) {
              logger.e('NearPay payment threw', error: e, stackTrace: s);
              if (context.mounted) {
                _updateRequestStatus(context, RequestStatus.ready);
              }
              if (!resultCompleter.isCompleted) {
                resultCompleter.complete(LocaleKeys.error_happened.tr());
              }
            }),
      );

      return await resultCompleter.future.timeout(
        const Duration(minutes: 3, seconds: 5),
        onTimeout: () {
          if (context.mounted) {
            _updateRequestStatus(context, RequestStatus.ready);
          }
          return LocaleKeys.payment_was_not_completed.tr();
        },
      );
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
    bool isConfirm = false,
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
    final bool isDone = state.isDone;

    // Prevent multiple simultaneous invocations
    if (state.requestStatus.isLoading) {
      return;
    }

    // Set loading state at the beginning of the operation
    _updateRequestStatus(context, RequestStatus.loading);

    try {
      final String currency = salonSettings.currency.code;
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
            finishTime: _computeFinishTimeFromState(state),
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
            final User specialist = (state.availableUsers ?? const <User>[])
                .firstWhere(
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

            // Keep NearPay (Shareek Pay) enablement in sync with cubit state.
            // Show Smart Pay only when a posProfile exists and device is activated.
            final bool isCountrySupported =
                cubit.state.posProfile?.nearPayCountry != null;
            final bool isReady =
                cubit.state.posProfile?.status.isActive == true &&
                cubit.state.hasNfc &&
                cubit.state.hasNecessaryPermissions &&
                cubit.state.isDeviceActivated &&
                !cubit.state.isDeveloperModeEnabled &&
                isCountrySupported;
            final ValueNotifier<bool?> enableNearpayNotifier =
                ValueNotifier<bool?>(isReady);
            final StreamSubscription<NewReservationState>
            enableNearpaySubscription = cubit.stream.listen((
              NewReservationState state,
            ) {
              final bool isCountrySupported =
                  state.posProfile?.nearPayCountry != null;

              enableNearpayNotifier.value =
                  state.posProfile?.status.isActive == true &&
                  state.hasNfc &&
                  state.hasNecessaryPermissions &&
                  state.isDeviceActivated &&
                  !state.isDeveloperModeEnabled &&
                  isCountrySupported;
            });
            unawaited(cubit.isCurrentPosActivated());

            if (!context.mounted) {
              enableNearpaySubscription.cancel();
              enableNearpayNotifier.dispose();
              _updateRequestStatus(context, RequestStatus.ready);
              return;
            }

            // Ask for payment information again since there are changes
            await CustomBottomSheet.showPaymentSheet(
              context: context,
              currency: currency,
              actualPrice: actualPrice,
              reservationId: isConfirm ? state.reservation?.id : null,
              defaultPaymentMethod: finalReservation.paymentMethod,
              enableNearpayNotifier: enableNearpayNotifier,
              isEdit: isRetrying || isEdit || isConfirm,
              campaignDiscountAmount:
                  state.reservation?.campaignDiscountAmount ?? 0,
              onConfirm:
                  (
                    BuildContext sheetContext,
                    Tuple5<PaymentMethod, double, double, bool, bool> result,
                  ) async => _onPaymentSheetConfirm(
                    sheetContext: sheetContext,
                    outerContext: context,
                    cubit: cubit,
                    newReservation:
                        context.read<NewReservationCubit>().state.reservation ??
                        finalReservation,
                    actualPrice: actualPrice,
                    isEdit: isRetrying || isEdit || result.value5,
                    appRouter: appRouter,
                    specialist: specialist,
                    currency: currency,
                    handleCreatedReservation: handleCreatedReservation,
                    handleConfirmedReservation: handleConfirmedReservation,
                    onReservationCreated: onReservationCreated,
                    result: result,
                    isConfirm: isConfirm,
                  ),
            );

            // Dispose the notifier after the sheet closes
            await enableNearpaySubscription.cancel();
            enableNearpayNotifier.dispose();

            if (!context.mounted) {
              return;
            }
            _updateRequestStatus(context, RequestStatus.ready);
          } else {
            // Get the specialist info
            final User specialist = (state.availableUsers ?? const <User>[])
                .firstWhere(
                  (User user) => user.id == state.selectedSpecialistId,
                  orElse: () => kNullUser,
                );
            // No changes: still show the payment sheet (requested UX), then
            // proceed with NearPay through the normal payment-sheet confirm flow.
            ValueNotifier<bool?>? enableNearpayNotifier;
            StreamSubscription<NewReservationState>? enableNearpaySubscription;
            try {
              final double totalServicesPrice =
                  state.selectedServices.getTotalPrice;
              final double totalServicesPackagePrice =
                  state.selectedServicesPackages.getTotalPrice;
              final double actualPrice =
                  totalServicesPrice + totalServicesPackagePrice;

              enableNearpayNotifier = ValueNotifier<bool?>(
                cubit.state.isDeviceActivated,
              );
              enableNearpaySubscription = cubit.stream.listen((
                NewReservationState s,
              ) {
                enableNearpayNotifier!.value = s.isDeviceActivated;
              });

              if (!context.mounted) {
                await enableNearpaySubscription.cancel();
                enableNearpayNotifier.dispose();
                return;
              }

              await CustomBottomSheet.showPaymentSheet(
                context: context,
                currency: currency,
                actualPrice: actualPrice,
                reservationId: existingReservation.id,
                defaultPaymentMethod: existingReservation.paymentMethod,
                enableNearpayNotifier: enableNearpayNotifier,
                isEdit: true,
                campaignDiscountAmount:
                    existingReservation.campaignDiscountAmount,
                onConfirm:
                    (
                      BuildContext sheetContext,
                      Tuple5<PaymentMethod, double, double, bool, bool> result,
                    ) async {
                      // Force retry-mode semantics for _onPaymentSheetConfirm.
                      final Tuple5<PaymentMethod, double, double, bool, bool>
                      retryResult =
                          Tuple5<PaymentMethod, double, double, bool, bool>(
                            result.value1,
                            result.value2,
                            result.value3,
                            result.value4,
                            true,
                          );

                      return _onPaymentSheetConfirm(
                        sheetContext: sheetContext,
                        outerContext: context,
                        cubit: cubit,
                        newReservation:
                            context
                                .read<NewReservationCubit>()
                                .state
                                .reservation ??
                            existingReservation,
                        actualPrice: actualPrice,
                        isEdit: true,
                        appRouter: appRouter,
                        specialist: specialist,
                        currency: currency,
                        handleCreatedReservation: handleCreatedReservation,
                        handleConfirmedReservation: handleConfirmedReservation,
                        onReservationCreated: onReservationCreated,
                        result: retryResult,
                        isConfirm: isConfirm,
                      );
                    },
              );
            } finally {
              await enableNearpaySubscription?.cancel();
              enableNearpayNotifier?.dispose();
              if (context.mounted) {
                _updateRequestStatus(context, RequestStatus.ready);
              }
            }
          }
        }
      } else {
        if ((isEdit || isConfirm) &&
            !state.isThereAnyChanges &&
            !state.isDone) {
          // Send reservation create/update failure event (no changes)
          _eventSender?.addEvent(
            AnalyticsEvent(
              isEdit
                  ? _eventTags.editAppointmentFailure
                  : isConfirm
                  ? _eventTags.confirmAppointmentFailure
                  : _eventTags.scheduleNewAppointmentFailure,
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

        // Validate form fields
        final User specialist = (state.availableUsers ?? const <User>[])
            .firstWhere(
              (User user) => user.id == state.selectedSpecialistId,
              orElse: () => kNullUser,
            );

        final bool isServiceSelectionInvalid =
            state.selectedServices.isEmpty &&
            state.selectedServicesPackages.isEmpty &&
            state.isDone;

        final bool isSpecialistNotSelected =
            state.selectedSpecialistId == null && state.isDone;

        final bool isServiceRequiredButNotSelected =
            isDone &&
            // !(salonSettings.enableBookWithoutService) &&
            state.selectedServices.isEmpty &&
            state.selectedServicesPackages.isEmpty;

        final bool hasAnyClientInput =
            clientNameController.text.trim().isNotEmpty ||
            clientPhoneController.text.trim().isNotEmpty;
        final bool isClientPhoneMissing =
            hasAnyClientInput && clientPhoneController.text.trim().isEmpty;

        if (isClientPhoneMissing) {
          _eventSender?.addEvent(
            AnalyticsEvent(
              isEdit
                  ? _eventTags.editAppointmentFailure
                  : isConfirm
                  ? _eventTags.confirmAppointmentFailure
                  : _eventTags.scheduleNewAppointmentFailure,
              properties: <String, dynamic>{
                'failure_reason': 'client_phone_missing',
                'response_code': '',
              },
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
                  isAndroid: !kIsWeb && Platform.isAndroid,
                  isTablet: context.mediaQuery.size.width > 768,
                  isNotSpecialist: PermissionHelper.hasPermission(
                    PermissionKey.viewAllAppointments,
                  ),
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
                  ? _eventTags.editAppointmentFailure
                  : isConfirm
                  ? _eventTags.confirmAppointmentFailure
                  : _eventTags.scheduleNewAppointmentFailure,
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
                  isAndroid: !kIsWeb && Platform.isAndroid,
                  isTablet: context.mediaQuery.size.width > 768,
                  isNotSpecialist: PermissionHelper.hasPermission(
                    PermissionKey.viewAllAppointments,
                  ),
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
                  ? _eventTags.editAppointmentFailure
                  : isConfirm
                  ? _eventTags.confirmAppointmentFailure
                  : _eventTags.scheduleNewAppointmentFailure,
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
                  isAndroid: !kIsWeb && Platform.isAndroid,
                  isTablet: context.mediaQuery.size.width > 768,
                  isNotSpecialist: PermissionHelper.hasPermission(
                    PermissionKey.viewAllAppointments,
                  ),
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
                  ? _eventTags.editAppointmentFailure
                  : isConfirm
                  ? _eventTags.confirmAppointmentFailure
                  : _eventTags.scheduleNewAppointmentFailure,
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
                  isAndroid: !kIsWeb && Platform.isAndroid,
                  isTablet: context.mediaQuery.size.width > 768,
                  isNotSpecialist: PermissionHelper.hasPermission(
                    PermissionKey.viewAllAppointments,
                  ),
                );
              },
            ),
          );

          // Reset request status before returning
          _updateRequestStatus(context, RequestStatus.ready);
          return;
        }

        // Final time verification moved here as the last step before any
        // reservation creation/update or payment orchestration. This centralizes
        // both the "future appointment" confirmation (for confirmed/resolved
        // reservations) and the "past appointment" confirmation (for
        // scheduled/unconfirmed reservations).
        final DateTime now = DateTimeUtils.getCurrentTimeInSalonTimezone();
        final DateTime selectedTime = state.selectedTime;

        // Truncate both times to the minute so that any time within the same
        // minute is treated as equivalent (no unnecessary warnings).
        final DateTime nowTruncated = DateTime(
          now.year,
          now.month,
          now.day,
          now.hour,
          now.minute,
        );
        final DateTime selectedTruncated = DateTime(
          selectedTime.year,
          selectedTime.month,
          selectedTime.day,
          selectedTime.hour,
          selectedTime.minute,
        );

        if (state.isDone) {
          // Confirmed reservation: warn if appointment is set for the future.
          if (selectedTruncated.isAfter(nowTruncated)) {
            final bool? confirmed = await CustomBottomSheet.show(
              context,
              title: LocaleKeys.warning.tr(),
              height: 350,
              widget: (BuildContext sheetContext) => Center(
                child: Column(
                  spacing: 12,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    kGap10,
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 60,
                      color: kYellow,
                    ),

                    Text(
                      LocaleKeys.future_appointment_warning.tr(),
                      textAlign: TextAlign.center,
                      style: Theme.of(sheetContext).textTheme.titleMedium,
                    ),
                    const Spacer(),

                    Row(
                      spacing: 14,
                      children: <Widget>[
                        Expanded(
                          child: IndicatorButton(
                            isLoading: false,
                            outlined: true,
                            onPressed: () =>
                                Navigator.of(sheetContext).pop(false),
                            text: LocaleKeys.back.tr(),
                          ),
                        ),
                        Expanded(
                          child: IndicatorButton(
                            isLoading: false,
                            onPressed: () =>
                                Navigator.of(sheetContext).pop(true),
                            text: LocaleKeys.confirm.tr(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );

            if (confirmed != true) {
              _updateRequestStatus(context, RequestStatus.ready);
              return;
            }
          }
        } else {
          // Scheduled (not completed) reservation: warn if appointment is in the past.
          if (selectedTruncated.isBefore(nowTruncated)) {
            final bool? proceed = await CustomBottomSheet.show(
              context,
              title: LocaleKeys.warning.tr(),
              height: 350,
              widget: (BuildContext sheetContext) => Center(
                child: Column(
                  spacing: 12,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    kGap10,
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 60,
                      color: kYellow,
                    ),

                    Text(
                      LocaleKeys.past_appointment_warning.tr(),
                      textAlign: TextAlign.center,
                      style: Theme.of(sheetContext).textTheme.titleMedium,
                    ),
                    const Spacer(),

                    Row(
                      spacing: 14,
                      children: <Widget>[
                        Expanded(
                          child: IndicatorButton(
                            isLoading: false,
                            outlined: true,
                            onPressed: () =>
                                Navigator.of(sheetContext).pop(false),
                            text: (LocaleKeys.back.tr()),
                          ),
                        ),
                        Expanded(
                          child: IndicatorButton(
                            isLoading: false,
                            onPressed: () =>
                                Navigator.of(sheetContext).pop(true),
                            text: LocaleKeys.confirm.tr(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );

            if (proceed != true) {
              _updateRequestStatus(context, RequestStatus.ready);
              return;
            }
          }
        }

        final double totalPrice =
            state.selectedServices.getTotalPrice +
            state.selectedServicesPackages.getTotalPrice;
        Reservation newReservation = state.reservation != null
            ? state.reservation!.copyWith(
                specialistId: state.selectedSpecialistId,
                startTime: state.selectedTime,
                finishTime: _computeFinishTimeFromState(state),
                paidPrice: totalPrice,
                status: state.isDone
                    ? ElementStatus.completed
                    : ElementStatus.active,
                services: state.selectedServices,
                servicesPackage: state.selectedServicesPackages,
              )
            : Reservation(
                createdBy: appServices.user?.id ?? '0',
                specialistId: state.selectedSpecialistId ?? '0',
                closingCause: '',
                totalPriceCredit: 0,
                totalPriceCash: 0,
                totalPrice: 0,
                actualPrice: totalPrice,
                discount: 0,
                totalTax: totalPrice * 0.15,
                tax: 0.15,
                startTime: state.selectedTime,
                finishTime: _computeFinishTimeFromState(state),
                status: state.isDone
                    ? ElementStatus.completed
                    : ElementStatus.active,
                services: state.selectedServices,
                servicesPackage: state.selectedServicesPackages,
                timeCreated: DateTimeUtils.getCurrentTimeInSalonTimezone(),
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

          // Keep NearPay (Shareek Pay) enablement in sync with cubit state.
          // Show Smart Pay only when a posProfile exists and device is activated.
          final bool isCountrySupported =
              cubit.state.posProfile?.nearPayCountry != null;
          final bool isReady =
              cubit.state.posProfile?.status.isActive == true &&
              cubit.state.hasNfc &&
              cubit.state.hasNecessaryPermissions &&
              cubit.state.isDeviceActivated &&
              !cubit.state.isDeveloperModeEnabled &&
              isCountrySupported;
          final ValueNotifier<bool?> enableNearpayNotifier =
              ValueNotifier<bool?>(isReady);
          final StreamSubscription<NewReservationState>
          enableNearpaySubscription = cubit.stream.listen((
            NewReservationState s,
          ) {
            final bool isCountrySupported =
                s.posProfile?.nearPayCountry != null;
            enableNearpayNotifier.value =
                s.posProfile?.status.isActive == true &&
                s.hasNfc &&
                s.hasNecessaryPermissions &&
                s.isDeviceActivated &&
                !s.isDeveloperModeEnabled &&
                isCountrySupported;
          });
          unawaited(cubit.isCurrentPosActivated());

          if (!context.mounted) {
            await enableNearpaySubscription.cancel();
            enableNearpayNotifier.dispose();
            _updateRequestStatus(context, RequestStatus.ready);
            return;
          }

          try {
            await CustomBottomSheet.showPaymentSheet(
              context: context,
              currency: currency,
              actualPrice: actualPrice,
              reservationId: isConfirm ? state.reservation?.id : null,
              defaultPaymentMethod: defaultPaymentMethod,
              enableNearpayNotifier: enableNearpayNotifier,
              isEdit: isEdit || isConfirm,
              campaignDiscountAmount:
                  state.reservation?.campaignDiscountAmount ?? 0,
              onConfirm:
                  (
                    BuildContext sheetContext,
                    Tuple5<PaymentMethod, double, double, bool, bool> result,
                  ) async {
                    logger.i(
                      'Re-invoking payment sheet confirm handler after retry',
                    );
                    return _onPaymentSheetConfirm(
                      sheetContext: sheetContext,
                      outerContext: context,
                      cubit: cubit,
                      newReservation: state.reservation != null
                          ? state.reservation!.copyWith(
                              specialistId: state.selectedSpecialistId,
                              startTime: state.selectedTime,
                              finishTime: state.selectedTime.add(
                                const Duration(minutes: 30),
                              ),
                              paidPrice: totalPrice,
                              status: state.isDone
                                  ? ElementStatus.completed
                                  : ElementStatus.active,
                              services: state.selectedServices,
                              servicesPackage: state.selectedServicesPackages,
                            )
                          : Reservation(
                              createdBy: appServices.user?.id ?? '0',
                              specialistId: state.selectedSpecialistId ?? '0',
                              closingCause: '',
                              totalPriceCredit: 0,
                              totalPriceCash: 0,
                              totalPrice: 0,
                              actualPrice: totalPrice,
                              discount: 0,
                              totalTax: totalPrice * 0.15,
                              tax: 0.15,
                              startTime: state.selectedTime,
                              finishTime: _computeFinishTimeFromState(state),
                              status: state.isDone
                                  ? ElementStatus.completed
                                  : ElementStatus.active,
                              services: state.selectedServices,
                              servicesPackage: state.selectedServicesPackages,
                              timeCreated:
                                  DateTimeUtils.getCurrentTimeInSalonTimezone(),
                              paymentMethod: PaymentMethod.credit,
                            ),
                      actualPrice: actualPrice,
                      isEdit: isEdit,
                      appRouter: appRouter,
                      specialist: specialist,
                      currency: currency,
                      handleCreatedReservation: handleCreatedReservation,
                      handleConfirmedReservation: handleConfirmedReservation,
                      onReservationCreated: onReservationCreated,
                      result: result,
                      isConfirm: isConfirm,
                    );
                  },
            );
          } finally {
            await enableNearpaySubscription.cancel();
            enableNearpayNotifier.dispose();
          }

          // After the payment sheet closes, ensure context is still mounted
          if (!context.mounted) {
            return;
          }
          _updateRequestStatus(context, RequestStatus.ready);
        } else {
          // Unconfirmed reservation
          // For isConfirm: if the user chose not to complete the reservation,
          // still persist any edits they made before tapping save.
          if (isEdit || isConfirm) {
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
            // If reservation exists, update it when payment-related fields changed
            if (newReservation.id != null) {
              final Reservation? existing = state.reservation;
              final bool paymentChanged = existing == null
                  ? true
                  : (existing.paymentMethod != newReservation.paymentMethod ||
                        existing.totalPriceCash !=
                            newReservation.totalPriceCash ||
                        existing.totalPriceCredit !=
                            newReservation.totalPriceCredit ||
                        existing.totalPrice != newReservation.totalPrice);

              if (paymentChanged) {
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
                await handleConfirmedReservation(
                  context: context,
                  reservation: newReservation,
                  appRouter: appRouter,
                  onReservationCreated: onReservationCreated,
                  currency: currency,
                  specialist: specialist,
                );
              }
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
    // Track sheet opened event
    _eventSender?.addEvent(
      AnalyticsEvent(
        _eventTags.addAppointmentServicesClicked,
        properties: <String, dynamic>{
          'services_count':
              state.selectedServices.length +
              state.selectedServicesPackages.length,
          'services': <String>[
            ...state.selectedServices.map((Service s) => s.name),
            ...state.selectedServicesPackages.map(
              (ServicesPackage p) => p.name,
            ),
          ],
        },
      ),
    );

    // ...full function code from previous pickServices...
    final Size size = context.mediaQuery.size;
    final TextTheme textTheme = context.textTheme;

    String searchQuery = '';
    final List<Service> selectedService = state.selectedServices.toList();
    final List<ServicesPackage> selectedServicesPackages = state
        .selectedServicesPackages
        .toList();
    final List<Service> availableServices = List<Service>.from(
      state.availableServices ?? const <Service>[],
    );
    for (final Service service in selectedService) {
      if (!availableServices.any((Service item) => item.id == service.id)) {
        availableServices.add(service);
      }
    }
    for (final Service service in state.reservation?.services ?? <Service>[]) {
      if (!availableServices.any((Service item) => item.id == service.id)) {
        availableServices.add(service);
      }
    }

    final List<ServicesPackage> availableServicesPackages =
        List<ServicesPackage>.from(
          state.availableServicesPackages ?? const <ServicesPackage>[],
        );
    for (final ServicesPackage servicePackage in selectedServicesPackages) {
      if (!availableServicesPackages.any(
        (ServicesPackage item) => item.id == servicePackage.id,
      )) {
        availableServicesPackages.add(servicePackage);
      }
    }
    for (final ServicesPackage servicePackage
        in state.reservation?.servicesPackage ?? <ServicesPackage>[]) {
      if (!availableServicesPackages.any(
        (ServicesPackage item) => item.id == servicePackage.id,
      )) {
        availableServicesPackages.add(servicePackage);
      }
    }

    final Map<String, Service> originalServicesMap = <String, Service>{
      for (final Service service in state.selectedServices) service.id: service,
    };
    final Map<String, ServicesPackage> originalPackagesMap =
        <String, ServicesPackage>{
          for (final ServicesPackage package in state.selectedServicesPackages)
            package.id: package,
        };

    final TextEditingController searchController = TextEditingController();
    int pageIndex = 0;
    bool tabControllerListenerAdded = false;

    await CustomBottomSheet.show(
      context,
      height: size.height * 0.8,
      title: LocaleKeys.select_service_and_package.tr(),
      widget: (BuildContext sheetContext) => StatefulBuilder(
        builder: (BuildContext context, setter) {
          final List<Service> availableSearchResults = availableServices.search(
            searchQuery,
          );
          final List<ServicesPackage> availablePackagesSearchResults =
              availableServicesPackages.search(searchQuery);

          final List<Service> foundedServices = availableSearchResults.map((
            Service availableService,
          ) {
            final Service? originalService =
                originalServicesMap[availableService.id];
            return originalService ?? availableService;
          }).toList();

          final List<ServicesPackage> foundedServicesPackages =
              availablePackagesSearchResults.map((
                ServicesPackage availablePackage,
              ) {
                final ServicesPackage? originalPackage =
                    originalPackagesMap[availablePackage.id];
                return originalPackage ?? availablePackage;
              }).toList();

          // Check for services with price updates
          final List<Service> servicesWithPriceUpdates = foundedServices.where((
            Service service,
          ) {
            try {
              final Service availableService = availableServices.firstWhere(
                (Service s) => s.id == service.id,
              );
              return service.price != availableService.price;
            } catch (_) {
              return false;
            }
          }).toList();

          // Check for packages with price updates
          final List<ServicesPackage> packagesWithPriceUpdates =
              foundedServicesPackages.where((ServicesPackage package) {
                try {
                  final ServicesPackage availablePackage =
                      availableServicesPackages.firstWhere(
                        (ServicesPackage p) => p.id == package.id,
                      );
                  return package.price != availablePackage.price;
                } catch (_) {
                  return false;
                }
              }).toList();

          final bool hasPackagesWithNegativeDiscount = foundedServicesPackages
              .any((ServicesPackage package) => package.hasNegativeDiscount);

          return DefaultTabController(
            length: 2,
            child: Builder(
              builder: (BuildContext context) {
                final TabController tabController = DefaultTabController.of(
                  context,
                );
                if (!tabControllerListenerAdded) {
                  tabController.addListener(() {
                    if (!tabController.indexIsChanging) {
                      setter(() {
                        pageIndex = tabController.index;
                        // Keep current searchQuery when switching tabs so it applies to both lists
                        // Track tab switch event
                        if (pageIndex == 0) {
                          _eventSender?.addEvent(
                            AnalyticsEvent(
                              _eventTags.sheetServicesFilterClicked,
                            ),
                          );
                        } else if (pageIndex == 1) {
                          _eventSender?.addEvent(
                            AnalyticsEvent(
                              _eventTags.sheetPackagesFilterClicked,
                            ),
                          );
                        }
                      });
                    }
                  });
                  tabControllerListenerAdded = true;
                }

                return Column(
                  children: <Widget>[
                    // Search field
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18.0),
                      child: BorderlessTextField(
                        controller: searchController,
                        labelWidget: Text(
                          LocaleKeys.search_by_service_or_package_name.tr(),
                          style: textTheme.bodyLarge?.copyWith(
                            color: context.appColors.onSurfaceSecondary,
                            fontSize: 17,
                          ),
                        ),
                        onChanged: (String value) =>
                            setter(() => searchQuery = value),
                        suffixWidget: searchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  setter(() {
                                    searchQuery = '';
                                    searchController.clear();
                                  });
                                },
                                icon: Icon(
                                  Icons.close,
                                  color: context.appColors.onSurface,
                                ),
                              )
                            : Icon(
                                Icons.search,
                                color: context.appColors.onSurface,
                              ),
                      ),
                    ),

                    // Tabs for Services and Packages
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: UnderlineTabs(
                        controller: tabController,
                        fillWidth: true,
                        slim: true,
                        onTap: (int selected) {
                          if (selected != pageIndex) {
                            // Track tab switch
                            if (selected == 0) {
                              _eventSender?.addEvent(
                                AnalyticsEvent(
                                  _eventTags.sheetServicesFilterClicked,
                                ),
                              );
                            } else if (selected == 1) {
                              _eventSender?.addEvent(
                                AnalyticsEvent(
                                  _eventTags.sheetPackagesFilterClicked,
                                ),
                              );
                            }
                            setter(() {
                              pageIndex = selected;
                              // Keep current searchQuery when switching tabs so it applies to both lists
                            });
                            tabController.animateTo(selected);
                          }
                        },
                        tabs: <String>[
                          LocaleKeys.services,
                          LocaleKeys.services_packages,
                        ],
                      ),
                    ),

                    // Pricing warning info message
                    if (hasPackagesWithNegativeDiscount && pageIndex == 1)
                      Container(
                        margin: const EdgeInsets.fromLTRB(0, 0, 0, 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: context.appColors.warningContainer,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: context.appColors.warningBorder,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.info_outline,
                              color: context.appColors.warning,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                LocaleKeys.packages_negative_discount_warning
                                    .tr(),
                                style: textTheme.bodySmall?.copyWith(
                                  color: context.appColors.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        elevation: 0,
                        child: TabBarView(
                          controller: DefaultTabController.of(context),
                          children: <Widget>[
                            ListView.builder(
                              itemCount: foundedServices.length,
                              itemBuilder: (BuildContext context, int index) {
                                final Service service = foundedServices[index];
                                final bool isSelected = selectedService.any(
                                  (Service s) => s.id == service.id,
                                );
                                final bool hasPriceUpdate =
                                    servicesWithPriceUpdates.any(
                                      (Service s) => s.id == service.id,
                                    );

                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      if (hasPriceUpdate)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: context
                                                .appColors
                                                .successContainer,
                                            borderRadius:
                                                const BorderRadius.only(
                                                  topLeft: Radius.circular(8),
                                                  topRight: Radius.circular(8),
                                                ),
                                            border: Border(
                                              top: BorderSide(
                                                color: context
                                                    .appColors
                                                    .successBorder,
                                                width: 1.5,
                                              ),
                                              left: BorderSide(
                                                color: context
                                                    .appColors
                                                    .successBorder,
                                                width: 1.5,
                                              ),
                                              right: BorderSide(
                                                color: context
                                                    .appColors
                                                    .successBorder,
                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                          child: Row(
                                            children: <Widget>[
                                              Icon(
                                                Icons.info_outline,
                                                color:
                                                    context.appColors.success,
                                                size: 16,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                LocaleKeys
                                                    .price_update_available
                                                    .tr(),
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: context
                                                          .appColors
                                                          .success,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                              const SizedBox(width: 4),
                                              CustomTooltip(
                                                message: LocaleKeys
                                                    .service_price_updated_info
                                                    .tr(),
                                                size: 16,
                                              ),
                                              const Spacer(),
                                              TextButton(
                                                onPressed: () {
                                                  setter(() {
                                                    // Update in selectedService
                                                    final int selectedIndex =
                                                        selectedService
                                                            .indexWhere(
                                                              (Service s) =>
                                                                  s.id ==
                                                                  service.id,
                                                            );
                                                    if (selectedIndex != -1) {
                                                      try {
                                                        final Service
                                                        newService =
                                                            availableServices
                                                                .firstWhere(
                                                                  (Service s) =>
                                                                      s.id ==
                                                                      service
                                                                          .id,
                                                                );
                                                        selectedService[selectedIndex] =
                                                            newService;
                                                        // Update in originalServicesMap to prevent showing price update again
                                                        originalServicesMap[service
                                                                .id] =
                                                            newService;
                                                      } catch (_) {
                                                        // If not found, keep the old one
                                                      }
                                                    }
                                                  });
                                                },
                                                style: TextButton.styleFrom(
                                                  foregroundColor:
                                                      context.appColors.success,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 6,
                                                      ),
                                                  minimumSize: Size.zero,
                                                  tapTargetSize:
                                                      MaterialTapTargetSize
                                                          .shrinkWrap,
                                                  backgroundColor: context
                                                      .appColors
                                                      .updateButtonBackground,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
                                                  ),
                                                ),
                                                child: Text(
                                                  LocaleKeys.update_prices_now
                                                      .tr(),
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      Container(
                                        decoration: hasPriceUpdate
                                            ? BoxDecoration(
                                                border: Border(
                                                  left: BorderSide(
                                                    color: kDarkGreenColor
                                                        .withOpacity(0.3),
                                                    width: 1.5,
                                                  ),
                                                  right: BorderSide(
                                                    color: kDarkGreenColor
                                                        .withOpacity(0.3),
                                                    width: 1.5,
                                                  ),
                                                  bottom: BorderSide(
                                                    color: kDarkGreenColor
                                                        .withOpacity(0.3),
                                                    width: 1.5,
                                                  ),
                                                ),
                                              )
                                            : null,
                                        child: ServiceListTile(
                                          removeBorder: hasPriceUpdate,
                                          currency: currency,
                                          service: service,
                                          isSelected: isSelected,
                                          shape: hasPriceUpdate
                                              ? const RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.zero,
                                                )
                                              : const RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.all(
                                                        Radius.circular(8),
                                                      ),
                                                ),
                                          onTap: () {
                                            setter(
                                              () => isSelected
                                                  ? selectedService.removeWhere(
                                                      (Service s) =>
                                                          s.id == service.id,
                                                    )
                                                  : selectedService.add(
                                                      service,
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

                            ListView.builder(
                              itemCount: foundedServicesPackages.length,
                              itemBuilder: (BuildContext context, int index) {
                                final ServicesPackage servicePackage =
                                    foundedServicesPackages[index];
                                final bool isSelected = selectedServicesPackages
                                    .any(
                                      (ServicesPackage s) =>
                                          s.id == servicePackage.id,
                                    );
                                final bool hasPriceUpdate =
                                    packagesWithPriceUpdates.any(
                                      (ServicesPackage p) =>
                                          p.id == servicePackage.id,
                                    );

                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      if (hasPriceUpdate)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: context
                                                .appColors
                                                .successContainer,
                                            borderRadius:
                                                const BorderRadius.only(
                                                  topLeft: Radius.circular(8),
                                                  topRight: Radius.circular(8),
                                                ),
                                            border: Border(
                                              top: BorderSide(
                                                color: context
                                                    .appColors
                                                    .successBorder,
                                                width: 1.5,
                                              ),
                                              left: BorderSide(
                                                color: context
                                                    .appColors
                                                    .successBorder,
                                                width: 1.5,
                                              ),
                                              right: BorderSide(
                                                color: context
                                                    .appColors
                                                    .successBorder,
                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                          child: Row(
                                            children: <Widget>[
                                              Icon(
                                                Icons.info_outline,
                                                color:
                                                    context.appColors.success,
                                                size: 16,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                LocaleKeys
                                                    .price_update_available
                                                    .tr(),
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: context
                                                          .appColors
                                                          .success,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                              const SizedBox(width: 4),
                                              CustomTooltip(
                                                message: LocaleKeys
                                                    .package_price_updated_info
                                                    .tr(),
                                                size: 16,
                                              ),
                                              const Spacer(),
                                              TextButton(
                                                onPressed: () {
                                                  setter(() {
                                                    // Update in selectedServicesPackages
                                                    final int selectedIndex =
                                                        selectedServicesPackages
                                                            .indexWhere(
                                                              (
                                                                ServicesPackage
                                                                p,
                                                              ) =>
                                                                  p.id ==
                                                                  servicePackage
                                                                      .id,
                                                            );
                                                    if (selectedIndex != -1) {
                                                      try {
                                                        final ServicesPackage
                                                        newPackage =
                                                            availableServicesPackages
                                                                .firstWhere(
                                                                  (
                                                                    ServicesPackage
                                                                    p,
                                                                  ) =>
                                                                      p.id ==
                                                                      servicePackage
                                                                          .id,
                                                                );
                                                        selectedServicesPackages[selectedIndex] =
                                                            newPackage;
                                                        // Update in originalPackagesMap to prevent showing price update again
                                                        originalPackagesMap[servicePackage
                                                                .id] =
                                                            newPackage;
                                                      } catch (_) {
                                                        // If not found, keep the old one
                                                      }
                                                    }
                                                  });
                                                },
                                                style: TextButton.styleFrom(
                                                  foregroundColor:
                                                      context.appColors.success,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 6,
                                                      ),
                                                  minimumSize: Size.zero,
                                                  tapTargetSize:
                                                      MaterialTapTargetSize
                                                          .shrinkWrap,
                                                  backgroundColor: context
                                                      .appColors
                                                      .updateButtonBackground,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
                                                  ),
                                                ),
                                                child: Text(
                                                  LocaleKeys.update_prices_now
                                                      .tr(),
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      Container(
                                        decoration: hasPriceUpdate
                                            ? BoxDecoration(
                                                border: Border(
                                                  left: BorderSide(
                                                    color: context
                                                        .appColors
                                                        .successBorder,
                                                    width: 1.5,
                                                  ),
                                                  right: BorderSide(
                                                    color: context
                                                        .appColors
                                                        .successBorder,
                                                    width: 1.5,
                                                  ),
                                                  bottom: BorderSide(
                                                    color: context
                                                        .appColors
                                                        .successBorder,
                                                    width: 1.5,
                                                  ),
                                                ),
                                              )
                                            : null,
                                        child: ServiceListTile(
                                          removeBorder: hasPriceUpdate,
                                          currency: currency,
                                          service: servicePackage,
                                          isSelected: isSelected,
                                          onTap: () {
                                            setter(
                                              () => isSelected
                                                  ? selectedServicesPackages
                                                        .removeWhere(
                                                          (ServicesPackage s) =>
                                                              s.id ==
                                                              servicePackage.id,
                                                        )
                                                  : selectedServicesPackages
                                                        .add(servicePackage),
                                            );
                                          },
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              0,
                                            ),
                                            side:
                                                servicePackage
                                                    .hasNegativeDiscount
                                                ? const BorderSide(
                                                    color: Colors.orange,
                                                    width: 2,
                                                  )
                                                : BorderSide.none,
                                          ),
                                        ),
                                      ),
                                    ],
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
                        onPressed: () {
                          _eventSender?.addEvent(
                            AnalyticsEvent(
                              _eventTags.addAppointmentServicesConfirmedClicked,
                              properties: <String, dynamic>{
                                'services_count':
                                    selectedService.length +
                                    selectedServicesPackages.length,
                                'services': <String>[
                                  ...selectedService.map((Service s) => s.name),
                                  ...selectedServicesPackages.map(
                                    (ServicesPackage p) => p.name,
                                  ),
                                ],
                              },
                            ),
                          );

                          Navigator.pop(context, <String, List<Object>>{
                            'selectedServices': selectedService,
                            'selectedServicesPackages':
                                selectedServicesPackages,
                          });
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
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
