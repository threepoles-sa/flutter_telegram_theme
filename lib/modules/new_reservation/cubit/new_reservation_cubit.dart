import 'dart:async';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/core/refresh/stale_key.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:salon_template/helper/dev_mode_helper.dart';
import 'package:salon_template/helper/nearpay_helper.dart';
import 'package:salon_template/helper/phone_field_helper.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/device_model.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/pos_profile.dart';
import 'package:sharik_app_core/data/models/referenceable_order_item.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/cubit_x.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';

part 'new_reservation_state.dart';

class NewReservationCubit extends Cubit<NewReservationState> {
  bool isNearpayReady = false;
  NearpayHelper? nearpayHelper;
  final PosRepository _posRepository;
  final ReservationRepository _reservationRepository;
  final ServicesRepository _servicesRepository;
  final UserRepository _userRepository;
  final String? reservationId;
  final bool isConfirmFlow;
  final AppServices _appServices;
  final UserSettingsCubit _userSettingsCubit;
  Timer? _timer;
  Timer? _clientSearchTimer;

  final Duration clientSearchDebounceDuration = const Duration(
    milliseconds: 800,
  );

  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  final ShareekEventTags _eventTags = ShareekEventTags.instance;

  NewReservationCubit(
    this._appServices,
    this._userSettingsCubit,
    this._posRepository,
    this._reservationRepository,
    this._servicesRepository,
    this._userRepository, {
    this.reservationId,
    this.isConfirmFlow = false,
    Reservation? reservation,
    Client? client,
    List<Service>? availableServices,
    List<ServicesPackage>? availableServicesPackages,
    List<User>? availableUsers,
  }) : super(
         NewReservationState(
           reservation: reservation,
           cashierMode: reservation == null
               ? _userSettingsCubit.state.userPreferences.isCashierModeEnabled
               : false,
           moduleStatus: RequestStatus.loading,
           selectedTime:
               reservation?.startTime ??
               DateTimeUtils.getCurrentTimeInSalonTimezone(),
           selectedSpecialistId: reservation?.specialistId,
           selectedServices: reservation?.services ?? <Service>[],
           selectedServicesPackages:
               reservation?.servicesPackage ?? <ServicesPackage>[],
           client: client,
           isDone: reservation?.startTime.isPast ?? true,
           availableServices: availableServices,
           availableServicesPackages: availableServicesPackages,
           availableUsers: availableUsers,
           selectedCountry:
               CountryParser.tryParsePhoneCode(client?.dialCode ?? '') ??
               CountryHelper.getInitialPhoneCountry(),
           originalReservation: reservation,
           originalSelectedTime: reservation?.startTime,
           originalSpecialistId: reservation?.specialistId,
           originalSelectedServices: reservation?.services,
           originalSelectedServicesPackages: reservation?.servicesPackage,
           originalClient: client,
           originalIsDone: reservation?.startTime.isPast,
           foundedServices: availableServices ?? <Service>[],
           foundedServicesPackages:
               availableServicesPackages ?? <ServicesPackage>[],
           servicesPageIndex: 0, // <-- Add this line
         ),
       ) {
    // Initialize the timer if cashier mode is enabled
    if (reservation == null &&
        _userSettingsCubit.state.userPreferences.isCashierModeEnabled) {
      startSelectedTimeTimer();
    }

    initNearPay();

    // After attempting initialization, check POS readiness
    checkPosReadiness(askPermission: false).then((_) => _trackScreenView());
  }

  Future<void> initNearPay() async {
    // Try to get a registered helper first
    final NearpayHelper? registered = GetIt.I.getSafe<NearpayHelper>();
    if (registered != null) {
      nearpayHelper = registered;
      isNearpayReady = registered.isNearpayInitialized;
    } else {
      // Need POS profile to initialize NearPay
      try {
        final Either<ApiException, PosProfile> posResult =
            await getPosProfile();

        posResult.fold(
          (ApiException err) {
            logger.w(
              'Unable to fetch POS profile for NearPay init: ${err.message}',
            );
            nearpayHelper = null;
            isNearpayReady = false;
          },
          (PosProfile posProfile) async {
            // initNearPay now returns Either<String, NearpayHelper?>
            final Either<String, NearpayHelper?> result =
                await NearpayHelperImpl().initNearPay(
                  posProfile: posProfile,
                  onLocationPermissionGranted: () =>
                      emit(state.copyWith(isLocationPermissionGranted: true)),
                  onLocationPermissionDenied: () =>
                      emit(state.copyWith(isLocationPermissionGranted: false)),
                  onPhonePermissionGranted: () =>
                      emit(state.copyWith(isPhonePermissionGranted: true)),
                  onPhonePermissionDenied: () =>
                      emit(state.copyWith(isPhonePermissionGranted: false)),
                );

            result.fold(
              (String error) {
                logger.w('NearPay initialization failed: $error');
                nearpayHelper = null;
                isNearpayReady = false;
              },
              (NearpayHelper? helper) {
                nearpayHelper = helper;
                isNearpayReady = helper?.isNearpayInitialized ?? false;
              },
            );
          },
        );
      } catch (e, s) {
        logger.w(
          'Error while initializing NearPay: $e',
          error: e,
          stackTrace: s,
        );
        nearpayHelper = null;
        isNearpayReady = false;
      }
    }
  }

