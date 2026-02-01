import 'dart:async';
import 'dart:io';

import 'package:app_settings/app_settings.dart';
import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_terminal_sdk/models/data/purchase_response.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/extensions/pos_profile_x.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_package_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/helper/salon_setup_helper.dart';
import 'package:salon_template/modules/new_reservation/cubit/new_reservation_cubit.dart';
import 'package:salon_template/modules/new_reservation/widgets/service_list_tile.dart';
import 'package:salon_template/modules/new_reservation/widgets/time_picker_section.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/payment_service.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:salon_template/widgets/custom_auto_complete_text_field/custom_auto_complete_text_field.dart';
import 'package:salon_template/widgets/custom_tooltip.dart';
import 'package:salon_template/widgets/feature_toggle_card.dart';
import 'package:salon_template/widgets/payment_retry_bottom_sheet.dart';
import 'package:salon_template/widgets/salon_timezone_notice.dart';
import 'package:salon_template/widgets/small_specialist_card.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_service.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/device_model.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/indicator_button.dart';
import 'package:sharik_app_core/widgets/info_card.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:super_animations/super_animations.dart';
import 'package:system_settings_2/system_settings_2.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/helper/snack_bar_helper.dart';
import 'package:three_poles_core_app/services/country_preferences_service.dart';
import 'package:three_poles_core_app/widgets/animated_sliding_switcher.dart';
import 'package:three_poles_core_app/widgets/dial_picker.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:url_launcher/url_launcher.dart';

part 'helpers/new_reservation_helpers.dart';
part 'widgets/client_form.dart';
part 'widgets/new_reservation_main_layout.dart';
part 'widgets/pos_readiness_card.dart';
part 'widgets/services_picker_widget.dart';

enum ReservationAction {
  create,
  update,
  confirm;

  bool get isCreate => this == ReservationAction.create;
  bool get isUpdate => this == ReservationAction.update;
  bool get isConfirm => this == ReservationAction.confirm;
}

@RoutePage()
class NewReservationView extends StatefulWidget {
  final String? reservationId;
  final Reservation? initReservation;
  final ReservationAction action;

  /// Initial date/time for new reservation
  final DateTime? initialDateTime;
  final bool? isQuickTimeMode;

  /// On reservation created or updated.
  final void Function(Reservation)? onReservationCreated;

  const NewReservationView({
    super.key,
    this.reservationId,
    this.initReservation,
    this.onReservationCreated,
    this.initialDateTime,
    this.isQuickTimeMode,
    this.action = ReservationAction.create,
  });

  @override
  State<NewReservationView> createState() => _NewReservationViewState();
}

