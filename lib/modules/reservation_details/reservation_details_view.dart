import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_terminal_sdk/models/data/purchase_response.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/core/refresh/stale_key.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/new_reservation/new_reservation_view.dart';
import 'package:salon_template/modules/reservation_details/cubit/reservation_details_cubit.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/payment_service.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/custom_tooltip.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/invoice_download_button.dart';
import 'package:salon_template/widgets/payment_retry_bottom_sheet.dart';
import 'package:salon_template/widgets/role_chips.dart';
import 'package:salon_template/widgets/salon_timezone_notice.dart';
import 'package:salon_template/widgets/simple_table_row.dart';
import 'package:salon_template/widgets/web_reservation_flag.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/extensions/reservation_x.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_service.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/invoice_data.dart';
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
import 'package:three_poles_core_app/global.dart';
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

  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  final ShareekEventTags _eventTags = ShareekEventTags.instance;

  final UserSettingsCubit userSettingsCubit = GetIt.I<UserSettingsCubit>();

  @override
  void initState() {
    super.initState();
    currentUser = appServices.user ?? kNullUser;
  }

  void _markReservationStale() {
    if (GetIt.I.isRegistered<RefreshManager>()) {
      GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
        StaleKey.home,
        StaleKey.reservationManagement,
      ]);
    }
  }

  Future<void> onCancel(BuildContext context) async {
    // Track cancel appointment button click
    _eventSender?.addEvent(AnalyticsEvent(_eventTags.cancelAppointmentClicked));

    final TextTheme textTheme = context.textTheme;

    CustomBottomSheet.show(
      context,
      height: 400,
      title: LocaleKeys.cancel_reservation.tr(),
      widget: (BuildContext sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Warning image.
          const Spacer(),
          Center(
            child: Icon(
              Icons.error_outline,
              size: 80,
              color: context.appColors.warning,
            ),
          ),
          const Spacer(),

          // Title
          Text(
            LocaleKeys.are_you_sure_to_cancel_reservation.tr(),
            maxLines: 3,
            style: textTheme.headlineSmall?.copyWith(
              color: context.appColors.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),

          // Note
          Text(
            LocaleKeys.cancel_reservation_note.tr(),
            style: textTheme.titleMedium?.copyWith(
              color: context.appColors.onSurfaceTertiary,
            ),
            textAlign: TextAlign.start,
          ),
          const Spacer(),

          BlocProvider<ReservationDetailsCubit>.value(
            value: context.read<ReservationDetailsCubit>(),
            child: BlocBuilder<ReservationDetailsCubit, ReservationDetailsState>(
              builder: (BuildContext context, ReservationDetailsState state) => Row(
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
                                (
                                  Either<String, Reservation> value,
                                ) => value.fold(
                                  (String message) => context.showErrorSnackBar(
                                    message: message,
                                  ),
                                  (Reservation reservation) {
                                    _markReservationStale();
                                    widget.onReservationUpdated?.call(
                                      reservation,
                                    );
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
                            ?.copyWith(color: context.appColors.onSurface),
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
    // Track confirm appointment button click
    _eventSender?.addEvent(
      AnalyticsEvent(_eventTags.confirmAppointmentClicked),
    );

    final ReservationDetailsCubit cubit = context
        .read<ReservationDetailsCubit>();
    final ReservationDetailsState state = cubit.state;

    // Prevent multiple simultaneous invocations
    if (state.requestStatus.isLoading) {
      return;
    }

    final SalonSettings? salonSettings = context
        .read<UserSettingsCubit>()
        .state
        .salonSettings;
    final String currency = salonSettings?.currency.code ?? '';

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
          action: ReservationAction.confirm,
          onReservationCreated: (Reservation reservation) {
            cubit.init(id: reservation.id ?? '', reservation: reservation);
            _markReservationStale();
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

    // Check if device supports NearPay (Shareek Pay)
    // Initialize notifier to null (loading state) and refresh asynchronously
    final ValueNotifier<bool?> enableNearpayNotifier = ValueNotifier<bool?>(
      null,
    );

    // Refresh POS status asynchronously
    PaymentService.instance
        .isCurrentDevicePos(context: context)
        .then((bool isPos) {
          if (!context.mounted) return;
          try {
            enableNearpayNotifier.value = isPos;
          } catch (_) {
            // Notifier disposed before async callback completed; ignore.
          }
        })
        .catchError((e) {
          if (!context.mounted) return;
          try {
            enableNearpayNotifier.value = false;
          } catch (_) {
            // Notifier disposed before async callback completed; ignore.
          }
        });

    if (!context.mounted) {
      enableNearpayNotifier.dispose();
      return;
    }

    // Check if the cubit is already in loading state to prevent multiple payment sheets
    if (context.read<ReservationDetailsCubit>().state.requestStatus.isLoading) {
      enableNearpayNotifier.dispose();
      return;
    }

    // Show the unified payment sheet used in new_reservation_helpers
    final Tuple5<PaymentMethod, double, double, bool, bool>?
    result = await CustomBottomSheet.showPaymentSheet(
      context: context,
      currency: currency,
      actualPrice: actualPrice,
      reservationId: reservation.id,
      defaultPaymentMethod:
          userSettingsCubit.state.userPreferences.defaultPaymentMethod,
      enableNearpayNotifier: enableNearpayNotifier,
      isEdit: true,
      campaignDiscountAmount: reservation.campaignDiscountAmount,
      onConfirm: (BuildContext sheetContext, Tuple5<PaymentMethod, double, double, bool, bool> result) async {
        // Use a completer to control sheet closing and return flow result
        final Completer<bool> flowCompleter = Completer<bool>();
        if (!context.mounted ||
            context
                .read<ReservationDetailsCubit>()
                .state
                .requestStatus
                .isLoading) {
          if (!flowCompleter.isCompleted) {
            flowCompleter.complete(false);
          }
          return false;
        }

        final PaymentMethod selectedPaymentMethod = result.value1;
        final double cash = result.value2;
        final double credit = result.value3;
        bool useNearpay = result.value4;

        // If user selected NearPay (Shareek Pay), validate POS activation first.
        // If the POS is not activated, ask the user to continue without
        // Shareek Pay or cancel the operation.
        if (useNearpay) {
          final bool isPosActivated = await PaymentService.instance
              .isCurrentDevicePos(context: context)
              .catchError((e) => false);

          if (isPosActivated != true) {
            // Show confirmation sheet: continue without Shareek Pay or cancel
            if (!sheetContext.mounted) {
              if (!flowCompleter.isCompleted) {
                flowCompleter.complete(false);
              }
              return false;
            }

            final bool? userChoice =
                await CustomBottomSheet.showNearpayNotConnectedConfirmationSheet(
                  context: sheetContext,
                );

            if (userChoice == null || userChoice == false) {
              // User canceled - keep payment sheet open
              if (!flowCompleter.isCompleted) {
                flowCompleter.complete(false);
              }
              return false;
            }

            // User chose to continue without Shareek Pay
            useNearpay = false;
          }
        }

        // Update reservation payment details in cubit
        cubit.changePaymentMethod(selectedPaymentMethod);
        cubit.updateCashValue(cash);
        cubit.updateCreditValue(credit);

        // Complete the reservation with the selected payment details
        final Either<String, Reservation> reservationResult = await cubit
            .completeReservation(payViaNearpay: useNearpay);

        await reservationResult.fold(
          (String error) async {
            // Reservation update error: surface inline and complete
            context.showErrorSnackBar(message: error);
            if (!flowCompleter.isCompleted) {
              flowCompleter.complete(false);
            }
          },
          (Reservation reservation) async {
            if (useNearpay) {
              // Handle NearPay payment with proper state management.
              // Complete the completer from the callbacks below.
              _handleNearPayPayment(
                context: context,
                reservation: reservation,
                // onReaderFinished: () {
                //   Future<void>.delayed(const Duration(seconds: 2), () {
                //     if (!flowCompleter.isCompleted) {
                //       flowCompleter.complete(false);
                //     }

                //     if (context.mounted) {
                //       PaymentRetryBottomSheet.show(
                //         context: context,
                //         reservation: reservation,
                //         errorMessage: LocaleKeys.payment_was_not_completed
                //             .tr(),
                //         onSuccess: () {
                //           context.showSuccessSnackBar(
                //             message: LocaleKeys.reservation_confirmed.tr(),
                //           );
                //           widget.onReservationUpdated?.call(reservation);
                //         },
                //       );
                //     }
                //   });
                // },
                onSendTransactionCompleted: (PurchaseResponse result) async {
                  if (!flowCompleter.isCompleted) {
                    flowCompleter.complete(true);
                    // Make sure the payment sheet is closed before showing success
                    await Future<void>.delayed(kTransitionDuration, () {});

                    if (context.mounted) {
                      final Reservation completedReservation = reservation
                          .copyWith(
                            status: ElementStatus.completed,
                            paymentStatus: PaymentStatus.succeeded,
                          );

                      // Payment succeeded: show success sheet
                      CustomBottomSheet.showReservationSuccessSheet(
                        context: context,
                        isEdit: false,
                        appRouter: context.router,
                        appServices: appServices,
                        specialist: state.specialist ?? kNullUser,
                        currency: currency,
                        reservation: completedReservation,
                      );

                      // Reload reservation details
                      await context.read<ReservationDetailsCubit>().init(
                        id: completedReservation.id ?? '',
                      );

                      _markReservationStale();
                      if (context.mounted &&
                          !context.read<ReservationDetailsCubit>().isClosed) {
                        widget.onReservationUpdated?.call(
                          context
                                  .read<ReservationDetailsCubit>()
                                  .state
                                  .reservation ??
                              completedReservation,
                        );
                      } else {
                        widget.onReservationUpdated?.call(completedReservation);
                      }
                    }
                  }
                },
                onSendTransactionFailure: (String message) async {
                  if (!flowCompleter.isCompleted) {
                    // Keep the payment sheet visible. We'll show the retry sheet over it.
                    flowCompleter.complete(false);
                  }

                  // Defer showing the retry sheet so the payment sheet can exit
                  // its loading state cleanly.
                  Future<void>.delayed(kTransitionDuration, () {
                    if (!context.mounted || !sheetContext.mounted) {
                      return;
                    }

                    PaymentRetryBottomSheet.show(
                      context: sheetContext,
                      actionContext: sheetContext,
                      reservation: reservation,
                      errorMessage: message,
                      onSuccess: () async {
                        // Payment succeeded after retry: close the payment sheet
                        // (still open underneath), then proceed with success flow.
                        try {
                          if (sheetContext.mounted) {
                            await Navigator.maybePop(sheetContext);
                          }
                        } catch (_) {}

                        if (!context.mounted) {
                          return;
                        }

                        final Reservation completedReservation = reservation
                            .copyWith(
                              status: ElementStatus.completed,
                              paymentStatus: PaymentStatus.succeeded,
                            );

                        CustomBottomSheet.showReservationSuccessSheet(
                          context: context,
                          isEdit: false,
                          appRouter: context.router,
                          appServices: appServices,
                          specialist: state.specialist ?? kNullUser,
                          currency: currency,
                          reservation: completedReservation,
                        );

                        // Reload reservation details
                        await context.read<ReservationDetailsCubit>().init(
                          id: completedReservation.id ?? '',
                        );

                        _markReservationStale();
                        if (context.mounted &&
                            !context.read<ReservationDetailsCubit>().isClosed) {
                          widget.onReservationUpdated?.call(
                            context
                                    .read<ReservationDetailsCubit>()
                                    .state
                                    .reservation ??
                                completedReservation,
                          );
                        } else {
                          widget.onReservationUpdated?.call(
                            completedReservation,
                          );
                        }
                      },
                    );
                  });
                },
              );
            } else {
              // Normal payment (non-NearPay) - show success and complete
              if (context.mounted) {
                context.showSuccessSnackBar(
                  message: LocaleKeys.reservation_confirmed.tr(),
                );
                _markReservationStale();
                widget.onReservationUpdated?.call(reservation);
              }

              if (!flowCompleter.isCompleted) {
                flowCompleter.complete(true);
              }

              // Close payment sheet will be handled by caller depending on completer
            }
          },
        );

        // Wait for payment flow to complete (NearPay callbacks or immediate)
        final bool flowResult = await flowCompleter.future;
        return flowResult;
      },
    );

    // If user dismissed the sheet without confirming, abort
    if (result == null) {
      enableNearpayNotifier.dispose();
      return;
    }

    enableNearpayNotifier.dispose();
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
  ) => SizedBox(
    width: 280,
    child: CustomListTile(
      selectable: false,
      margin: EdgeInsets.zero,
      elevation: 0,
      leadingHeight: 80,
      trailingMargin: 0,
      imageWidget: CircleAvatar(
        radius: 24,
        backgroundColor: context.appColors.surfaceContainerHigh,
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
          color: context.appColors.onSurfaceTertiary,
          fontWeight: FontWeight.w400,
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final ColorScheme colorScheme = appTheme.colorScheme;
    final String languageCode = context.languageCode;
    final StackRouter appRouter = context.appRouter;

    return Container(
      decoration: linearGradientDecoration(context),
      child: MultiBlocProvider(
        // KEY: Force rebuild when ID changes to reinitialize the cubit
        key: ValueKey<String>(widget.id),
        providers: <BlocProvider<dynamic>>[
          BlocProvider<ReservationDetailsCubit>(
            create: (_) =>
                ReservationDetailsCubit(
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
        child: BlocSelector<UserSettingsCubit, UserSettingsState, Tuple3<String, String, Currency?>>(
          selector: (UserSettingsState state) =>
              Tuple3<String, String, Currency?>(
                state.userPreferences.timeFormat,
                state.userPreferences.dateFormat,
                state.salonSettings?.currency,
              ),
          builder: (BuildContext context, Tuple3<String, String, Currency?> settings) {
            final String timeFormat = settings.value1;
            final String dateFormat = settings.value2;

            final String currency =
                settings.value3?.code ?? settings.value3?.code ?? '';
            return Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: context.isMobile,
                leading: context.isMobile
                    ? NavigationHelper.buildBackButton(context)
                    : null,
                title: Text(LocaleKeys.reservation_details.tr()),
                actions: <Widget>[
                  // Edit button
                  BlocBuilder<ReservationDetailsCubit, ReservationDetailsState>(
                    builder:
                        (BuildContext context, ReservationDetailsState state) {
                          final bool canEdit =
                              state.reservation?.status.isActive == true;
                          if (!canEdit) {
                            return kEmptyWidget;
                          }
                          final bool isLoading = state.requestStatus.isLoading;
                          return Opacity(
                            opacity: isLoading ? 0.5 : 1.0,
                            child: IgnorePointer(
                              ignoring: isLoading,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  // Track edit appointment click
                                  _eventSender?.addEvent(
                                    AnalyticsEvent(
                                      _eventTags.editAppointmentClicked,
                                    ),
                                  );
                                  if (isFunctionActionAccessible()) {
                                    appRouter.push(
                                      NewReservationRoute(
                                        initReservation: state.reservation,
                                        action: ReservationAction.update,
                                        onReservationCreated:
                                            (Reservation reservation) {
                                              context
                                                  .read<
                                                    ReservationDetailsCubit
                                                  >()
                                                  .init(
                                                    id: reservation.id ?? '',
                                                    reservation: reservation,
                                                  );
                                              widget.onReservationUpdated?.call(
                                                reservation,
                                              );
                                            },
                                      ),
                                    );
                                  }
                                },
                                child: RichText(
                                  text: TextSpan(
                                    children: <InlineSpan>[
                                      WidgetSpan(
                                        child: Padding(
                                          padding:
                                              const EdgeInsetsDirectional.only(
                                                end: 8.0,
                                              ),
                                          child: Icon(
                                            Icons.edit_outlined,
                                            color: context
                                                .appColors
                                                .onSurfaceSecondary,
                                          ),
                                        ),
                                      ),
                                      TextSpan(
                                        text: LocaleKeys.edit.tr(),
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: context
                                              .appColors
                                              .onSurfaceSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                  ),
                  kHorizontalSpace,
                ],
              ),
              body: Column(
                children: <Widget>[
                  Expanded(
                    child: BlocBuilder<ReservationDetailsCubit, ReservationDetailsState>(
                      builder: (BuildContext context, ReservationDetailsState state) {
                        // Handle error state
                        if (state.requestStatus == RequestStatus.failure) {
                          return ErrorStateWidget(
                            onRetry: () => context
                                .read<ReservationDetailsCubit>()
                                .init(id: widget.id),
                          );
                        }

                        final Reservation? reservation = state.reservation;
                        final bool isSmartPaid =
                            reservation?.isPaidSmart ?? false;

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

                        final DateTime currentSalonTime =
                            DateTimeUtils.getCurrentTimeInSalonTimezone();

                        // badge variables
                        final Color badgeColor = reservation.badgeColor(
                          referenceTime: currentSalonTime,
                        );
                        final String badgeString = reservation.badgeString(
                          referenceTime: currentSalonTime,
                        );

                        return ListView(
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 110),
                          children: <Widget>[
                            InfoCard(
                              titleBackgroundColor:
                                  context.appColors.infoCardHeader,
                              backgroundColor: context.appColors.surface,
                              bodyPadding: EdgeInsets.zero,
                              title: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      LocaleKeys.reservation_details.tr(),
                                    ),
                                  ),
                                  if (reservation.isByCustomer)
                                    const WebReservationFlag(),
                                ],
                              ),
                              body: Column(
                                children: <Widget>[
                                  // Reservation number
                                  SimpleTableRow(
                                    title: LocaleKeys.reservation_number.tr(),
                                    valueWidget: RichText(
                                      text: TextSpan(
                                        children: <InlineSpan>[
                                          if (isSmartPaid)
                                            WidgetSpan(
                                              alignment:
                                                  PlaceholderAlignment.middle,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsetsDirectional.only(
                                                      end: 8,
                                                    ),
                                                child: CustomTooltip(
                                                  message: LocaleKeys
                                                      .smart_payment_tooltip
                                                      .tr(),
                                                  preferBelow: false,
                                                  showDuration: const Duration(
                                                    seconds: 10,
                                                  ),
                                                  size: 16,
                                                  margin:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                      ),
                                                  icon: const Icon(
                                                    Icons.verified_rounded,
                                                    size: 16,
                                                    color: kPrimaryColor,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          TextSpan(text: '${reservation.id}#'),
                                        ],
                                        style: textTheme.titleMedium?.copyWith(
                                          color: context.appColors.onSurface,
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Salon timezone notice
                                  Container(
                                    color:
                                        context.appColors.surfaceContainerHigh,
                                    alignment: AlignmentDirectional.centerStart,
                                    child: const SalonTimezoneNotice(
                                      padding: EdgeInsets.fromLTRB(8, 14, 8, 0),
                                    ),
                                  ),

                                  // Reservation date and time
                                  SimpleTableRow(
                                    title: LocaleKeys.reservation_date.tr(),
                                    valueWidget: Flexible(
                                      child: Text(
                                        '${reservation.startTime.formatDateWithRelativeInfoForDetails(dateFormat: dateFormat, languageCode: languageCode)} | ${reservation.startTime.formatDateToTime(timeFormat: timeFormat)}',
                                        softWrap: true,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.end,
                                      ),
                                    ),
                                    isDark: true,
                                  ),

                                  // Created at
                                  SimpleTableRow(
                                    title: LocaleKeys.created_at.tr(),
                                    valueWidget: Flexible(
                                      child: Text(
                                        '${reservation.timeCreated.formatDateWithRelativeInfoForDetails(dateFormat: dateFormat, languageCode: languageCode)} | ${reservation.timeCreated.formatDateToTime(timeFormat: timeFormat)}',
                                        softWrap: true,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.end,
                                      ),
                                    ),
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
                                titleBackgroundColor:
                                    context.appColors.infoCardHeader,
                                backgroundColor: context.appColors.surface,
                                bodyPadding: EdgeInsets.zero,
                                title: Text(LocaleKeys.specialist_details.tr()),
                                body: ListTile(
                                  leading: CircleAvatar(
                                    radius: 24,
                                    backgroundColor:
                                        context.appColors.surfaceContainerHigh,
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
                                      color: context.appColors.onSurface,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: RoleChips(
                                      roles: state.specialist!.roles,
                                    ),
                                  ),
                                ),
                              ),
                            kVerticalSpace,

                            // Clint details (if available)
                            if (client != null) ...<Widget>[
                              InfoCard(
                                titleBackgroundColor:
                                    context.appColors.infoCardHeader,
                                backgroundColor: context.appColors.surface,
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
                                          client
                                              .fullPhoneNumber
                                              .formatPhoneNumber,
                                          textDirection: TextDirection.ltr,
                                        ),
                                        isDark: client.name != null,
                                      ),
                                  ],
                                ),
                              ),
                              kVerticalSpace,
                            ],

                            InfoCard(
                              titleBackgroundColor:
                                  context.appColors.infoCardHeader,
                              backgroundColor: context.appColors.surface,
                              bodyPadding: EdgeInsets.zero,
                              title:
                                  GetIt.I
                                      .isRegistered<
                                        ReservationManagementCubit
                                      >()
                                  ? StreamBuilder<ReservationManagementState>(
                                      stream:
                                          GetIt.I<ReservationManagementCubit>()
                                              .stream,
                                      initialData:
                                          GetIt.I<ReservationManagementCubit>()
                                              .state,
                                      builder:
                                          (
                                            BuildContext context,
                                            AsyncSnapshot<
                                              ReservationManagementState
                                            >
                                            snapshot,
                                          ) {
                                            final ReservationManagementState?
                                            managementState = snapshot.data;
                                            if (managementState == null) {
                                              return Row(
                                                children: <Widget>[
                                                  Text(
                                                    LocaleKeys.services.tr(),
                                                  ),
                                                ],
                                              );
                                            }

                                            // Get available services from ReservationManagementCubit
                                            final List<Service>
                                            availableServices =
                                                managementState.allServices;
                                            final List<ServicesPackage>
                                            availableServicesPackages =
                                                managementState
                                                    .allServicesPackages;

                                            // Check for services with price updates
                                            final List<Service>
                                            servicesWithPriceUpdates =
                                                reservation.services.where((
                                                  Service service,
                                                ) {
                                                  try {
                                                    final Service
                                                    availableService =
                                                        availableServices
                                                            .firstWhere(
                                                              (Service s) =>
                                                                  s.id ==
                                                                  service.id,
                                                            );
                                                    return service.price !=
                                                        availableService.price;
                                                  } catch (_) {
                                                    return false;
                                                  }
                                                }).toList();

                                            // Check for packages with price updates
                                            final List<ServicesPackage>
                                            packagesWithPriceUpdates = reservation
                                                .servicesPackage
                                                .where((
                                                  ServicesPackage package,
                                                ) {
                                                  try {
                                                    final ServicesPackage
                                                    availablePackage =
                                                        availableServicesPackages
                                                            .firstWhere(
                                                              (
                                                                ServicesPackage
                                                                p,
                                                              ) =>
                                                                  p.id ==
                                                                  package.id,
                                                            );
                                                    return package.price !=
                                                        availablePackage.price;
                                                  } catch (_) {
                                                    return false;
                                                  }
                                                })
                                                .toList();

                                            final bool
                                            hasServicesWithPriceUpdates =
                                                servicesWithPriceUpdates
                                                    .isNotEmpty;
                                            final bool
                                            hasPackagesWithPriceUpdates =
                                                packagesWithPriceUpdates
                                                    .isNotEmpty;
                                            final bool hasAnyPriceUpdates =
                                                hasServicesWithPriceUpdates ||
                                                hasPackagesWithPriceUpdates;

                                            return Row(
                                              children: <Widget>[
                                                Text(LocaleKeys.services.tr()),
                                                const Spacer(),
                                                if (hasAnyPriceUpdates) ...<
                                                  Widget
                                                >[
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                          vertical: 4,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: context
                                                          .appColors
                                                          .primary
                                                          .withAlpha(25),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            4,
                                                          ),
                                                      border: Border.all(
                                                        color: context
                                                            .appColors
                                                            .primary
                                                            .withAlpha(76),
                                                        width: 1,
                                                      ),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: <Widget>[
                                                        Text(
                                                          LocaleKeys
                                                              .there_are_outdated_prices
                                                              .tr(),
                                                          style: textTheme
                                                              .labelSmall
                                                              ?.copyWith(
                                                                color: context
                                                                    .appColors
                                                                    .primary,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                        ),
                                                        const SizedBox(
                                                          width: 4,
                                                        ),
                                                        CustomTooltip(
                                                          size: 18,
                                                          message: LocaleKeys
                                                              .outdated_price_update_info
                                                              .tr(),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            );
                                          },
                                    )
                                  : Row(
                                      children: <Widget>[
                                        Text(LocaleKeys.services.tr()),
                                      ],
                                    ),
                              body:
                                  reservation.services.isEmpty &&
                                      reservation.servicesPackage.isEmpty
                                  ? Padding(
                                      padding: kScaffoldPadding,
                                      child: Text(
                                        LocaleKeys.there_are_no_services.tr(),
                                        style: textTheme.titleMedium?.copyWith(
                                          color: context
                                              .appColors
                                              .onSurfaceSecondary,
                                        ),
                                      ),
                                    )
                                  : ResponsiveGridList(
                                      listViewBuilderOptions:
                                          kStaticListViewOptionsRGL,
                                      minItemWidth: 240,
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

                            InfoCard(
                              titleBackgroundColor:
                                  context.appColors.infoCardHeader,
                              backgroundColor: context.appColors.surface,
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
                                          color: context
                                              .appColors
                                              .onSurfaceSecondary,
                                        ),
                                      ),
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: () {
                                        // Helper function to determine isDark based on row index
                                        int rowIndex = 0;
                                        bool getIsDark() => rowIndex++ % 2 == 1;

                                        return <Widget>[
                                          // Smart Pay row - shows first if payment has credit
                                          if (reservation
                                              .paymentMethod
                                              .hasCredit)
                                            SimpleTableRow(
                                              title: LocaleKeys
                                                  .paid_via_smart_pay
                                                  .tr(),
                                              valueWidget: Row(
                                                spacing: 6,
                                                mainAxisSize: MainAxisSize.min,
                                                children: <Widget>[
                                                  if (isSmartPaid)
                                                    const Icon(
                                                      Icons.verified_rounded,
                                                      size: 16,
                                                      color: kPrimaryColor,
                                                    ),
                                                  Text(
                                                    isSmartPaid
                                                        ? LocaleKeys.yes.tr()
                                                        : LocaleKeys.no.tr(),
                                                    style: textTheme.titleMedium
                                                        ?.copyWith(
                                                          color: isSmartPaid
                                                              ? context
                                                                    .appColors
                                                                    .primary
                                                              : context
                                                                    .appColors
                                                                    .onSurface,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                              isDark: getIsDark(),
                                            ),

                                          SimpleTableRow(
                                            title: LocaleKeys.payment_method
                                                .tr(),
                                            value: reservation
                                                .paymentMethod
                                                .name
                                                .tr(),
                                            isDark: getIsDark(),
                                          ),

                                          if (isCredit || isCashCredit)
                                            SimpleTableRow(
                                              title: LocaleKeys.credit.tr(),
                                              valueWidget: MoneyText(
                                                currency: currency,
                                                value: reservation
                                                    .totalPriceCredit,
                                              ),
                                              isDark: getIsDark(),
                                            ),
                                          if (isCash || isCashCredit)
                                            SimpleTableRow(
                                              title: LocaleKeys.cash.tr(),
                                              valueWidget: MoneyText(
                                                currency: currency,
                                                value:
                                                    reservation.totalPriceCash,
                                              ),
                                              isDark: getIsDark(),
                                            ),
                                          if (reservation
                                                  .campaignDiscountAmount >
                                              0)
                                            SimpleTableRow(
                                              title: LocaleKeys
                                                  .campaign_discount_amount
                                                  .tr(),
                                              valueWidget: MoneyText(
                                                currency: currency,
                                                value: -reservation
                                                    .campaignDiscountAmount,
                                                valueStyle: textTheme.bodyLarge
                                                    ?.copyWith(
                                                      color:
                                                          colorScheme.tertiary,
                                                    ),
                                              ),
                                              isDark: getIsDark(),
                                            ),
                                          if (reservation.discount >
                                              0) ...<Widget>[
                                            SimpleTableRow(
                                              title: LocaleKeys.actual_price
                                                  .tr(),
                                              valueWidget: MoneyText(
                                                currency: currency,
                                                value: reservation.actualPrice,
                                              ),
                                              isDark: getIsDark(),
                                            ),
                                            SimpleTableRow(
                                              title: LocaleKeys.discount.tr(),
                                              valueWidget: MoneyText(
                                                currency: currency,
                                                value: -reservation.discount,
                                              ),
                                              isDark: getIsDark(),
                                            ),
                                          ],
                                          SimpleTableRow(
                                            title: LocaleKeys.tax.tr(),
                                            valueWidget: Text(
                                              '% ${(reservation.tax * 100)}',
                                              textDirection: TextDirection.ltr,
                                            ),
                                            isDark: getIsDark(),
                                          ),
                                          SimpleTableRow(
                                            title: LocaleKeys.total_amount.tr(),
                                            valueWidget: MoneyText(
                                              currency: currency,
                                              value: reservation.totalPrice,
                                            ),
                                            isDark: getIsDark(),
                                          ),
                                        ];
                                      }(),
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
                    minimum: const EdgeInsets.fromLTRB(14, 8, 14, 18),
                    child: BlocBuilder<ReservationDetailsCubit, ReservationDetailsState>(
                      buildWhen:
                          (
                            ReservationDetailsState previous,
                            ReservationDetailsState current,
                          ) =>
                              previous.reservation != current.reservation ||
                              previous.specialist != current.specialist ||
                              previous.requestStatus != current.requestStatus,
                      builder:
                          (
                            BuildContext context,
                            ReservationDetailsState state,
                          ) {
                            final Reservation? reservation = state.reservation;

                            // Don't show actions if reservation is not loaded yet
                            if (reservation == null) {
                              return const SizedBox.shrink();
                            }

                            return Row(
                              spacing: 14,
                              children: <Widget>[
                                // Cancel button outline
                                // Shows only if the reservation is active, or if
                                // the reservation is completed and the user has
                                // the delete appointment permission.
                                if ((PermissionHelper.canDeleteAppointment &&
                                        reservation.status.isCompleted) ||
                                    reservation.status.isActive)
                                  Expanded(
                                    flex: 2,
                                    child: IndicatorButton(
                                      outlined: true,
                                      isLoading: state.requestStatus.isLoading,
                                      borderColor: context.appColors.error,
                                      onPressed: () {
                                        if (isFunctionActionAccessible()) {
                                          onCancel(context);
                                        }
                                      },
                                      text: LocaleKeys.cancel_reservation.tr(),
                                    ),
                                  ),

                                // Confirm button or Print invoice button
                                if (reservation.status.isCompleted ||
                                    reservation.status.isActive)
                                  Expanded(
                                    flex: 3,
                                    child: reservation.status.isCompleted
                                        ? InvoiceDownloadButton(
                                            reservationId: reservation.id ?? '',
                                            invoiceData: InvoiceData(
                                              salonName:
                                                  appServices.salon?.name ?? '',
                                              salonLogo:
                                                  appServices
                                                      .salon
                                                      ?.imagePath ??
                                                  '',
                                              creatorName:
                                                  state.specialist?.name ??
                                                  widget.createdBy?.name ??
                                                  '',
                                              currency: currency,
                                              reservation: reservation,
                                              user: currentUser,
                                            ),
                                            onPressed: () {
                                              // Track generate invoice click
                                              _eventSender?.addEvent(
                                                AnalyticsEvent(
                                                  _eventTags
                                                      .generateInvoiceClicked,
                                                ),
                                              );
                                            },
                                          )
                                        : (reservation.status.isActive &&
                                              PermissionHelper.hasPermission(
                                                PermissionKey
                                                    .confirmAppointment,
                                              ))
                                        ? IndicatorButton(
                                            text: LocaleKeys.confirm.tr(),
                                            onLoadingText: LocaleKeys.confirming
                                                .tr(),
                                            isLoading:
                                                state.requestStatus.isLoading,
                                            onPressed: () {
                                              if (state
                                                  .requestStatus
                                                  .isLoading) {
                                                return;
                                              }
                                              if (isFunctionActionAccessible()) {
                                                onConfirmReservation(context);
                                              }
                                            },
                                          )
                                        : kEmptyWidget,
                                  ),
                              ],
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

  /// Handles NearPay payment processing with proper state management
  Future<String?> _handleNearPayPayment({
    required BuildContext context,
    required Reservation reservation,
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
              onSendTransactionFailure: (String message) {
                didInvokeFailureCallback = true;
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
              timeout: const Duration(minutes: 3),
            )
            .then((String? result) {
              // Fallback: handle immediate errors returned without callbacks.
              if (result != null &&
                  !didInvokeFailureCallback &&
                  !didInvokeSuccessCallback &&
                  !didInvokeReaderFinishedCallback) {
                _updateRequestStatus(context, RequestStatus.ready);
                onSendTransactionFailure?.call(result);
                if (!resultCompleter.isCompleted) {
                  resultCompleter.complete(result);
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
              _updateRequestStatus(context, RequestStatus.ready);
              if (!resultCompleter.isCompleted) {
                resultCompleter.complete(LocaleKeys.error_happened.tr());
              }
            }),
      );

      return await resultCompleter.future.timeout(
        const Duration(minutes: 3, seconds: 5),
        onTimeout: () {
          _updateRequestStatus(context, RequestStatus.ready);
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

  /// Updates the request status in the cubit state
  void _updateRequestStatus(BuildContext context, RequestStatus status) {
    if (context.mounted) {
      try {
        final ReservationDetailsCubit cubit = context
            .read<ReservationDetailsCubit>();
        // Update the request status using the cubit method
        cubit.updateRequestStatus(status);
      } catch (e) {
        // Silently handle any errors to avoid breaking the payment flow
        logger.w('Failed to update request status: $e');
      }
    }
  }
}