  /// Check POS readiness including NFC, permissions, and device support.
  /// Returns `null` when successful, or an error message when something failed.
  Future<String?> checkPosReadiness({
    bool askPermission = true,
    VoidCallback? onPermissionDenied,
  }) async {
    try {
      logger.i('Checking POS readiness...');

      // mark as loading
      emit(state.copyWith(posReadinessStatus: RequestStatus.loading));
      // initNearPay();

      bool? hasNfc;
      bool? hasPermissions;
      bool? isDeviceActivated;
      bool isDeveloperModeEnabled = false;
      PosProfile? posProfile;
      String? errorMessage;

      // Check developer mode (Android only)
      if (Platform.isAndroid) {
        try {
          isDeveloperModeEnabled = await DevModeHelper.isDeveloperModeEnabled();
        } catch (e) {
          logger.w('Failed to check developer mode: $e');
        }
      }

      // Check NFC availability
      hasNfc =
          await (nearpayHelper?.isNfcEnabled() ??
              NearpayHelperImpl().isNfcEnabled());

      hasPermissions = askPermission
          ? await _checkNecessaryPermissions(
              onPermissionDenied: onPermissionDenied,
              context: 'POS readiness check',
            )
          : (nearpayHelper?.isPhonePermissionGranted == true &&
                nearpayHelper?.isLocationPermissionGranted == true);

      // Concurrently get profile and check device activation; capture any ApiException messages
      await Future.wait(<Future<void>>[
        // Get POS profile
        getPosProfile().then(
          (Either<ApiException, PosProfile> value) => value.fold(
            (ApiException error) => errorMessage ??= error.message,
            (PosProfile profile) => posProfile = profile,
          ),
        ),

        // Check if the current device is a POS
        isCurrentPosActivated().then(
          (Either<String, bool> value) => value.fold(
            (String error) => errorMessage ??= error,
            (bool isPos) => isDeviceActivated = isPos,
          ),
        ),
      ]);

      if (hasNfc &&
          hasPermissions &&
          isDeviceActivated == true &&
          posProfile != null) {
        // Ensure NearPay initialized with the POS profile
        try {
          await NearpayHelperImpl()
              .initNearPay(
                posProfile: posProfile!,
                onLocationPermissionGranted: () =>
                    emit(state.copyWith(isLocationPermissionGranted: true)),
                onLocationPermissionDenied: () =>
                    emit(state.copyWith(isLocationPermissionGranted: false)),
                onPhonePermissionGranted: () =>
                    emit(state.copyWith(isPhonePermissionGranted: true)),
                onPhonePermissionDenied: () =>
                    emit(state.copyWith(isPhonePermissionGranted: false)),
              )
              .then(
                (Either<String, NearpayHelper?> value) => value.fold(
                  (String error) {
                    logger.e('Failed to initialize NearPay: $error');
                    nearpayHelper = null;
                    isNearpayReady = false;
                  },
                  (NearpayHelper? helper) {
                    nearpayHelper = helper;
                    isNearpayReady = helper?.isNearpayInitialized ?? false;
                  },
                ),
              );
        } catch (e, s) {
          logger.e(
            'Failed to initialize NearPay in readiness check: $e',
            error: e,
            stackTrace: s,
          );
        }
      }

      // Update state with POS readiness information
      emit(
        state.copyWith(
          hasNfc: hasNfc,
          isDeviceActivated: isDeviceActivated,
          isDeveloperModeEnabled: isDeveloperModeEnabled,
          posProfile: posProfile,
          isLocationPermissionGranted: hasPermissions == true
              ? true
              : state.isLocationPermissionGranted,
          isPhonePermissionGranted: hasPermissions == true
              ? true
              : state.isPhonePermissionGranted,
          posReadinessStatus: errorMessage == null
              ? RequestStatus.success
              : RequestStatus.failure,
        ),
      );

      logger.i(
        'POS readiness check complete - NFC: $hasNfc, Permissions: $hasPermissions, DeviceSupported: $isDeviceActivated, PosProfile: $posProfile',
      );

      return errorMessage;
    } catch (e, s) {
      logger.e('Error checking POS readiness', error: e, stackTrace: s);
      // set failure
      safeEmit(state.copyWith(posReadinessStatus: RequestStatus.failure));
      return LocaleKeys.error_happened.tr();
    }
  }

  /// Helper method to call hasNecessaryPermissions with consistent callbacks
  ///
  /// This centralizes the permission handling logic and ensures consistent
  /// state updates across all permission checks in the cubit.
  ///
  /// [onPermissionDenied] - Callback when any permission is denied
  /// [context] - Context description for logging purposes
  ///
  /// Returns true if all necessary permissions are granted, false otherwise
  Future<bool> _checkNecessaryPermissions({
    VoidCallback? onPermissionDenied,
    String? context,
  }) async {
    try {
      return await (nearpayHelper ?? NearpayHelperImpl())
          .hasNecessaryPermissions(
            onPermissionDenied: () {
              if (context != null) {
                logger.w('Permissions denied during $context');
              }
              onPermissionDenied?.call();
            },
            onLocationPermissionGranted: () =>
                emit(state.copyWith(isLocationPermissionGranted: true)),
            onLocationPermissionDenied: () =>
                emit(state.copyWith(isLocationPermissionGranted: false)),
            onPhonePermissionGranted: () =>
                emit(state.copyWith(isPhonePermissionGranted: true)),
            onPhonePermissionDenied: () =>
                emit(state.copyWith(isPhonePermissionGranted: false)),
          );
    } catch (e) {
      logger.e('Error checking necessary permissions: $e');
      return false;
    }
  }

  Future<bool> hasPosPermissions({VoidCallback? onPermissionDenied}) async {
    try {
      final bool hasPermissions = await _checkNecessaryPermissions(
        onPermissionDenied: onPermissionDenied,
        context: 'POS permissions check',
      );
      return hasPermissions;
    } catch (e) {
      return false;
    }
  }

