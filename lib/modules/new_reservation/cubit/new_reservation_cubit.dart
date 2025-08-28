import 'dart:async';

import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_terminal_sdk/models/nearpay_user_response.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/nearpay_helper.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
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
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/cubit_x.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:uuid/uuid.dart';

part 'new_reservation_state.dart';

class NewReservationCubit extends Cubit<NewReservationState> {
  bool isNearpayReady = false;
  NearpayHelper? nearpayHelper;
  final PosRepository _posRepository;
  final ReservationRepository _reservationRepository;
  final ServicesRepository _servicesRepository;
  final UserRepository _userRepository;
  final bool isDemoMode;
  final String? reservationId;
  final AppServices _appServices;
  final UserSettingsCubit _userSettingsCubit;
  Timer? _timer;

  NewReservationCubit(
    this._appServices,
    this._userSettingsCubit,
    this._posRepository,
    this._reservationRepository,
    this._servicesRepository,
    this._userRepository, {
    required this.isDemoMode,
    this.reservationId,
    Reservation? reservation,
    Client? client,
    List<Service> availableServices = const <Service>[],
    List<ServicesPackage> availableServicesPackages = const <ServicesPackage>[],
    List<User> availableUsers = const <User>[],
  }) : super(
          NewReservationState(
            reservation: reservation,
            cashierMode: reservation == null
                ? _userSettingsCubit.state.userPreferences.isCashierModeEnabled
                : false,
            moduleStatus:
                isDemoMode ? RequestStatus.ready : RequestStatus.loading,
            selectedTime: reservation?.startTime ?? DateTime.now(),
            selectedSpecialistId: reservation?.specialistId,
            selectedServices: reservation?.services ?? <Service>[],
            selectedServicesPackages:
                reservation?.servicesPackage ?? <ServicesPackage>[],
            client: client,
            isDone: reservation?.startTime.isPast ?? true,
            isClintDataEnabled: client != null,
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
            foundedServices: availableServices,
            foundedServicesPackages: availableServicesPackages,
            servicesPageIndex: 0, // <-- Add this line
          ),
        ) {
    // Initialize the timer if cashier mode is enabled
    if (reservation == null &&
        _userSettingsCubit.state.userPreferences.isCashierModeEnabled) {
      startSelectedTimeTimer();
    }

    initNearPay();
  }

