part of 'new_reservation_cubit.dart';

class NewReservationState extends Equatable {
  final RequestStatus moduleStatus;
  final RequestStatus requestStatus;
  final RequestStatus scheduleRequestStatus;
  final RequestStatus completeRequestStatus;
  final DateTime selectedTime;
  final String? selectedSpecialistId;
  final List<Service> selectedServices;
  final List<ServicesPackage> selectedServicesPackages;
  final bool isClintDataEnabled;
  final Client? client;

  final Country selectedCountry;

  /// Is the reservation done or not yet.
  final bool isDone;

  final List<Service> availableServices;

  final List<ServicesPackage> availableServicesPackages;

  final List<User> availableUsers;
  final Reservation? reservation;
  final List<Client> clients;
  final bool isSearchingClients;

  final Reservation? originalReservation;
  final DateTime? originalSelectedTime;
  final String? originalSpecialistId;
  final List<Service>? originalSelectedServices;
  final List<ServicesPackage>? originalSelectedServicesPackages;
  final Client? originalClient;
  final bool? originalIsDone;

  final bool cashierMode;
  final bool isSelectedTimeAuto;

  final String searchQuery;
  final List<Service> foundedServices;
  final List<ServicesPackage> foundedServicesPackages;
  final int servicesPageIndex;

  // Time picker mode
  final bool isQuickTimeMode;

  // POS Data
  final PosProfile? posProfile;
  final RequestStatus posReadinessStatus;
  final bool isDeviceActivated;
  final bool hasNfc;
  final bool isLocationPermissionGranted;
  final bool isPhonePermissionGranted;
  final bool isDeveloperModeEnabled;
  bool get hasNecessaryPermissions =>
      isLocationPermissionGranted && isPhonePermissionGranted;

  const NewReservationState({
    required this.selectedTime,
    required this.selectedCountry,
    this.moduleStatus = RequestStatus.initial,
    this.requestStatus = RequestStatus.initial,
    this.scheduleRequestStatus = RequestStatus.initial,
    this.completeRequestStatus = RequestStatus.initial,
    this.selectedSpecialistId,
    this.selectedServices = const <Service>[],
    this.selectedServicesPackages = const <ServicesPackage>[],
    this.client,
    this.isDone = true,
    this.isClintDataEnabled = false,
    this.availableServices = const <Service>[],
    this.availableServicesPackages = const <ServicesPackage>[],
    this.availableUsers = const <User>[],
    this.reservation,
    this.clients = const <Client>[],
    this.isSearchingClients = false,
    this.posProfile,
    this.posReadinessStatus = RequestStatus.initial,
    this.isDeviceActivated = false,
    this.hasNfc = false,
    this.isLocationPermissionGranted = false,
    this.isPhonePermissionGranted = false,
    this.isDeveloperModeEnabled = false,
    this.originalReservation,
    this.originalSelectedTime,
    this.originalSpecialistId,
    this.originalSelectedServices,
    this.originalSelectedServicesPackages,
    this.originalClient,
    this.originalIsDone,
    this.cashierMode = false,
    this.isSelectedTimeAuto = false,
    this.isQuickTimeMode = true,
    this.searchQuery = '',
    this.foundedServices = const <Service>[],
    this.foundedServicesPackages = const <ServicesPackage>[],
    this.servicesPageIndex = 0,
  });