class _NewReservationViewState extends State<NewReservationView>
    with WidgetsBindingObserver {
  late final ReservationAction reservationAction = widget.action;
  late bool isEdit = reservationAction.isUpdate;
  final UserSettingsCubit userSettingsCubit = GetIt.I<UserSettingsCubit>();
  late final TextEditingController dateFieldController = TextEditingController(
    text:
        (widget.initialDateTime ??
                widget.initReservation?.startTime ??
                DateTimeUtils.getCurrentTimeInSalonTimezone())
            .formatDate(
              dateFormat: userSettingsCubit.state.userPreferences.dateFormat,
            ),
  );

  late final TextEditingController clientNameController = TextEditingController(
    text: widget.initReservation?.client?.name,
  );

  late final TextEditingController clientPhoneController =
      TextEditingController(text: widget.initReservation?.client?.phoneNumber);

  final FocusNode clientPhoneFocusNode = FocusNode();

  final AppServices appServices = GetIt.I.get<AppServices>();

  final ApiBaseHelper apiBaseHelper = GetIt.I.get<ApiBaseHelper>();

  late final User user = appServices.user ?? kNullUser;

  final GlobalKey<FormState> clientFormKey = GlobalKey<FormState>();

  // Keys for scrolling to specific sections
  final GlobalKey servicesKey = GlobalKey();
  final GlobalKey specialistKey = GlobalKey();
  final GlobalKey clientKey = GlobalKey();

  // Scroll controller for the main list
  final ItemScrollController itemScrollController = ItemScrollController();
  final ScrollOffsetController scrollOffsetController =
      ScrollOffsetController();
  final ItemPositionsListener itemPositionsListener =
      ItemPositionsListener.create();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    dateFieldController.dispose();
    clientNameController.dispose();
    clientPhoneController.dispose();
    clientPhoneFocusNode.dispose();
    // ItemScrollController doesn't need explicit disposal

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed) {
      final NewReservationCubit? cubit = GetIt.I.getSafe<NewReservationCubit>();
      if (cubit != null && mounted) {
        cubit.checkPosReadiness(askPermission: false);
      }
    }
  }

  bool isFunctionActionAccessible(BuildContext context) =>
      appServices.isFunctionAccessible(
        action: FunctionAction.addReservation,
        showSheet: true,
        context: context,
      );

  // Add this helper to get the event sender and tags
  EventSender? get eventSender =>
      GetIt.I.isRegistered<EventSender>() ? GetIt.I<EventSender>() : null;
  final ShareekEventTags shareekEventTags = ShareekEventTags.instance;

  @override
  Widget build(BuildContext context) {
    const EdgeInsetsGeometry widgetPadding = EdgeInsets.symmetric(
      vertical: 12,
      horizontal: 26,
    );
    final Size size = context.mediaQuery.size;

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            reservationAction.isUpdate
                ? LocaleKeys.editing_reservation.tr()
                : reservationAction.isConfirm
                ? LocaleKeys.confirming_reservation.tr()
                : LocaleKeys.adding_reservation.tr(),
          ),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<NewReservationCubit>(
              create: (BuildContext context) {
                final NewReservationCubit cubit = NewReservationCubit(
                  appServices,
                  userSettingsCubit,
                  PosRepository(apiBaseHelper: apiBaseHelper),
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
                  reservation: widget.initReservation,
                  client: widget.initReservation?.client,
                );
                cubit
                    .insertSalonData(
                      userPreferences:
                          GetIt.I<UserSettingsCubit>().state.userPreferences,
                      currentSpecialistId:
                          PermissionHelper.hasPermission(
                            PermissionKey.createAppointmentForAllUsers,
                          )
                          ? null
                          : user.id,
                    )
                    .then(
                      (Either<String, NewReservationState> value) => value.fold(
                        (String l) => CustomSnackBar.error(context, message: l),
                        (NewReservationState state) {
                          // If the setup is not complete, show the setup required info sheet
                          if (PermissionHelper.hasAnyPermission(<Object?>[
                                PermissionKey.createService,
                                PermissionKey.addTeamMember,
                              ]) &&
                              ((state.availableUsers == null ||
                                      state.availableUsers.isBlank) ||
                                  (state.availableServices?.isEmpty ?? true))) {
                            SalonSetupHelper.showSetupRequiredInfoSheet(
                              context,
                              availableServices: state.availableServices,
                              availableUsers: state.availableUsers,
                            );
                          }

                          if (widget.isQuickTimeMode != null) {
                            cubit.updateTimeMode(
                              widget.isQuickTimeMode ?? true,
                            );
                          }

                          // If the reservation is being edited, set the initial data
                          final Reservation? reservation = state.reservation;
                          if (reservation != null) {
                            // Set client data, if it exists
                            dateFieldController.text = reservation.startTime
                                .formatDate(
                                  dateFormat: userSettingsCubit
                                      .state
                                      .userPreferences
                                      .dateFormat,
                                );
                            if (reservation.client != null) {
                              clientNameController.text =
                                  reservation.client?.name ?? '';
                              clientPhoneController.text =
                                  reservation.client?.phoneNumber ?? '';
                            }
                          } else if (widget.initialDateTime != null) {
                            // Set initial date/time from long-press
                            cubit.updateSelectedDate(widget.initialDateTime!);
                            cubit.updateSelectedTime(widget.initialDateTime!);
                          }
                        },
                      ),
                    );

                // Register in GetIt for later use
                if (GetIt.I.isRegistered<NewReservationCubit>()) {
                  GetIt.I.unregister<NewReservationCubit>();
                }
                GetIt.I.registerSingleton<NewReservationCubit>(cubit);

                return cubit;
              },
            ),
            BlocProvider<UserSettingsCubit>.value(value: userSettingsCubit),
          ],
          child: BlocSelector<UserSettingsCubit, UserSettingsState, Tuple2<String, SalonSettings>>(
            selector: (UserSettingsState state) =>
                Tuple2<String, SalonSettings>(
                  state.userPreferences.dateFormat,
                  state.salonSettings ?? const SalonSettings(),
                ),
            builder: (BuildContext context, Tuple2<String, SalonSettings> settings) {
              final String dateFormat = settings.value1;
              final SalonSettings salonSettings = settings.value2;
              final String currency = salonSettings.currency.code;

              return BlocBuilder<NewReservationCubit, NewReservationState>(
                buildWhen:
                    (
                      NewReservationState previous,
                      NewReservationState current,
                    ) => previous.moduleStatus != current.moduleStatus,
                builder:
                    (
                      BuildContext cubitContext,
                      NewReservationState state,
                    ) => Skeletonizer(
                      enabled: state.moduleStatus.isLoading,
                      child: NewReservationMainLayout(
                        reservationAction: reservationAction,
                        dateFormat: dateFormat,
                        isFunctionActionAccessible: isFunctionActionAccessible,
                        isTablet: ResponsiveBreakpoints.of(
                          cubitContext,
                        ).largerOrEqualTo(TABLET),
                        state: state,
                        user: user,
                        currency: currency,
                        salonSettings: salonSettings,
                        widgetPadding: widgetPadding,
                        size: size,
                        dateFieldController: dateFieldController,
                        clientNameController: clientNameController,
                        clientPhoneController: clientPhoneController,
                        clientPhoneFocusNode: clientPhoneFocusNode,
                        clientFormKey: clientFormKey,
                        itemScrollController: itemScrollController,
                        scrollOffsetController: scrollOffsetController,
                        itemPositionsListener: itemPositionsListener,
                        servicesKey: servicesKey,
                        specialistKey: specialistKey,
                        clientKey: clientKey,
                        pickServices:
                            ({
                              required BuildContext context,
                              required String currency,
                              required NewReservationState state,
                            }) => NewReservationHelpers.pickServices(
                              context: context,
                              state: state,
                              currency: currency,
                              clientNameController: clientNameController,
                              clientPhoneController: clientPhoneController,
                            ),
                        onConfirmReservation:
                            (
                              BuildContext ctx,
                              SalonSettings salonSettings, {
                              bool isRetrying = false,
                            }) {
                              // Track clicking the save/confirm button
                              if (reservationAction.isUpdate) {
                                final NewReservationState state = context
                                    .read<NewReservationCubit>()
                                    .state;
                                final Reservation? r = state.reservation;
                                final User? specialist = state.availableUsers
                                    ?.firstWhereOrNull(
                                      (User u) => u.id == r?.specialistId,
                                    );
                                final User? createdBy = state.availableUsers
                                    ?.firstWhereOrNull(
                                      (User u) => u.id == r?.createdBy,
                                    );
                                final String dayName = r != null
                                    ? DateFormat(
                                        'EEEE',
                                        'en_US',
                                      ).format(state.selectedTime)
                                    : '';
                                GetIt.I<EventSender>().addEvent(
                                  AnalyticsEvent(
                                    ShareekEventTags.instance.saveClicked,
                                    properties: <String, dynamic>{
                                      'id':
                                          int.tryParse(r?.id ?? '') ??
                                          (r?.id ?? ''),
                                      'number':
                                          int.tryParse(r?.id ?? '') ??
                                          (r?.id ?? ''),
                                      'create_date': r != null
                                          ? DateFormat(
                                              'yyyy-MM-dd',
                                            ).format(state.selectedTime)
                                          : '',
                                      'date': DateFormat(
                                        'yyyy-MM-dd',
                                      ).format(state.selectedTime),
                                      'time': DateFormat(
                                        'HH:mm',
                                      ).format(state.selectedTime),
                                      'day_name': dayName,
                                      'status': r?.status.name ?? '',
                                      'amount':
                                          (state.selectedServices.fold<double>(
                                                    0,
                                                    (double sum, Service s) =>
                                                        sum + s.price,
                                                  ) +
                                                  state.selectedServicesPackages
                                                      .fold<double>(
                                                        0,
                                                        (
                                                          double sum,
                                                          ServicesPackage p,
                                                        ) => sum + p.price,
                                                      ))
                                              .toString(),
                                      'specialist_name': specialist?.name ?? '',
                                      'created_by': createdBy?.name ?? '',
                                      'services': state.selectedServices
                                          .map((Service s) => s.name)
                                          .toList(),
                                      'customer_name': state.client?.name ?? '',
                                      'customer_phone':
                                          state.client?.phoneNumber ?? '',
                                      'customer_country_code':
                                          state.client?.dialCode ?? '',
                                      'payment_method':
                                          r?.paymentMethod.name ?? '',
                                    },
                                  ),
                                );
                              }
                              return NewReservationHelpers.onConfirmReservation(
                                context: ctx,
                                salonSettings: salonSettings,
                                isEdit: reservationAction.isUpdate,
                                isConfirm: reservationAction.isConfirm,
                                appServices: appServices,
                                clientNameController: clientNameController,
                                clientPhoneController: clientPhoneController,
                                clientPhoneFocusNode: clientPhoneFocusNode,
                                clientFormKey: clientFormKey,
                                dateFieldController: dateFieldController,
                                defaultPaymentMethod: userSettingsCubit
                                    .state
                                    .userPreferences
                                    .defaultPaymentMethod,
                                isRetrying: isRetrying,
                                itemScrollController: itemScrollController,
                                servicesKey: servicesKey,
                                specialistKey: specialistKey,
                                clientKey: clientKey,
                                handleCreatedReservation:
                                    (Reservation createdReservation) => widget
                                        .onReservationCreated
                                        ?.call(createdReservation),
                                handleConfirmedReservation:
                                    ({
                                      required BuildContext context,
                                      required StackRouter appRouter,
                                      required User specialist,
                                      required String currency,
                                      required Reservation reservation,
                                      Function(Reservation)?
                                      onReservationCreated,
                                    }) => NewReservationHelpers.handleConfirmedReservation(
                                      context: cubitContext,
                                      cubit: cubitContext
                                          .read<NewReservationCubit>(),
                                      appRouter: appRouter,
                                      specialist: specialist,
                                      currency: currency,
                                      reservation: reservation,
                                      isEdit: reservationAction.isUpdate,
                                      onReservationCreated:
                                          (Reservation reservation) async {
                                            if (reservation.paymentStatus !=
                                                    null &&
                                                reservation.paymentStatus !=
                                                    PaymentStatus.unknown) {
                                              logger.i(
                                                'Waiting for order confirmation... ${reservation.paymentStatus}, ID: ${reservation.id}',
                                              );
                                              // Wait for confirm order in the database
                                              await Future.delayed(
                                                const Duration(seconds: 2),
                                              );
                                            }
                                            widget.onReservationCreated?.call(
                                              reservation,
                                            );
                                            isEdit = false;
                                          },
                                      appServices: appServices,
                                      clientNameController:
                                          clientNameController,
                                      clientPhoneController:
                                          clientPhoneController,
                                      clientPhoneFocusNode:
                                          clientPhoneFocusNode,
                                      clientFormKey: clientFormKey,
                                    ),
                              );
                            },
                      ),
                    ),
              );
            },
          ),
        ),
      ),
    );
  }
}