  Future<void> initNearPay() async {
    nearpayHelper = GetIt.I.getSafe<NearpayHelper>() ??
        await NearpayHelperImpl().initNearPay(
          onLocationPermissionGranted: () =>
              emit(state.copyWith(isLocationPermissionGranted: true)),
          onLocationPermissionDenied: () =>
              emit(state.copyWith(isLocationPermissionGranted: false)),
          onPhonePermissionGranted: () =>
              emit(state.copyWith(isPhonePermissionGranted: true)),
          onPhonePermissionDenied: () =>
              emit(state.copyWith(isPhonePermissionGranted: false)),
        );

    checkPosReadiness(askPermission: false);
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

      bool? hasNfc;
      bool? hasPermissions;
      bool? isDeviceActivated;
      PosProfile? posProfile;
      String? errorMessage;

      // Check NFC availability
      hasNfc = (askPermission
              ? await nearpayHelper?.isNfcEnabled()
              : nearpayHelper?.hasNfc) ??
          await NearpayHelperImpl().isNfcEnabled();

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
        _posRepository.getPosProfile().then(
              (Either<ApiException, PosProfile> value) => value.fold(
                (ApiException error) => errorMessage ??= error.message,
                (PosProfile profile) => posProfile = profile,
              ),
            ),

        // Check if the current device is a POS
        _isCurrentDevicePos().then(
          (Either<String, bool> value) => value.fold(
            (String error) => errorMessage ??= error,
            (bool isPos) => isDeviceActivated = isPos,
          ),
        ),
      ]);

      if (hasNfc == true &&
          hasPermissions == true &&
          isDeviceActivated == true) {
        nearpayHelper?.initNearPay();
      }

      // Update state with POS readiness information
      emit(
        state.copyWith(
          hasNfc: hasNfc,
          isDeviceActivated: isDeviceActivated,
          posProfile: posProfile,
          isLocationPermissionGranted:
              hasPermissions == true ? true : state.isLocationPermissionGranted,
          isPhonePermissionGranted:
              hasPermissions == true ? true : state.isPhonePermissionGranted,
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
      emit(state.copyWith(posReadinessStatus: RequestStatus.failure));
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
      return await nearpayHelper?.hasNecessaryPermissions(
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
          ) ??
          false;
    } catch (e) {
      logger.e('Error checking necessary permissions: $e');
      return false;
    }
  }

  /// Helper method to call hasNecessaryPermissions on NearpayHelperImpl with consistent callbacks
  ///
  /// This is used as a fallback when the main nearpayHelper is not available.
  ///
  /// [onPermissionDenied] - Callback when any permission is denied
  /// [context] - Context description for logging purposes
  ///
  /// Returns true if all necessary permissions are granted, false otherwise
  Future<bool> _checkNecessaryPermissionsImpl({
    VoidCallback? onPermissionDenied,
    String? context,
  }) async {
    try {
      return await NearpayHelperImpl().hasNecessaryPermissions(
        onPermissionDenied: () {
          if (context != null) {
            logger.w('Permissions denied during $context (NearpayHelperImpl)');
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
      logger.e('Error checking necessary permissions (NearpayHelperImpl): $e');
      return false;
    }
  }

  Future<bool> hasPosPermissions({VoidCallback? onPermissionDenied}) async {
    try {
      final bool hasPermissions = await _checkNecessaryPermissions(
            onPermissionDenied: onPermissionDenied,
            context: 'POS permissions check',
          ) ||
          await _checkNecessaryPermissionsImpl(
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
    final DateTime now = DateTime.now();
    final int msUntilNextMinute = (60 - now.second) * 1000 - now.millisecond;

    // Start a one-shot timer to align with the next minute
    Timer(Duration(milliseconds: msUntilNextMinute), () {
      // Update immediately at the next minute
      if (state.cashierMode &&
          !state.hasSelectedData &&
          state.isSelectedTimeAuto) {
        final DateTime syncNow = DateTime.now();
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
          final DateTime syncNow = DateTime.now();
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
    if (isDemoMode) {
      return Right<String, NewReservationState>(state);
    }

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
          .getAllServices(
            onlyActive: true,
            userPreferences: userPreferences,
          )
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

      _posRepository.getPosProfile().then(
            (Either<ApiException, PosProfile> value) => value.fold(
              (ApiException l) =>
                  logger.e('Get POS profile error: ${l.message}'),
              (PosProfile r) => posProfile = r,
            ),
          ),

      // Initialize NearPay if needed
      if (shouldInitNearPay && nearpayHelper != null)
        _checkNecessaryPermissions(
          onPermissionDenied: onPermissionDenied,
          context: 'NearPay initialization',
        ).then(
          (bool value) => nearpayHelper?.initNearPay(),
        ),

      // Retrieve all the specialists
      if (currentSpecialistId == null)
        _userRepository.getFilteredUsers(
          statuses: <String>[ElementStatus.active.name],
          roles: <String>[UserRole.specialist.value, UserRole.supervisor.value],
        ).then(
          (Either<ApiException, List<User>> value) => value.fold(
            (ApiException l) => logger.e('Get users error: ${l.message}'),
            (List<User> r) => specialists.addAll(r),
          ),
        ),

      // Retrieve all clients
      _reservationRepository.getClients().then(
            (Either<ApiException, List<Client>> value) => value.fold(
              (ApiException l) => logger.e('Get clients error: ${l.message}'),
              (List<Client> r) => emit(
                state.copyWith(clients: r),
              ),
            ),
          ),
    ]);

    // Check POS readiness after data is loaded
    if (posProfile != null) {
      await checkPosReadiness();
    }

    if (reservationId != null) {
      await Future.wait(<Future<void>>[
        _reservationRepository.getReservation(reservationId ?? '').then(
              (Either<ApiException, Reservation> value) => value.fold(
                (ApiException l) =>
                    logger.e('Get reservation error: ${l.message}'),
                (Reservation r) => fetchedReservation = r,
              ),
            ),
      ]);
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
                availableServices: services,
                availableServicesPackages: servicesPackages,
                availableUsers: specialists,
                reservation: fetchedReservation,
                selectedTime: fetchedReservation?.startTime,
                selectedSpecialistId: fetchedReservation?.specialistId,
                selectedServices: services.getServicesByOrderItems(
                  fetchedReservation?.orderItems ?? <ReferenceableOrderItem>[],
                ),
                selectedServicesPackages:
                    servicesPackages.getServicesPackagesByOrderItems(
                  fetchedReservation?.orderItems ?? <ReferenceableOrderItem>[],
                ),
                client: fetchedReservation?.client,
                isClintDataEnabled: fetchedReservation?.client != null,
                isDone: fetchedReservation?.startTime.isPast,
                foundedServices: state.searchQuery.isEmpty
                    ? services
                    : services.search(state.searchQuery),
                foundedServicesPackages: state.searchQuery.isEmpty
                    ? servicesPackages
                    : servicesPackages.search(state.searchQuery),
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
                selectedSpecialistId: currentSpecialistId,
                posProfile: posProfile,
              ),
      );
    }
    return Right<String, NewReservationState>(state);
  }

  void updateReservationStatus(bool isDone) => validateForm(
        state.copyWith(
          isDone: isDone,
        ),
      );

  /// Update [state.selectedTime] with the given [time].
  void updateSelectedTime(DateTime time) {
    final DateTime newTime = state.selectedTime.copyWith(
      hour: time.hour,
      minute: time.minute,
    );
    validateForm(
      state.copyWith(
        selectedTime: newTime,
        isDone: newTime.isBefore(DateTime.now()),
        isSelectedTimeAuto: false,
      ),
    );
  }

  /// Update [state.selectedTime] with the given [date].
  void updateSelectedDate(DateTime date) => validateForm(
        state.copyWith(
          selectedTime: state.selectedTime.copyWith(
            year: date.year,
            month: date.month,
            day: date.day,
          ),
          isDone: date.isBefore(DateTime.now()),
        ),
      );

  /// Update [state.selectedServices] with the given [services].
  void updateSelectedServices(List<Service> services) => validateForm(
        state.copyWith(
          selectedServices: services,
        ),
      );

  /// Update [state.selectedServicesPackages] with the given [servicesPackages].
  void updateSelectedServicesPackages(List<ServicesPackage> servicesPackages) =>
      validateForm(
        state.copyWith(
          selectedServicesPackages: servicesPackages,
        ),
      );

  /// Update selected services
  void onSelectService(Service service) {
    final List<Service> selectedServices =
        List<Service>.from(state.selectedServices);

    // Toggle the service selection
    // If the service is already selected, remove it; otherwise, add it
    selectedServices.any((Service s) => s.id == service.id)
        ? selectedServices.removeWhere((Service s) => s.id == service.id)
        : selectedServices.add(service);

    validateForm(
      state.copyWith(
        selectedServices: selectedServices,
      ),
    );
  }

  void addService(Service service) {
    final List<Service> availableServices =
        List<Service>.from(state.availableServices);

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
    final List<User> availableUsers = List<User>.from(state.availableUsers);

    // Check if the specialist already exists in the available users
    if (availableUsers.any((User u) => u.id == specialist.id)) {
      // If it exists, do not add it again
      return;
    }

    // If it does not exist, add the specialist to the available users
    availableUsers.add(specialist);

    emit(
      state.copyWith(
        availableUsers: availableUsers,
      ),
    );
  }

  /// Update selected services packages
  void onSelectServicesPackage(ServicesPackage servicesPackage) {
    final List<ServicesPackage> selectedServicesPackages =
        List<ServicesPackage>.from(state.selectedServicesPackages);

    selectedServicesPackages
            .any((ServicesPackage p) => p.id == servicesPackage.id)
        ? selectedServicesPackages
            .removeWhere((ServicesPackage p) => p.id == servicesPackage.id)
        : selectedServicesPackages.add(servicesPackage);

    validateForm(
      state.copyWith(
        selectedServicesPackages: selectedServicesPackages,
      ),
    );
  }

  /// Update [state.selectedSpecialist] with the given [specialist].
  void onSelectSpecialist(String specialistId) => validateForm(
        state.copyWith(
          selectedSpecialistId: specialistId,
        ),
      );

  /// Update [state.isClintDataEnabled].
  void updateClintAvailability() => validateForm(
        state.copyWith(
          isClintDataEnabled: !state.isClintDataEnabled,
        ),
      );

  void setClientName(String? name) {
    if (name != null) {
      final Client client = state.client?.copyWith(
            dialCode: state.selectedCountry.phoneCode,
            name: name,
          ) ??
          Client(dialCode: state.selectedCountry.phoneCode, name: name);

      validateForm(state.copyWith(client: client));
    }
  }

  void setClientPhoneNumber(String? phoneNumber) {
    if (phoneNumber != null) {
      final Client client = state.client?.copyWith(
            dialCode: state.selectedCountry.phoneCode,
            phoneNumber: phoneNumber,
          ) ??
          Client(
            phoneNumber: phoneNumber,
            dialCode: state.selectedCountry.phoneCode,
          );
      validateForm(
        state.copyWith(
          client: client,
        ),
      );
    }
  }

  void setClient(Client? client) {
    if (client != null) {
      validateForm(
        state.copyWith(
          client: client,
        ),
      );
    }
  }

  void setClientDialCode(Country? country) {
    if (country != null) {
      final Client client =
          state.client?.copyWith(dialCode: country.phoneCode) ??
              Client(dialCode: country.phoneCode);
      validateForm(
        state.copyWith(
          selectedCountry: country,
          client: client,
        ),
      );
    }
  }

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

    if (state.isClintDataEnabled &&
        (state.client == null ||
            (state.client?.name?.isEmpty ?? true) ||
            (state.client?.phoneNumber?.isEmpty ?? true) ||
            (state.client?.phoneNumber?.length ?? 0) < 9)) {
      isValid = false;
    }

    emit(
      state.copyWith(
        requestStatus: isValid ? RequestStatus.ready : RequestStatus.initial,
      ),
    );
  }

  void onTimeChange() {
    emit(
      state.copyWith(
        requestStatus: RequestStatus.initial,
      ),
    );
  }

  void _updateDefaultPaymentMethod(PaymentMethod method) {
    final UserPreferences userPreferences =
        _userSettingsCubit.state.userPreferences.copyWith(
      defaultPaymentMethod: method,
    );
    _appServices.updateUserPreferences(userPreferences).then(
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

  /// Bind a transaction UUID with a reservation.
  ///
  /// Returns the transaction ID if successful, or an error message if failed.
  Future<Either<String, String>> bindTransactionUuidWithReservation({
    required String reservationId,
  }) async {
    // Generate a unique transaction ID
    final String transactionId =
        nearpayHelper?.generateTransactionId() ?? const Uuid().v7();

    // Bind the transaction ID with the reservation
    return _reservationRepository
        .bindReservationToTransaction(
          reservationId: reservationId,
          transactionId: transactionId,
        )
        .then(
          (Either<ApiException, void> value) => value.fold(
            (ApiException l) {
              emit(
                state.copyWith(
                  reservation: state.reservation?.copyWith(
                    paymentStatus: PaymentStatus.failed,
                  ),
                ),
              );

              return Left<String, String>(l.message);
            },
            (void r) => Right<String, String>(transactionId),
          ),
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
    Reservation newReservation = reservation.copyWith(
      client: state.isClintDataEnabled ? state.client : null,
      clearClient: !state.isClintDataEnabled,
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

    if (isDemoMode) {
      return GetIt.I<AppServices>()
          .appSettingsCache
          .addReservation(newReservation)
          .then((bool value) {
        emit(state.copyWith(requestStatus: RequestStatus.success));
        return Right<String, Reservation>(newReservation);
      });
    } else {
      return _reservationRepository
          .createReservation(
            reservation: newReservation,
            // Pass client if client data is enabled and client exists
            client: state.isClintDataEnabled ? state.client : null,
            payViaNearpay: payViaNearpay,
          )
          .then(
            (Either<ApiException, Tuple2<Reservation, Client?>> value) =>
                value.fold(
              (ApiException l) {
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
    required bool payViaNearpay,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    final Reservation? originalReservation = state.originalReservation;
    // Update the default payment method
    if (reservation.status.isCompleted) {
      _updateDefaultPaymentMethod(reservation.paymentMethod);
    }

    // Custom logic to detect new and removed services/packages
    final List<Service> originalServices =
        originalReservation?.services ?? <Service>[];
    final List<Service> selectedServices = state.selectedServices;
    final List<Service> newServices = selectedServices
        .where(
          (Service s) => !originalServices.any((Service o) => o.id == s.id),
        )
        .toList();
    final List<Service> removedServices = originalServices
        .where(
          (Service o) => !selectedServices.any((Service s) => s.id == o.id),
        )
        .toList();

    final List<ServicesPackage> originalPackages =
        originalReservation?.servicesPackage ?? <ServicesPackage>[];
    final List<ServicesPackage> selectedPackages =
        state.selectedServicesPackages;
    final List<ServicesPackage> newServicesPackages = selectedPackages
        .where(
          (ServicesPackage p) =>
              !originalPackages.any((ServicesPackage o) => o.id == p.id),
        )
        .toList();
    final List<ServicesPackage> removedServicesPackages = originalPackages
        .where(
          (ServicesPackage o) =>
              !selectedPackages.any((ServicesPackage p) => p.id == o.id),
        )
        .toList();

    return _reservationRepository
        .updateReservation(
          clearClient: !state.isClintDataEnabled,
          reservation: reservation.copyWith(
            client: state.isClintDataEnabled ? state.client : null,
            clearClient: !state.isClintDataEnabled,
          ),
          // Pass new client only if client data is enabled and client has no ID (new client)
          newClient: state.isClintDataEnabled && state.client?.id == null
              ? state.client
              : null,
          newServices: newServices,
          removedServices: removedServices,
          newServicesPackages: newServicesPackages,
          removedServicesPackages: removedServicesPackages,
          payViaNearpay: payViaNearpay,
        )
        .then(
          (Either<ApiException, Tuple2<Reservation, Client?>> value) =>
              value.fold(
            (ApiException l) {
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

  void setCashierMode(bool value) {
    emit(state.copyWith(cashierMode: value));
    // Feature: If enabling cashier mode and no data is selected, set time to now
    if (value && !state.hasSelectedData) {
      final DateTime now = DateTime.now();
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
      emit(
        state.copyWith(
          isSelectedTimeAuto: true,
        ),
      );
      startSelectedTimeTimer();
    } else {
      _timer?.cancel();
    }

    // Update user preferences
    try {
      final UserPreferences userPreferences =
          _userSettingsCubit.state.userPreferences.copyWith(
        isCashierModeEnabled: value,
      );

      _appServices.updateUserPreferences(userPreferences).then(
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
          selectedTime: DateTime.now(),
          selectedSpecialistId: null,
          selectedServices: <Service>[],
          selectedServicesPackages: <ServicesPackage>[],
          client: null,
          isDone: true,
          isClintDataEnabled: false,
          availableServices: state.availableServices,
          availableServicesPackages: state.availableServicesPackages,
          foundedServices: List<Service>.from(state.availableServices),
          foundedServicesPackages:
              List<ServicesPackage>.from(state.availableServicesPackages),
          availableUsers: state.availableUsers,
          clients: state.clients,
          selectedCountry: CountryHelper.getInitialPhoneCountry(),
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

  void setServicesPageIndex(int index) {
    emit(state.copyWith(servicesPageIndex: index));
  }

  void updateSearchQuery(String query) {
    final String trimmedQuery = query.trim();
    final List<Service> foundedServices =
        state.availableServices.toList().search(trimmedQuery);
    final List<ServicesPackage> foundedServicesPackages =
        state.availableServicesPackages.toList().search(trimmedQuery);
    emit(
      state.copyWith(
        searchQuery: trimmedQuery,
        foundedServices: foundedServices,
        foundedServicesPackages: foundedServicesPackages,
      ),
    );
  }

  Future<Either<String, bool>> createNearPayPurchaseRequest({
    required BuildContext context,
    required String transactionUuid,
  }) async {
    if (nearpayHelper != null && state.posProfile?.phoneNumber != null) {
      final bool isUserAuth = nearpayHelper!
          .isUserAuthenticated(state.posProfile?.phoneNumber ?? '');

      if (!isUserAuth) {
        final String? errorMessage = await nearpayHelper!
            .authenticateWithOtp(
              context,
              mobile: state.posProfile?.phoneNumber ?? '',
            )
            .then(
              (Either<String, NearpayUser> value) => value.fold(
                (String message) => message,
                (NearpayUser user) => null,
              ),
            );

        if (errorMessage != null) {
          return Left<String, bool>(errorMessage);
        }
      }

      // return Left<String, bool>('Test Error');

      // Show a loading indicator while the reader is waiting, then close it
      // once the reader is displayed (so user can tap/enter PIN on device).
      Completer<void>? readerWaitingCompleter;

      try {
        // Create a new completer for this payment attempt
        readerWaitingCompleter = Completer<void>();

        // Show the loading indicator. The provided onLoading future
        // will not complete until we call completer.complete(), so
        // the sheet stays visible until the reader is displayed.
        CustomBottomSheet.showLoadingIndicator(
          context,
          message: LocaleKeys.preparing_payment_request.tr(),
          onLoading: (BuildContext sheetContext) async =>
              readerWaitingCompleter?.future ?? Future<void>.value(),
        );
      } catch (e, s) {
        logger.e(
          'Error showing reader waiting indicator',
          error: e,
          stackTrace: s,
        );
      }

      void closeLoadingIndicator() {
        try {
          if (readerWaitingCompleter != null &&
              !readerWaitingCompleter.isCompleted) {
            readerWaitingCompleter.complete();
          }
        } catch (_) {}
      }

      return nearpayHelper!
          .createPurchase(
        amount: state.reservation?.totalPriceCredit ?? 0,
        transactionUuid: transactionUuid,
        onReaderFinished: () => closeLoadingIndicator(),
        onReaderWaiting: () {},
        onReaderDisplayed: () => closeLoadingIndicator(),
      )
          .then(
        (Either<String, void> value) {
          // Close the loading indicator after a delay, to make sure loading sheet shows
          Future<void>.delayed(
            const Duration(seconds: 1),
            () => closeLoadingIndicator(),
          );
          return value.fold(
            (String l) => Left<String, bool>(l),
            (void r) {
              emit(
                state.copyWith(
                  reservation: state.reservation?.copyWith(
                    paymentStatus: PaymentStatus.succeeded,
                  ),
                ),
              );
              return const Right<String, bool>(true);
            },
          );
        },
      );
    }

    return Left<String, bool>(
      LocaleKeys.you_dont_have_permission_to_use_this_feature.tr(),
    );
  }

  /// Check if the current device is a POS
  ///
  /// Returns [Right] with true if the device is a POS, [Left] with an error message otherwise.
  Future<Either<String, bool>> isCurrentDevicePos() async {
    // TODO: Remove this temporary return when POS validation is implemented
    // return const Right<String, bool>(true);

    final bool isDeviceSupported =
        nearpayHelper?.isNearpayInitialized == true &&
            (await _checkNecessaryPermissions(
              context: 'device POS validation',
            ));
    return isDeviceSupported &&
            _appServices.deviceId != null &&
            state.posProfile?.status.isActive == true
        ? await _isCurrentDevicePos().then(
            (Either<String, bool> value) => value.fold(
              (String l) => Left<String, bool>(l),
              (bool r) {
                emit(
                  state.copyWith(
                    isDeviceActivated: r,
                  ),
                );

                return Right<String, bool>(r);
              },
            ),
          )
        : Left<String, bool>(LocaleKeys.error_happened.tr());
  }

  Future<Either<String, bool>> _isCurrentDevicePos() async =>
      _posRepository.isCurrentDevicePos(_appServices.deviceId ?? '').then(
            (Either<ApiException, DeviceModel> value) => value.fold(
              (ApiException l) => Left<String, bool>(l.message),
              (DeviceModel r) => Right<String, bool>(r.isSelected),
            ),
          );

  Future<Either<ApiException, PosProfile>> getPosProfile() async =>
      _posRepository.getPosProfile();

  @override
  Future<void> close() {
    _timer?.cancel();

    // Unregister the cubit from GetIt if it was registered
    if (GetIt.I.isRegistered<NewReservationCubit>()) {
      GetIt.I.unregister<NewReservationCubit>();
    }

    return super.close();
  }
}