  NewReservationState copyWith({
    RequestStatus? moduleStatus,
    RequestStatus? requestStatus,
    RequestStatus? scheduleRequestStatus,
    RequestStatus? completeRequestStatus,
    DateTime? selectedTime,
    String? selectedSpecialistId,
    List<Service>? selectedServices,
    List<ServicesPackage>? selectedServicesPackages,
    Client? client,
    bool? isDone,
    List<Service>? availableServices,
    List<ServicesPackage>? availableServicesPackages,
    List<User>? availableUsers,
    bool? isClintDataEnabled,
    Reservation? reservation,
    Country? selectedCountry,
    List<Client>? clients,
    bool? isSearchingClients,
    Reservation? originalReservation,
    DateTime? originalSelectedTime,
    String? originalSpecialistId,
    List<Service>? originalSelectedServices,
    List<ServicesPackage>? originalSelectedServicesPackages,
    Client? originalClient,
    bool? originalIsDone,
    bool? cashierMode,
    bool? isSelectedTimeAuto,
    bool? isQuickTimeMode,
    String? searchQuery,
    List<Service>? foundedServices,
    List<ServicesPackage>? foundedServicesPackages,
    int? servicesPageIndex,
    PosProfile? posProfile,
    RequestStatus? posReadinessStatus,
    bool? isDeviceActivated,
    bool? hasNfc,
    bool? isLocationPermissionGranted,
    bool? isPhonePermissionGranted,
    bool? isDeveloperModeEnabled,
  }) => NewReservationState(
    moduleStatus: moduleStatus ?? this.moduleStatus,
    requestStatus: requestStatus ?? this.requestStatus,
    scheduleRequestStatus: scheduleRequestStatus ?? this.scheduleRequestStatus,
    completeRequestStatus: completeRequestStatus ?? this.completeRequestStatus,
    selectedTime: selectedTime ?? this.selectedTime,
    selectedSpecialistId: selectedSpecialistId ?? this.selectedSpecialistId,
    selectedServices: selectedServices ?? this.selectedServices,
    selectedServicesPackages:
        selectedServicesPackages ?? this.selectedServicesPackages,
    client: client ?? this.client,
    isDone: isDone ?? this.isDone,
    availableServices: availableServices ?? this.availableServices,
    availableServicesPackages:
        availableServicesPackages ?? this.availableServicesPackages,
    availableUsers: availableUsers ?? this.availableUsers,
    isClintDataEnabled: isClintDataEnabled ?? this.isClintDataEnabled,
    reservation: reservation ?? this.reservation,
    selectedCountry: selectedCountry ?? this.selectedCountry,
    clients: clients ?? this.clients,
    isSearchingClients: isSearchingClients ?? this.isSearchingClients,
    originalReservation: originalReservation ?? this.originalReservation,
    originalSelectedTime: originalSelectedTime ?? this.originalSelectedTime,
    originalSpecialistId: originalSpecialistId ?? this.originalSpecialistId,
    originalSelectedServices:
        originalSelectedServices ?? this.originalSelectedServices,
    originalSelectedServicesPackages:
        originalSelectedServicesPackages ??
        this.originalSelectedServicesPackages,
    originalClient: originalClient ?? this.originalClient,
    originalIsDone: originalIsDone ?? this.originalIsDone,
    cashierMode: cashierMode ?? this.cashierMode,
    isSelectedTimeAuto: isSelectedTimeAuto ?? this.isSelectedTimeAuto,
    isQuickTimeMode: isQuickTimeMode ?? this.isQuickTimeMode,
    searchQuery: searchQuery ?? this.searchQuery,
    foundedServices: foundedServices ?? this.foundedServices,
    foundedServicesPackages:
        foundedServicesPackages ?? this.foundedServicesPackages,
    servicesPageIndex: servicesPageIndex ?? this.servicesPageIndex,
    posProfile: posProfile ?? this.posProfile,
    posReadinessStatus: posReadinessStatus ?? this.posReadinessStatus,
    isDeviceActivated: isDeviceActivated ?? this.isDeviceActivated,
    hasNfc: hasNfc ?? this.hasNfc,
    isLocationPermissionGranted:
        isLocationPermissionGranted ?? this.isLocationPermissionGranted,
    isPhonePermissionGranted:
        isPhonePermissionGranted ?? this.isPhonePermissionGranted,
    isDeveloperModeEnabled:
        isDeveloperModeEnabled ?? this.isDeveloperModeEnabled,
  );

  // If no data is selected, set time to now, otherwise keep as is
  bool get hasSelectedData =>
      (selectedSpecialistId != null) ||
      selectedServices.isNotEmpty ||
      selectedServicesPackages.isNotEmpty ||
      (client != null);

  bool get isThereAnyChanges {
    if (originalReservation == null) {
      return selectedSpecialistId != null &&
          (selectedServices.isNotEmpty || selectedServicesPackages.isNotEmpty);
    }

    bool hasSpecialistChanged = selectedSpecialistId != originalSpecialistId;
    bool hasTimeChanged =
        originalSelectedTime != null &&
        selectedTime.toString() != originalSelectedTime.toString();
    bool hasStatusChanged = originalIsDone != null && isDone != originalIsDone;

    bool haveServicesChanged = false;
    if (originalSelectedServices != null) {
      if (selectedServices.length != originalSelectedServices!.length) {
        haveServicesChanged = true;
      } else {
        final List<String> currentServiceIds = selectedServices
            .map((Service s) => s.id)
            .toList();
        final List<String> originalServiceIds = originalSelectedServices!
            .map((Service s) => s.id)
            .toList();
        haveServicesChanged =
            currentServiceIds.any(
              (String id) => !originalServiceIds.contains(id),
            ) ||
            originalServiceIds.any(
              (String id) => !currentServiceIds.contains(id),
            );

        if (!haveServicesChanged) {
          for (final Service currentService in selectedServices) {
            final Service? originalService = originalSelectedServices!
                .cast<Service?>()
                .firstWhere(
                  (Service? s) => s?.id == currentService.id,
                  orElse: () => null,
                );
            if (originalService != null &&
                currentService.price != originalService.price) {
              haveServicesChanged = true;
              break;
            }
          }
        }
      }
    }

    bool havePackagesChanged = false;
    if (originalSelectedServicesPackages != null) {
      if (selectedServicesPackages.length !=
          originalSelectedServicesPackages!.length) {
        havePackagesChanged = true;
      } else {
        final List<String> currentPackageIds = selectedServicesPackages
            .map((ServicesPackage p) => p.id)
            .toList();
        final List<String> originalPackageIds =
            originalSelectedServicesPackages!
                .map((ServicesPackage p) => p.id)
                .toList();
        havePackagesChanged =
            currentPackageIds.any(
              (String id) => !originalPackageIds.contains(id),
            ) ||
            originalPackageIds.any(
              (String id) => !currentPackageIds.contains(id),
            );

        if (!havePackagesChanged) {
          for (final ServicesPackage currentPackage
              in selectedServicesPackages) {
            final ServicesPackage? originalPackage =
                originalSelectedServicesPackages!
                    .cast<ServicesPackage?>()
                    .firstWhere(
                      (ServicesPackage? p) => p?.id == currentPackage.id,
                      orElse: () => null,
                    );
            if (originalPackage != null &&
                currentPackage.price != originalPackage.price) {
              havePackagesChanged = true;
              break;
            }
          }
        }
      }
    }

    bool hasClientChanged = false;
    if (originalClient != null && client != null) {
      hasClientChanged =
          client!.name != originalClient!.name ||
          client!.phoneNumber != originalClient!.phoneNumber;
    } else if ((originalClient == null) != (client == null)) {
      hasClientChanged = true;
    }

    return hasSpecialistChanged ||
        hasTimeChanged ||
        hasStatusChanged ||
        haveServicesChanged ||
        havePackagesChanged ||
        hasClientChanged;
  }