  void startSelectedTimeTimer() {
    _timer?.cancel();

    // Calculate the duration until the next minute starts
    final DateTime now = DateTimeUtils.getCurrentTimeInSalonTimezone();
    final int msUntilNextMinute = (60 - now.second) * 1000 - now.millisecond;

    // Start a one-shot timer to align with the next minute
    Timer(Duration(milliseconds: msUntilNextMinute), () {
      // Update immediately at the next minute
      if (state.cashierMode &&
          !state.hasSelectedData &&
          state.isSelectedTimeAuto) {
        final DateTime syncNow = DateTimeUtils.getCurrentTimeInSalonTimezone();
        safeEmit(
          state.copyWith(
            selectedTime: DateTime(
              syncNow.year,
              syncNow.month,
              syncNow.day,
              syncNow.hour,
              syncNow.minute,
            ),
            isSelectedTimeAuto: true,
          ),
        );
      }
      // Now start periodic timer every minute, always at the start of the minute
      _timer = Timer.periodic(const Duration(minutes: 1), (_) {
        if (state.cashierMode &&
            !state.hasSelectedData &&
            state.isSelectedTimeAuto) {
          final DateTime syncNow =
              DateTimeUtils.getCurrentTimeInSalonTimezone();
          safeEmit(
            state.copyWith(
              selectedTime: DateTime(
                syncNow.year,
                syncNow.month,
                syncNow.day,
                syncNow.hour,
                syncNow.minute,
              ),
              isSelectedTimeAuto: true,
            ),
          );
        }
      });
    });
  }

  /// Update services and packages and specialists
  ///
  /// params:
  /// - [currentSpecialistId] the current specialist id. If it's null, then it will get all the specialists,
  /// otherwise, it will set the current specialist id as a selected specialist.
  Future<Either<String, NewReservationState>> insertSalonData({
    required UserPreferences userPreferences,
    String? currentSpecialistId,
    VoidCallback? onPermissionDenied,
  }) async {
    /// Check if NearPay should be initialized
    /// If NearPay is not initialized, we need to initialize it.
    ///
    final bool shouldInitNearPay =
        (nearpayHelper?.isNearpayInitialized ?? false) == false;
    final List<Service> services = <Service>[];
    final List<ServicesPackage> servicesPackages = <ServicesPackage>[];
    final List<User> specialists = <User>[];
    Reservation? fetchedReservation;
    PosProfile? posProfile;

    // Retrieve all the services, packages and specialists
    await Future.wait(<Future<void>>[
      _servicesRepository
          .getAllServices(onlyActive: true, userPreferences: userPreferences)
          .then(
            (Either<ApiException, List<Service>> value) => value.fold(
              (ApiException l) => logger.e('Get services error: ${l.message}'),
              (List<Service> r) => services.addAll(r),
            ),
          ),
      _servicesRepository
          .getAllServicesPackages(
            userPreferences: userPreferences,
            onlyActive: true,
          )
          .then(
            (Either<ApiException, List<ServicesPackage>> value) => value.fold(
              (ApiException l) =>
                  logger.e('Get services packages error: ${l.message}'),
              (List<ServicesPackage> r) => servicesPackages.addAll(r),
            ),
          ),

      getPosProfile().then(
        (Either<ApiException, PosProfile> value) => value.fold(
          (ApiException l) => logger.e('Get POS profile error: ${l.message}'),
          (PosProfile r) => posProfile = r,
        ),
      ),

      // Initialize NearPay if needed
      if (shouldInitNearPay && nearpayHelper != null)
        _checkNecessaryPermissions(
          onPermissionDenied: onPermissionDenied,
          context: 'NearPay initialization',
        ).then((bool value) => initNearPay()),

      // Retrieve all the specialists
      if (currentSpecialistId == null)
        _userRepository
            .getFilteredUsers(
              statuses: <String>[ElementStatus.active.name],
              excludeOwnerUser: true,
              roles: <String>[UserRole.specialist.value],
            )
            .then(
              (Either<ApiException, List<User>> value) => value.fold(
                (ApiException l) => logger.e('Get users error: ${l.message}'),
                (List<User> r) => specialists.addAll(r),
              ),
            ),
    ]);

    // Check POS readiness after data is loaded
    if (posProfile != null) {
      await checkPosReadiness();
    }

    if (reservationId != null) {
      await Future.wait(<Future<void>>[
        _reservationRepository
            .getReservation(reservationId ?? '')
            .then(
              (Either<ApiException, Reservation> value) => value.fold(
                (ApiException l) =>
                    logger.e('Get reservation error: ${l.message}'),
                (Reservation r) => fetchedReservation = r,
              ),
            ),
      ]);
    }

    final List<Service> selectedServicesForEdit =
        reservationId != null && fetchedReservation != null
        ? services.getServicesByOrderItems(
            fetchedReservation?.orderItems ?? <ReferenceableOrderItem>[],
            fallbackServices: fetchedReservation?.services ?? const <Service>[],
          )
        : <Service>[];

    final List<ServicesPackage> selectedPackagesForEdit =
        reservationId != null && fetchedReservation != null
        ? servicesPackages.getServicesPackagesByOrderItems(
            fetchedReservation?.orderItems ?? <ReferenceableOrderItem>[],
            fallbackPackages:
                fetchedReservation?.servicesPackage ??
                const <ServicesPackage>[],
          )
        : <ServicesPackage>[];

    final List<Service> mergedAvailableServices = List<Service>.from(services);
    for (final Service selectedService in selectedServicesForEdit) {
      if (!mergedAvailableServices.any(
        (Service s) => s.id == selectedService.id,
      )) {
        mergedAvailableServices.add(selectedService);
      }
    }

    final List<ServicesPackage> mergedAvailablePackages =
        List<ServicesPackage>.from(servicesPackages);
    for (final ServicesPackage selectedPackage in selectedPackagesForEdit) {
      if (!mergedAvailablePackages.any(
        (ServicesPackage p) => p.id == selectedPackage.id,
      )) {
        mergedAvailablePackages.add(selectedPackage);
      }
    }

    // Update data on reservation management cubit
    final ReservationManagementCubit? reservationManagementCubit =
        GetIt.I.isRegistered<ReservationManagementCubit>()
        ? GetIt.I<ReservationManagementCubit>()
        : null;
    if (reservationManagementCubit != null) {
      if (servicesPackages.isNotEmpty) {
        reservationManagementCubit.setServicesPackages(servicesPackages);
      }

      if (services.isNotEmpty) {
        reservationManagementCubit.setServices(services);
      }

      if (specialists.isNotEmpty) {
        reservationManagementCubit.setSpecialists(specialists);
      }
    }

    if (!isClosed) {
      emit(
        reservationId != null && fetchedReservation != null
            ? state.copyWith(
                moduleStatus: RequestStatus.ready,
                availableServices: mergedAvailableServices,
                availableServicesPackages: mergedAvailablePackages,
                availableUsers: specialists,
                reservation: fetchedReservation,
                selectedTime: fetchedReservation?.startTime,
                selectedSpecialistId: fetchedReservation?.specialistId,
                selectedServices: selectedServicesForEdit,
                selectedServicesPackages: selectedPackagesForEdit,
                client: fetchedReservation?.client,
                isDone: fetchedReservation?.startTime.isPast,
                foundedServices: state.searchQuery.isEmpty
                    ? mergedAvailableServices
                    : mergedAvailableServices.search(state.searchQuery),
                foundedServicesPackages: state.searchQuery.isEmpty
                    ? mergedAvailablePackages
                    : mergedAvailablePackages.search(state.searchQuery),
                posProfile: posProfile,
              )
            : state.copyWith(
                moduleStatus: RequestStatus.ready,
                availableServices: services,
                availableServicesPackages: servicesPackages,
                availableUsers: specialists,
                foundedServices: state.searchQuery.isEmpty
                    ? services
                    : services.search(state.searchQuery),
                foundedServicesPackages: state.searchQuery.isEmpty
                    ? servicesPackages
                    : servicesPackages.search(state.searchQuery),
                selectedSpecialistId:
                    currentSpecialistId ??
                    (specialists.length == 1 ? specialists.first.id : null),
                posProfile: posProfile,
              ),
      );
    }
    return Right<String, NewReservationState>(state);
  }

  void updateReservationStatus(bool isDone) =>
      validateForm(state.copyWith(isDone: isDone));

  void updateTimeMode(bool isQuickTimeMode) =>
      validateForm(state.copyWith(isQuickTimeMode: isQuickTimeMode));

  /// Update selected time with the given [time].
  void updateSelectedTime(DateTime time) {
    final DateTime newTime = state.selectedTime.copyWith(
      hour: time.hour,
      minute: time.minute,
    );
    validateForm(
      state.copyWith(
        selectedTime: newTime,
        isDone: newTime.isPast,
        isSelectedTimeAuto: false,
      ),
    );
  }

  /// Update selected date with the given [date].
  void updateSelectedDate(DateTime date) {
    final DateTime newDateTime = state.selectedTime.copyWith(
      year: date.year,
      month: date.month,
      day: date.day,
    );
    validateForm(
      state.copyWith(selectedTime: newDateTime, isDone: newDateTime.isPast),
    );
  }

  /// Update selected services with the given [services].
  void updateSelectedServices(List<Service> services) =>
      validateForm(state.copyWith(selectedServices: services));

  /// Update selected service packages with the given [servicesPackages].
  void updateSelectedServicesPackages(List<ServicesPackage> servicesPackages) =>
      validateForm(state.copyWith(selectedServicesPackages: servicesPackages));

  /// Update selected services
  void onSelectService(Service service) {
    final List<Service> selectedServices = List<Service>.from(
      state.selectedServices,
    );

    // Toggle the service selection
    // If the service is already selected, remove it; otherwise, add it
    selectedServices.any((Service s) => s.id == service.id)
        ? selectedServices.removeWhere((Service s) => s.id == service.id)
        : selectedServices.add(service);

    validateForm(state.copyWith(selectedServices: selectedServices));
  }

  void addService(Service service) {
    final List<Service> availableServices = List<Service>.from(
      state.availableServices ?? const <Service>[],
    );

    // Check if the service already exists in the available services
    if (availableServices.any((Service s) => s.id == service.id)) {
      // If it exists, do not add it again

      return;
    }

    // If it does not exist, add the service to the available services
    availableServices.add(service);

    emit(
      state.copyWith(
        availableServices: availableServices,
        // Update founded services to include the newly added service
        foundedServices: availableServices.search(state.searchQuery),
      ),
    );
  }

  void addSpecialist(User specialist) {
    final List<User> availableUsers = List<User>.from(
      state.availableUsers ?? const <User>[],
    );

    // Check if the specialist already exists in the available users
    if (availableUsers.any((User u) => u.id == specialist.id)) {
      // If it exists, do not add it again
      return;
    }

    // If it does not exist, add the specialist to the available users
    availableUsers.add(specialist);

    emit(state.copyWith(availableUsers: availableUsers));
  }

  /// Update selected services packages
  void onSelectServicesPackage(ServicesPackage servicesPackage) {
    final List<ServicesPackage> selectedServicesPackages =
        List<ServicesPackage>.from(state.selectedServicesPackages);

    selectedServicesPackages.any(
          (ServicesPackage p) => p.id == servicesPackage.id,
        )
        ? selectedServicesPackages.removeWhere(
            (ServicesPackage p) => p.id == servicesPackage.id,
          )
        : selectedServicesPackages.add(servicesPackage);

    validateForm(
      state.copyWith(selectedServicesPackages: selectedServicesPackages),
    );
  }

  /// Update selected specialist with the given [specialistId].
  void onSelectSpecialist(String specialistId) =>
      validateForm(state.copyWith(selectedSpecialistId: specialistId));

  bool _hasAnyClientInput(NewReservationState s) {
    final String name = s.client?.name?.trim() ?? '';
    final String phone = s.client?.phoneNumber?.trim() ?? '';
    return name.isNotEmpty || phone.isNotEmpty;
  }

  bool _isClientValid(NewReservationState s) {
    if (!_hasAnyClientInput(s)) {
      return true;
    }
    final String phone = s.client?.phoneNumber?.trim() ?? '';
    if (phone.isEmpty) {
      return false;
    }
    if (phone.length < 9) {
      return false;
    }
    return true;
  }

  void setClientName(String? name) {
    if (name != null) {
      final Client client =
          state.client?.copyWith(
            dialCode: state.selectedCountry.phoneCode,
            name: name,
          ) ??
          Client(dialCode: state.selectedCountry.phoneCode, name: name);

      validateForm(state.copyWith(client: client));
    }
  }