  /// Compare a given [targetReservation] with the current `state.reservation`.
  /// Returns true if they differ. If there is no `state.reservation`, returns true.
  bool isDifferentFromStateReservation(
    Reservation targetReservation, {
    bool ignoreStatus = false,
  }) {
    if (reservation == null) {
      return true;
    }

    final Reservation current = reservation!;

    // Specialist
    final bool specialistDiff =
        current.specialistId != targetReservation.specialistId;

    // Time
    final bool timeDiff = !current.startTime.isInSameDayMonthYearHourAndMinute(
      targetReservation.startTime,
    );

    // Status
    final bool statusDiff = ignoreStatus
        ? false
        : current.status.isCompleted != targetReservation.status.isCompleted;

    // Services compare by ids
    final List<String> currentServiceIds = current.services
        .map((Service s) => s.id)
        .toList();
    final List<String> targetServiceIds = targetReservation.services
        .map((Service s) => s.id)
        .toList();
    final bool servicesDiff =
        currentServiceIds.length != targetServiceIds.length ||
        currentServiceIds.any((String id) => !targetServiceIds.contains(id)) ||
        targetServiceIds.any((String id) => !currentServiceIds.contains(id));

    // Packages
    final List<String> currentPackageIds = current.servicesPackage
        .map((ServicesPackage p) => p.id)
        .toList();
    final List<String> targetPackageIds = targetReservation.servicesPackage
        .map((ServicesPackage p) => p.id)
        .toList();
    final bool packagesDiff =
        currentPackageIds.length != targetPackageIds.length ||
        currentPackageIds.any((String id) => !targetPackageIds.contains(id)) ||
        targetPackageIds.any((String id) => !currentPackageIds.contains(id));

    // Client
    final Client? currentClient = current.client;
    final Client? targetClient = targetReservation.client;
    bool clientDiff = false;
    if (currentClient != null && targetClient != null) {
      clientDiff =
          currentClient.name != targetClient.name ||
          currentClient.phoneNumber != targetClient.phoneNumber;
    } else if ((currentClient == null) != (targetClient == null)) {
      clientDiff = true;
    }

    final bool result =
        specialistDiff ||
        timeDiff ||
        statusDiff ||
        servicesDiff ||
        packagesDiff ||
        clientDiff;
    return result;
  }

  @override
  List<Object?> get props => <Object?>[
    moduleStatus,
    requestStatus,
    scheduleRequestStatus,
    completeRequestStatus,
    selectedTime,
    selectedSpecialistId,
    selectedServices,
    selectedServicesPackages,
    client,
    isDone,
    isClintDataEnabled,
    availableServices,
    availableServicesPackages,
    availableUsers,
    reservation,
    selectedCountry,
    clients,
    isSearchingClients,
    originalReservation,
    originalSelectedTime,
    originalSpecialistId,
    originalSelectedServices,
    originalSelectedServicesPackages,
    originalClient,
    originalIsDone,
    cashierMode,
    isSelectedTimeAuto,
    isQuickTimeMode,
    searchQuery,
    foundedServices,
    foundedServicesPackages,
    servicesPageIndex,
    posProfile,
    posReadinessStatus,
    isDeviceActivated,
    hasNfc,
    isLocationPermissionGranted,
    isPhonePermissionGranted,
  ];
}