  void setClientPhoneNumber(String? phoneNumber) {
    if (phoneNumber != null) {
      final String digits = PhoneFieldHelper.digitsOnly(
        phoneNumber,
        state.selectedCountry.countryCode,
      );
      final Client client =
          state.client?.copyWith(
            dialCode: state.selectedCountry.phoneCode,
            phoneNumber: digits,
          ) ??
          Client(
            phoneNumber: digits,
            dialCode: state.selectedCountry.phoneCode,
          );
      validateForm(state.copyWith(client: client));
    }
  }

  void setClient(Client? client) {
    if (client != null) {
      validateForm(state.copyWith(client: client));
    }
  }

  void setClientDialCode(Country? country) {
    if (country != null) {
      final Client client =
          state.client?.copyWith(dialCode: country.phoneCode) ??
          Client(dialCode: country.phoneCode);
      validateForm(state.copyWith(selectedCountry: country, client: client));
    }
  }

  /// Search clients by name with debouncing
  void searchClientsByName(String name) {
    _clientSearchTimer?.cancel();

    // Update client name in state
    final Client client =
        state.client?.copyWith(
          dialCode: state.selectedCountry.phoneCode,
          name: name,
        ) ??
        Client(dialCode: state.selectedCountry.phoneCode, name: name);

    if (name.trim().isEmpty) {
      // Clear results if search is empty
      validateForm(
        state.copyWith(
          client: client,
          clients: <Client>[],
          isSearchingClients: false,
        ),
      );
      return;
    }

    // Show loading indicator immediately
    validateForm(state.copyWith(client: client, isSearchingClients: true));

    _clientSearchTimer = Timer(clientSearchDebounceDuration, () {
      _performClientSearch(name: name);
    });
  }

  /// Search clients by phone number with debouncing
  void searchClientsByPhone(String phoneNumber) {
    _clientSearchTimer?.cancel();

    final String digits = PhoneFieldHelper.digitsOnly(
      phoneNumber,
      state.selectedCountry.countryCode,
    );

    // Update client phone number in state
    final Client client =
        state.client?.copyWith(
          dialCode: state.selectedCountry.phoneCode,
          phoneNumber: digits,
        ) ??
        Client(phoneNumber: digits, dialCode: state.selectedCountry.phoneCode);

    if (digits.isEmpty) {
      // Clear results if search is empty
      validateForm(
        state.copyWith(
          client: client,
          clients: <Client>[],
          isSearchingClients: false,
        ),
      );
      return;
    }

    // Show loading indicator immediately
    validateForm(state.copyWith(client: client, isSearchingClients: true));

    _clientSearchTimer = Timer(clientSearchDebounceDuration, () {
      _performClientSearch(phoneNumber: digits);
    });
  }

  /// Perform the actual client search via repository
  Future<void> _performClientSearch({String? name, String? phoneNumber}) async {
    try {
      final Either<ApiException, QueryList<Client>> result =
          await _reservationRepository.getClients(
            name: name,
            phoneNumber: phoneNumber,
          );

      result.fold(
        (ApiException error) {
          logger.e('Failed to search clients', error: error);
          // Keep existing clients on error but stop loading
          if (!isClosed) {
            emit(state.copyWith(isSearchingClients: false));
          }
        },
        (QueryList<Client> clients) {
          if (!isClosed) {
            emit(
              state.copyWith(clients: clients.data, isSearchingClients: false),
            );
          }
        },
      );
    } catch (e, s) {
      logger.e('Error searching clients', error: e, stackTrace: s);
      if (!isClosed) {
        emit(state.copyWith(isSearchingClients: false));
      }
    }
  }

  void updateRequestStatus(RequestStatus status) {
    final RequestStatus? currentStatus = !status.isLoading ? status : null;
    safeEmit(
      state.copyWith(
        requestStatus: status,
        scheduleRequestStatus: currentStatus,
        completeRequestStatus: currentStatus,
      ),
    );
  }

  void updateScheduleRequestStatus(RequestStatus status) =>
      emit(state.copyWith(scheduleRequestStatus: status));

  void updateCompleteRequestStatus(RequestStatus status) =>
      emit(state.copyWith(completeRequestStatus: status));

  /// Validate the form.
  void validateForm(NewReservationState? customState) {
    bool isValid = true;
    final NewReservationState state = customState ?? this.state;

    if (state.selectedSpecialistId == null) {
      isValid = false;
    }

    if (state.selectedServices.isEmpty &&
        state.selectedServicesPackages.isEmpty) {
      isValid = false;
    }

    if (!_isClientValid(state)) {
      isValid = false;
    }

    emit(
      state.copyWith(
        requestStatus: isValid ? RequestStatus.ready : RequestStatus.initial,
      ),
    );
  }

  void onTimeChange() {
    emit(state.copyWith(requestStatus: RequestStatus.initial));
  }

  void _updateDefaultPaymentMethod(PaymentMethod method) {
    final UserPreferences userPreferences = _userSettingsCubit
        .state
        .userPreferences
        .copyWith(defaultPaymentMethod: method);
    _appServices
        .updateUserPreferences(userPreferences)
        .then(
          (value) {},
          onError: (error, stackTrace) {
            logger.e(
              'Error while updating user preferences.',
              error: error,
              stackTrace: stackTrace,
            );
          },
        );
  }

  /// Create a new reservation.
  /// Return the created reservation if the request is successful.
  /// Return String if the request is failed.
  /// - [payViaNearpay] Whether to pay via Nearpay.
  Future<Either<String, Reservation>> createReservation(
    Reservation reservation, {
    required bool payViaNearpay,
  }) async {
    final bool attachClient = _hasAnyClientInput(state);
    Reservation newReservation = reservation.copyWith(
      client: attachClient ? state.client : null,
      clearClient: !attachClient,
    );

    emit(state.copyWith(requestStatus: RequestStatus.loading));

    logger.i(
      'Selected services: ${state.selectedServices.map((Service s) => s.id).join(', ')}',
    );

    // Update the default payment method
    _updateDefaultPaymentMethod(newReservation.paymentMethod);

    logger.i(
      'Selected services: ${state.selectedServices.map((Service s) => s.id).join(', ')}',
    );

    return _reservationRepository
        .createReservation(
          reservation: newReservation,
          // Pass client if client data is enabled and client exists
          client: attachClient ? state.client : null,
          payViaNearpay: payViaNearpay,
        )
        .then(
          (Either<ApiException, Tuple2<Reservation, Client?>> value) =>
              value.fold(
                (ApiException l) {
                  // Track failure based on flow type
                  _eventSender?.addEvent(
                    AnalyticsEvent(
                      state.isDone
                          ? _eventTags.confirmNewAppointmentFailure
                          : _eventTags.scheduleNewAppointmentFailure,
                      properties: <String, dynamic>{
                        'failure_reason': l.message,
                        'response_code': l.statusCode ?? '',
                      },
                    ),
                  );
                  emit(state.copyWith(requestStatus: RequestStatus.failure));
                  return Left<String, Reservation>(l.message);
                },

                (Tuple2<Reservation, Client?> result) async {
                  final Reservation newReservation = result.value1.copyWith(
                    services: state.selectedServices,
                    servicesPackage: state.selectedServicesPackages,
                    paymentStatus: payViaNearpay ? PaymentStatus.pending : null,
                  );
                  final Client? client = result.value2;
                  if (client != null) {
                    addClientIfNotExist(client);
                  }

                  // Track success based on flow type
                  _eventSender?.addEvent(
                    AnalyticsEvent(
                      state.isDone
                          ? _eventTags.confirmNewAppointmentSuccessfull
                          : _eventTags.scheduleNewAppointmentSuccessfull,
                    ),
                  );

                  emit(
                    state.copyWith(
                      requestStatus: RequestStatus.success,
                      reservation: newReservation,
                    ),
                  );

                  return Right<String, Reservation>(newReservation);
                },
              ),
        );
  }

  void addClientIfNotExist(Client client) {
    if (client.id.isBlank) {
      return;
    }

    final bool exists = state.clients.any((Client c) => c.id == client.id);
    if (!exists) {
      final List<Client> updatedClients = List<Client>.from(state.clients)
        ..add(client);
      emit(state.copyWith(clients: updatedClients));
    }
  }

  /// Update the reservation.
  /// Return the updated reservation if the request is successful.
  /// Return String if the request is failed.
  ///
  ///
  Future<Either<String, Reservation>> updateReservation(
    Reservation reservation, {
    required bool compareWithOriginal,
    required bool payViaNearpay,
    bool isConfirm = false,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    final Reservation? originalReservation = compareWithOriginal
        ? state.originalReservation
        : state.reservation;
    // Update the default payment method
    if (reservation.status.isCompleted) {
      _updateDefaultPaymentMethod(reservation.paymentMethod);
    }

    // Custom logic to detect new and removed services/packages
    final List<Service> originalServices =
        originalReservation?.services ?? <Service>[];
    final List<Service> selectedServices = state.selectedServices;

    final List<Service> servicesWithPriceChanges = selectedServices.where((
      Service s,
    ) {
      final Service? original = originalServices.cast<Service?>().firstWhere(
        (Service? o) => o?.id == s.id,
        orElse: () => null,
      );
      return original != null && original.price != s.price;
    }).toList();

    final List<Service> newServices = selectedServices
        .where(
          (Service s) => !originalServices.any((Service o) => o.id == s.id),
        )
        .toList();

    final List<Service> removedServices = <Service>[
      ...originalServices.where(
        (Service o) => !selectedServices.any((Service s) => s.id == o.id),
      ),
      ...servicesWithPriceChanges.map(
        (Service s) => originalServices.firstWhere((Service o) => o.id == s.id),
      ),
    ];

    newServices.addAll(servicesWithPriceChanges);

    final List<ServicesPackage> originalPackages =
        originalReservation?.servicesPackage ?? <ServicesPackage>[];
    final List<ServicesPackage> selectedPackages =
        state.selectedServicesPackages;

    final List<ServicesPackage> packagesWithPriceChanges = selectedPackages
        .where((ServicesPackage p) {
          final ServicesPackage? original = originalPackages
              .cast<ServicesPackage?>()
              .firstWhere(
                (ServicesPackage? o) => o?.id == p.id,
                orElse: () => null,
              );
          return original != null && original.price != p.price;
        })
        .toList();

    final List<ServicesPackage> newServicesPackages = selectedPackages
        .where(
          (ServicesPackage p) =>
              !originalPackages.any((ServicesPackage o) => o.id == p.id),
        )
        .toList();

    final List<ServicesPackage> removedServicesPackages = <ServicesPackage>[
      ...originalPackages.where(
        (ServicesPackage o) =>
            !selectedPackages.any((ServicesPackage p) => p.id == o.id),
      ),
      ...packagesWithPriceChanges.map(
        (ServicesPackage p) =>
            originalPackages.firstWhere((ServicesPackage o) => o.id == p.id),
      ),
    ];

    newServicesPackages.addAll(packagesWithPriceChanges);

    logger.i(
      'Updating reservation. New services: ${newServices.map((Service s) => s.id).join(', ')}, Removed services: ${removedServices.map((Service s) => s.id).join(', ')}',
    );

    logger.i(
      'Updating reservation. New packages: ${newServicesPackages.map((ServicesPackage p) => p.id).join(', ')}, Removed packages: ${removedServicesPackages.map((ServicesPackage p) => p.id).join(', ')}',
    );

    final bool attachClient = _hasAnyClientInput(state);

    logger.i(
      'Updating reservation. Attach client: $attachClient, Client ID: ${state.client?.id}, Clear client: ${!attachClient}',
    );

    return _reservationRepository
        .updateReservation(
          clearClient: !attachClient,
          reservation: reservation.copyWith(
            client: attachClient ? state.client : null,
            clearClient: !attachClient,
          ),
          // Pass new client only if client data is enabled and client has no ID (new client)
          newClient: attachClient && state.client?.id == null
              ? state.client
              : null,
          newServices: newServices,
          removedServices: removedServices,
          newServicesPackages: newServicesPackages,
          removedServicesPackages: removedServicesPackages,
          payViaNearpay: payViaNearpay,
        )
        .then(
          (
            Either<ApiException, Tuple2<Reservation, Client?>> value,
          ) => value.fold(
            (ApiException l) {
              // Track update failure
              _eventSender?.addEvent(
                AnalyticsEvent(
                  isConfirm
                      ? _eventTags.confirmAppointmentFailure
                      : _eventTags.editAppointmentFailure,
                  properties: <String, dynamic>{
                    'failure_reason': l.message,
                    'response_code': l.statusCode ?? '',
                  },
                ),
              );
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              return Left<String, Reservation>(l.message);
            },

            (Tuple2<Reservation, Client?> result) async {
              final Reservation newReservation = result.value1.copyWith(
                services: state.selectedServices,
                servicesPackage: state.selectedServicesPackages,
                paymentStatus: payViaNearpay ? PaymentStatus.pending : null,
              );
              final Client? client = result.value2;
              if (client != null) {
                addClientIfNotExist(client);
              }

              // Update the reservation management cubit with the new reservation
              // Track update success
              _eventSender?.addEvent(
                AnalyticsEvent(
                  isConfirm
                      ? _eventTags.confirmAppointmentSuccessfull
                      : _eventTags.editAppointmentSuccessfull,
                ),
              );

              emit(
                state.copyWith(
                  requestStatus: RequestStatus.success,
                  reservation: newReservation,
                ),
              );
              try {
                GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
                  StaleKey.reservationManagement,
                  StaleKey.home,
                ]);
              } catch (_) {}
              return Right<String, Reservation>(newReservation);
            },
          ),
        );
  }

  void setCashierMode(bool value) {
    // Track cashier mode toggle
    _eventSender?.addEvent(
      AnalyticsEvent(
        value ? _eventTags.cashierModeEnabled : _eventTags.cashierModeDisabled,
      ),
    );

    emit(state.copyWith(cashierMode: value));
    // Feature: If enabling cashier mode and no data is selected, set time to now

    if (value && !state.hasSelectedData) {
      final DateTime now = DateTimeUtils.getCurrentTimeInSalonTimezone();
      emit(
        state.copyWith(
          selectedTime: DateTime(
            now.year,
            now.month,
            now.day,
            now.hour,
            now.minute,
          ),
        ),
      );
    }
    // Start or stop timer based on cashier mode
    if (value) {
      emit(state.copyWith(isSelectedTimeAuto: true));
      startSelectedTimeTimer();
    } else {
      _timer?.cancel();
    }

    // Update user preferences
    try {
      final UserPreferences userPreferences = _userSettingsCubit
          .state
          .userPreferences
          .copyWith(isCashierModeEnabled: value);

      _appServices
          .updateUserPreferences(userPreferences)
          .then(
            (value) {},
            onError: (error, stackTrace) {
              logger.e(
                'Error while updating user preferences.',
                error: error,
                stackTrace: stackTrace,
              );
            },
          );
    } catch (e, s) {
      logger.e('Error while submitting the changes.', error: e, stackTrace: s);
    }
  }

  void resetForm() => emit(
    NewReservationState(
      reservation: null,
      moduleStatus: RequestStatus.ready,
      selectedTime: DateTimeUtils.getCurrentTimeInSalonTimezone(),
      selectedServices: <Service>[],
      selectedServicesPackages: <ServicesPackage>[],
      client: null,
      isDone: true,
      selectedSpecialistId: state.availableUsers?.length == 1
          ? state.availableUsers!.first.id
          : null,
      availableServices: state.availableServices,
      availableServicesPackages: state.availableServicesPackages,
      foundedServices: List<Service>.from(
        state.availableServices ?? const <Service>[],
      ),
      foundedServicesPackages: List<ServicesPackage>.from(
        state.availableServicesPackages ?? const <ServicesPackage>[],
      ),
      availableUsers: state.availableUsers,
      clients: state.clients,
      selectedCountry: CountryHelper.getInitialPhoneCountry(),
      hasNfc: state.hasNfc,
      isDeviceActivated: state.isDeviceActivated,
      isLocationPermissionGranted: state.isLocationPermissionGranted,
      isPhonePermissionGranted: state.isPhonePermissionGranted,
      posReadinessStatus: state.posReadinessStatus,
      posProfile: state.posProfile,
      originalReservation: null,
      originalSelectedTime: null,
      originalSpecialistId: null,
      originalSelectedServices: null,
      originalSelectedServicesPackages: null,
      originalClient: null,
      originalIsDone: null,
      cashierMode: state.cashierMode,
      isSelectedTimeAuto: true,
    ),
  );

  void setServicesPageIndex(int index, {bool resetSearch = false}) {
    // Track services/packages filter click
    if (index == 0) {
      _eventSender?.addEvent(
        AnalyticsEvent(_eventTags.sheetServicesFilterClicked),
      );
    } else if (index == 1) {
      _eventSender?.addEvent(
        AnalyticsEvent(_eventTags.sheetPackagesFilterClicked),
      );
    }

    if (resetSearch) {
      emit(
        state.copyWith(
          servicesPageIndex: index,
          searchQuery: '',
          foundedServices: state.availableServices ?? const <Service>[],
          foundedServicesPackages:
              state.availableServicesPackages ?? const <ServicesPackage>[],
        ),
      );
    } else {
      emit(state.copyWith(servicesPageIndex: index));
    }
  }

  void updateSearchQuery(String query) {
    final String trimmedQuery = query.trim();
    final List<Service> foundedServices =
        (state.availableServices ?? const <Service>[]).toList().search(
          trimmedQuery,
        );
    final List<ServicesPackage> foundedServicesPackages =
        (state.availableServicesPackages ?? const <ServicesPackage>[])
            .toList()
            .search(trimmedQuery);
    emit(
      state.copyWith(
        searchQuery: trimmedQuery,
        foundedServices: foundedServices,
        foundedServicesPackages: foundedServicesPackages,
      ),
    );
  }

  /// Check if the current device is a POS
  ///
  /// Returns [Right] with true if the device is a POS, [Left] with an error message otherwise.
  Future<Either<String, bool>> isCurrentDevicePos() async {
    // Web doesn't support POS functionality
    if (kIsWeb) {
      return const Right<String, bool>(false);
    }

    if (!Platform.isAndroid) {
      return const Right<String, bool>(false);
    }

    final PosProfile? posProfile = state.posProfile;
    if (posProfile != null && !posProfile.status.isActive) {
      return const Right<String, bool>(false);
    }

    await checkPosReadiness();
    final bool posReadinessOk =
        state.hasNfc &&
        state.hasNecessaryPermissions &&
        state.isDeviceActivated;
    final bool nearpayInitialized = nearpayHelper?.isNearpayInitialized == true;
    final bool isDeviceSupported = nearpayInitialized && posReadinessOk;

    if (isDeviceSupported &&
        _appServices.deviceId != null &&
        state.posProfile?.status.isActive == true) {
      return const Right<String, bool>(true);
    } else {
      return const Right<String, bool>(false);
    }
  }

  Future<Either<String, bool>> isCurrentPosActivated() async => _posRepository
      .isCurrentDevicePos(_appServices.deviceId ?? '')
      .then(
        (Either<ApiException, DeviceModel> value) => value.fold(
          (ApiException l) => Left<String, bool>(l.message),
          (DeviceModel r) {
            safeEmit(state.copyWith(isDeviceActivated: r.isSelected));
            return Right<String, bool>(r.isSelected);
          },
        ),
      );

  Future<Either<ApiException, PosProfile>> getPosProfile() async =>
      _posRepository.getPosProfile();

  void setReservation(Reservation reservation) =>
      emit(state.copyWith(reservation: reservation));

  @override
  Future<void> close() {
    _timer?.cancel();
    _clientSearchTimer?.cancel();

    // Unregister the cubit from GetIt if it was registered
    if (GetIt.I.isRegistered<NewReservationCubit>()) {
      GetIt.I.unregister<NewReservationCubit>();
    }

    return super.close();
  }

  bool _isScreenViewTracked = false;

  void _trackScreenView() {
    if (_isScreenViewTracked) return;
    _isScreenViewTracked = true;

    if (isConfirmFlow) {
      final Reservation? r = state.reservation;
      final User? specialist = state.availableUsers?.firstWhereOrNull(
        (User u) => u.id == r?.specialistId,
      );
      final User? createdBy = state.availableUsers?.firstWhereOrNull(
        (User u) => u.id == r?.createdBy,
      );
      final int reservationIdInt = int.tryParse(r?.id ?? '') ?? 0;
      final String dayName = r != null
          ? DateFormat('EEEE', 'en_US').format(r.startTime)
          : '';

      _eventSender?.addEvent(
        AnalyticsEvent(
          _eventTags.confirmAppointmentScreen,
          properties: <String, dynamic>{
            'id': reservationIdInt,
            'number': reservationIdInt,
            'create_date': r != null
                ? DateFormat('yyyy-MM-dd').format(r.startTime)
                : '',
            'date': r != null
                ? DateFormat('yyyy-MM-dd').format(r.startTime)
                : '',
            'time': r != null ? DateFormat('HH:mm').format(r.startTime) : '',
            'day_name': dayName,
            'status': r?.status.name ?? '',
            'amount': r?.totalPrice.toString() ?? '0.0',
            'specialist_name': specialist?.name ?? '',
            'created_by': createdBy?.name ?? '',
            'services':
                r?.services.map((Service s) => s.name).toList() ?? <String>[],
            'customer_name': state.client?.name ?? '',
            'customer_phone': state.client?.phoneNumber ?? '',
            'customer_country_code': state.client?.dialCode ?? '',
            'payment_method': r?.paymentMethod.name ?? '',
            'is_shareek_pay_enabled': state.isDeviceActivated,
          },
        ),
      );
      return;
    }

    if (reservationId == null) {
      _eventSender?.addEvent(
        AnalyticsEvent(
          _eventTags.addAppointmentScreen,
          properties: <String, dynamic>{
            'is_shareek_pay_enabled': state.isDeviceActivated,
            'is_single_specialist': _appServices.salon?.specialists.length == 1,
          },
        ),
      );
    } else {
      final Reservation? r = state.reservation;
      final User? specialist = state.availableUsers?.firstWhereOrNull(
        (User u) => u.id == r?.specialistId,
      );
      final User? createdBy = state.availableUsers?.firstWhereOrNull(
        (User u) => u.id == r?.createdBy,
      );
      final String dayName = r != null
          ? DateFormat('EEEE', 'en_US').format(r.startTime)
          : '';
      _eventSender?.addEvent(
        AnalyticsEvent(
          _eventTags.editAppointmentScreen,
          properties: <String, dynamic>{
            'id': r?.id ?? '',
            'number': r?.id ?? '',
            'create_date': r != null
                ? DateFormat('yyyy-MM-dd').format(r.startTime)
                : '',
            'date': r != null
                ? DateFormat('yyyy-MM-dd').format(r.startTime)
                : '',
            'time': r != null ? DateFormat('HH:mm').format(r.startTime) : '',
            'day_name': dayName,
            'status': r?.status.name ?? '',
            'amount': r?.totalPrice.toString() ?? '0.0',
            'specialist_name': specialist?.name ?? '',
            'created_by': createdBy?.name ?? '',
            'services':
                r?.services.map((Service s) => s.name).toList() ?? <String>[],
            'customer_name': state.client?.name ?? '',
            'customer_phone': state.client?.phoneNumber ?? '',
            'customer_country_code': state.client?.dialCode ?? '',
            'payment_method': r?.paymentMethod.name ?? '',
          },
        ),
      );
    }
  }
}
