// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

abstract class _$AppRouter extends RootStackRouter {
  // ignore: unused_element
  _$AppRouter({super.navigatorKey});

  @override
  final Map<String, PageFactory> pagesMap = {
    AccountInformationRoute.name: (routeData) {
      final args = routeData.argsAs<AccountInformationRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: AccountInformationView(
          salon: args.salon,
          user: args.user,
          onUpdated: args.onUpdated,
          key: args.key,
        ),
      );
    },
    AppSettingsRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const AppSettingsView(),
      );
    },
    BaseRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const BaseView(),
      );
    },
    FinancialHistoryRoute.name: (routeData) {
      final args = routeData.argsAs<FinancialHistoryRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: FinancialHistoryView(
          specialistId: args.specialistId,
          initQueryContracts: args.initQueryContracts,
          initQueryIncentives: args.initQueryIncentives,
          onIncentiveUpdated: args.onIncentiveUpdated,
          key: args.key,
        ),
      );
    },
    IntroRoute.name: (routeData) {
      final args = routeData.argsAs<IntroRouteArgs>(
          orElse: () => const IntroRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: IntroView(
          key: args.key,
          routeTo: args.routeTo,
        ),
      );
    },
    ListsRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ListsView(),
      );
    },
    ListsViewBaseRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ListsViewBaseView(),
      );
    },
    LoginRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const LoginView(),
      );
    },
    NavigationBarRoute.name: (routeData) {
      final args = routeData.argsAs<NavigationBarRouteArgs>(
          orElse: () => const NavigationBarRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: NavigationBarView(
          key: args.key,
          onInit: args.onInit,
        ),
      );
    },
    NewContractRoute.name: (routeData) {
      final args = routeData.argsAs<NewContractRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: NewContractView(
          specialistId: args.specialistId,
          latestContract: args.latestContract,
          key: args.key,
          onContractAdded: args.onContractAdded,
        ),
      );
    },
    NewIncentiveRoute.name: (routeData) {
      final args = routeData.argsAs<NewIncentiveRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: NewIncentiveView(
          specialistId: args.specialistId,
          onIncentiveAdded: args.onIncentiveAdded,
          key: args.key,
        ),
      );
    },
    NewPurchaseRoute.name: (routeData) {
      final args = routeData.argsAs<NewPurchaseRouteArgs>(
          orElse: () => const NewPurchaseRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: NewPurchaseView(
          key: args.key,
          onPurchaseAdded: args.onPurchaseAdded,
        ),
      );
    },
    NewReservationRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<NewReservationRouteArgs>(
          orElse: () => NewReservationRouteArgs(
              reservationId: pathParams.optString('id')));
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: NewReservationView(
          key: args.key,
          reservationId: args.reservationId,
          initReservation: args.initReservation,
          onReservationCreated: args.onReservationCreated,
        ),
      );
    },
    OpeningHoursRoute.name: (routeData) {
      final args = routeData.argsAs<OpeningHoursRouteArgs>(
          orElse: () => const OpeningHoursRouteArgs());
      return AutoRoutePage<bool?>(
        routeData: routeData,
        child: OpeningHoursView(
          onWeekDaysChanged: args.onWeekDaysChanged,
          key: args.key,
        ),
      );
    },
    OtpRoute.name: (routeData) {
      final args = routeData.argsAs<OtpRouteArgs>();
      return AutoRoutePage<bool>(
        routeData: routeData,
        child: OtpView(
          phoneNumber: args.phoneNumber,
          otp: args.otp,
          userRole: args.userRole,
          verificationPurpose: args.verificationPurpose,
          onOtpValidated: args.onOtpValidated,
          key: args.key,
        ),
      );
    },
    PlacePickerRoute.name: (routeData) {
      final args = routeData.argsAs<PlacePickerRouteArgs>(
          orElse: () => const PlacePickerRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: PlacePickerView(
          key: args.key,
          initialPosition: args.initialPosition,
          isPickOpeningHours: args.isPickOpeningHours,
          onPlacePicked: args.onPlacePicked,
        ),
      );
    },
    PurchaseDetailsRoute.name: (routeData) {
      final args = routeData.argsAs<PurchaseDetailsRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: PurchaseDetailsView(
          purchase: args.purchase,
          beneficiaries: args.beneficiaries,
          createdBy: args.createdBy,
          isNewPurchase: args.isNewPurchase,
          onPurchaseUpdated: args.onPurchaseUpdated,
          key: args.key,
        ),
      );
    },
    PurchasesManagementRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const PurchasesManagementView(),
      );
    },
    RegisterRoute.name: (routeData) {
      final args = routeData.argsAs<RegisterRouteArgs>(
          orElse: () => const RegisterRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: RegisterView(key: args.key),
      );
    },
    ReportsRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ReportsView(),
      );
    },
    ReservationConfirmRoute.name: (routeData) {
      final args = routeData.argsAs<ReservationConfirmRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: ReservationConfirmView(
          reservation: args.reservation,
          services: args.services,
          servicesPackages: args.servicesPackages,
          specialist: args.specialist,
          key: args.key,
        ),
      );
    },
    ReservationDetailsRoute.name: (routeData) {
      final args = routeData.argsAs<ReservationDetailsRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: ReservationDetailsView(
          reservation: args.reservation,
          specialist: args.specialist,
          createdBy: args.createdBy,
          services: args.services,
          servicesPackages: args.servicesPackages,
          onReservationUpdated: args.onReservationUpdated,
          key: args.key,
        ),
      );
    },
    ReservationManagementBaseRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ReservationManagementBaseView(),
      );
    },
    ReservationManagementRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ReservationManagementView(),
      );
    },
    ServiceEditingRoute.name: (routeData) {
      final args = routeData.argsAs<ServiceEditingRouteArgs>(
          orElse: () => const ServiceEditingRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: ServiceEditingView(
          key: args.key,
          service: args.service,
          onServiceCreated: args.onServiceCreated,
          onServiceUpdated: args.onServiceUpdated,
        ),
      );
    },
    ServicesManagementRoute.name: (routeData) {
      final args = routeData.argsAs<ServicesManagementRouteArgs>(
          orElse: () => const ServicesManagementRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: ServicesManagementView(
          onServicesChanged: args.onServicesChanged,
          key: args.key,
        ),
      );
    },
    ServicesPackageEditingRoute.name: (routeData) {
      final args = routeData.argsAs<ServicesPackageEditingRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: ServicesPackageEditingView(
          availableServices: args.availableServices,
          key: args.key,
          servicesPackage: args.servicesPackage,
          onPackageCreated: args.onPackageCreated,
          onPackageUpdated: args.onPackageUpdated,
        ),
      );
    },
    SetupSalonRoute.name: (routeData) {
      final args = routeData.argsAs<SetupSalonRouteArgs>(
          orElse: () => const SetupSalonRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: SetupSalonView(
          onSetupCompleted: args.onSetupCompleted,
          key: args.key,
        ),
      );
    },
    SpecialistDetailsRoute.name: (routeData) {
      final args = routeData.argsAs<SpecialistDetailsRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: SpecialistDetailsView(
          specialist: args.specialist,
          userContracts: args.userContracts,
          userIncentives: args.userIncentives,
          onSpecialistUpdated: args.onSpecialistUpdated,
          onContractAdded: args.onContractAdded,
          onIncentiveAdded: args.onIncentiveAdded,
          key: args.key,
        ),
      );
    },
    SpecialistEditingRoute.name: (routeData) {
      final args = routeData.argsAs<SpecialistEditingRouteArgs>(
          orElse: () => const SpecialistEditingRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: SpecialistEditingView(
          specialist: args.specialist,
          key: args.key,
          onSpecialistAdded: args.onSpecialistAdded,
          onSpecialistUpdated: args.onSpecialistUpdated,
        ),
      );
    },
    SpecialistsManagementRoute.name: (routeData) {
      final args = routeData.argsAs<SpecialistsManagementRouteArgs>(
          orElse: () => const SpecialistsManagementRouteArgs());
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: SpecialistsManagementView(
          key: args.key,
          isSetup: args.isSetup,
          onSpecialistAdded: args.onSpecialistAdded,
        ),
      );
    },
    StoreRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const StoreView(),
      );
    },
    SuspendedRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const SuspendedView(),
      );
    },
    SwitchAccountRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const SwitchAccountView(),
      );
    },
  };
}

/// generated route for
/// [AccountInformationView]
class AccountInformationRoute
    extends PageRouteInfo<AccountInformationRouteArgs> {
  AccountInformationRoute({
    required Salon salon,
    required User user,
    dynamic Function(
      User?,
      Salon?,
    )? onUpdated,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          AccountInformationRoute.name,
          args: AccountInformationRouteArgs(
            salon: salon,
            user: user,
            onUpdated: onUpdated,
            key: key,
          ),
          initialChildren: children,
        );

  static const String name = 'AccountInformationRoute';

  static const PageInfo<AccountInformationRouteArgs> page =
      PageInfo<AccountInformationRouteArgs>(name);
}

class AccountInformationRouteArgs {
  const AccountInformationRouteArgs({
    required this.salon,
    required this.user,
    this.onUpdated,
    this.key,
  });

  final Salon salon;

  final User user;

  final dynamic Function(
    User?,
    Salon?,
  )? onUpdated;

  final Key? key;

  @override
  String toString() {
    return 'AccountInformationRouteArgs{salon: $salon, user: $user, onUpdated: $onUpdated, key: $key}';
  }
}

/// generated route for
/// [AppSettingsView]
class AppSettingsRoute extends PageRouteInfo<void> {
  const AppSettingsRoute({List<PageRouteInfo>? children})
      : super(
          AppSettingsRoute.name,
          initialChildren: children,
        );

  static const String name = 'AppSettingsRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [BaseView]
class BaseRoute extends PageRouteInfo<void> {
  const BaseRoute({List<PageRouteInfo>? children})
      : super(
          BaseRoute.name,
          initialChildren: children,
        );

  static const String name = 'BaseRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [FinancialHistoryView]
class FinancialHistoryRoute extends PageRouteInfo<FinancialHistoryRouteArgs> {
  FinancialHistoryRoute({
    required String specialistId,
    QueryList<Contract>? initQueryContracts,
    QueryList<Incentive>? initQueryIncentives,
    dynamic Function(Incentive)? onIncentiveUpdated,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          FinancialHistoryRoute.name,
          args: FinancialHistoryRouteArgs(
            specialistId: specialistId,
            initQueryContracts: initQueryContracts,
            initQueryIncentives: initQueryIncentives,
            onIncentiveUpdated: onIncentiveUpdated,
            key: key,
          ),
          initialChildren: children,
        );

  static const String name = 'FinancialHistoryRoute';

  static const PageInfo<FinancialHistoryRouteArgs> page =
      PageInfo<FinancialHistoryRouteArgs>(name);
}

class FinancialHistoryRouteArgs {
  const FinancialHistoryRouteArgs({
    required this.specialistId,
    this.initQueryContracts,
    this.initQueryIncentives,
    this.onIncentiveUpdated,
    this.key,
  });

  final String specialistId;

  final QueryList<Contract>? initQueryContracts;

  final QueryList<Incentive>? initQueryIncentives;

  final dynamic Function(Incentive)? onIncentiveUpdated;

  final Key? key;

  @override
  String toString() {
    return 'FinancialHistoryRouteArgs{specialistId: $specialistId, initQueryContracts: $initQueryContracts, initQueryIncentives: $initQueryIncentives, onIncentiveUpdated: $onIncentiveUpdated, key: $key}';
  }
}

/// generated route for
/// [IntroView]
class IntroRoute extends PageRouteInfo<IntroRouteArgs> {
  IntroRoute({
    Key? key,
    String? routeTo,
    List<PageRouteInfo>? children,
  }) : super(
          IntroRoute.name,
          args: IntroRouteArgs(
            key: key,
            routeTo: routeTo,
          ),
          initialChildren: children,
        );

  static const String name = 'IntroRoute';

  static const PageInfo<IntroRouteArgs> page = PageInfo<IntroRouteArgs>(name);
}

class IntroRouteArgs {
  const IntroRouteArgs({
    this.key,
    this.routeTo,
  });

  final Key? key;

  final String? routeTo;

  @override
  String toString() {
    return 'IntroRouteArgs{key: $key, routeTo: $routeTo}';
  }
}

/// generated route for
/// [ListsView]
class ListsRoute extends PageRouteInfo<void> {
  const ListsRoute({List<PageRouteInfo>? children})
      : super(
          ListsRoute.name,
          initialChildren: children,
        );

  static const String name = 'ListsRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [ListsViewBaseView]
class ListsViewBaseRoute extends PageRouteInfo<void> {
  const ListsViewBaseRoute({List<PageRouteInfo>? children})
      : super(
          ListsViewBaseRoute.name,
          initialChildren: children,
        );

  static const String name = 'ListsViewBaseRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [LoginView]
class LoginRoute extends PageRouteInfo<void> {
  const LoginRoute({List<PageRouteInfo>? children})
      : super(
          LoginRoute.name,
          initialChildren: children,
        );

  static const String name = 'LoginRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [NavigationBarView]
class NavigationBarRoute extends PageRouteInfo<NavigationBarRouteArgs> {
  NavigationBarRoute({
    Key? key,
    dynamic Function()? onInit,
    List<PageRouteInfo>? children,
  }) : super(
          NavigationBarRoute.name,
          args: NavigationBarRouteArgs(
            key: key,
            onInit: onInit,
          ),
          initialChildren: children,
        );

  static const String name = 'NavigationBarRoute';

  static const PageInfo<NavigationBarRouteArgs> page =
      PageInfo<NavigationBarRouteArgs>(name);
}

class NavigationBarRouteArgs {
  const NavigationBarRouteArgs({
    this.key,
    this.onInit,
  });

  final Key? key;

  final dynamic Function()? onInit;

  @override
  String toString() {
    return 'NavigationBarRouteArgs{key: $key, onInit: $onInit}';
  }
}

/// generated route for
/// [NewContractView]
class NewContractRoute extends PageRouteInfo<NewContractRouteArgs> {
  NewContractRoute({
    required String specialistId,
    Contract? latestContract,
    Key? key,
    void Function(Contract)? onContractAdded,
    List<PageRouteInfo>? children,
  }) : super(
          NewContractRoute.name,
          args: NewContractRouteArgs(
            specialistId: specialistId,
            latestContract: latestContract,
            key: key,
            onContractAdded: onContractAdded,
          ),
          initialChildren: children,
        );

  static const String name = 'NewContractRoute';

  static const PageInfo<NewContractRouteArgs> page =
      PageInfo<NewContractRouteArgs>(name);
}

class NewContractRouteArgs {
  const NewContractRouteArgs({
    required this.specialistId,
    this.latestContract,
    this.key,
    this.onContractAdded,
  });

  final String specialistId;

  final Contract? latestContract;

  final Key? key;

  final void Function(Contract)? onContractAdded;

  @override
  String toString() {
    return 'NewContractRouteArgs{specialistId: $specialistId, latestContract: $latestContract, key: $key, onContractAdded: $onContractAdded}';
  }
}

/// generated route for
/// [NewIncentiveView]
class NewIncentiveRoute extends PageRouteInfo<NewIncentiveRouteArgs> {
  NewIncentiveRoute({
    required String specialistId,
    dynamic Function(Incentive)? onIncentiveAdded,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          NewIncentiveRoute.name,
          args: NewIncentiveRouteArgs(
            specialistId: specialistId,
            onIncentiveAdded: onIncentiveAdded,
            key: key,
          ),
          initialChildren: children,
        );

  static const String name = 'NewIncentiveRoute';

  static const PageInfo<NewIncentiveRouteArgs> page =
      PageInfo<NewIncentiveRouteArgs>(name);
}

class NewIncentiveRouteArgs {
  const NewIncentiveRouteArgs({
    required this.specialistId,
    this.onIncentiveAdded,
    this.key,
  });

  final String specialistId;

  final dynamic Function(Incentive)? onIncentiveAdded;

  final Key? key;

  @override
  String toString() {
    return 'NewIncentiveRouteArgs{specialistId: $specialistId, onIncentiveAdded: $onIncentiveAdded, key: $key}';
  }
}

/// generated route for
/// [NewPurchaseView]
class NewPurchaseRoute extends PageRouteInfo<NewPurchaseRouteArgs> {
  NewPurchaseRoute({
    Key? key,
    dynamic Function(Purchase)? onPurchaseAdded,
    List<PageRouteInfo>? children,
  }) : super(
          NewPurchaseRoute.name,
          args: NewPurchaseRouteArgs(
            key: key,
            onPurchaseAdded: onPurchaseAdded,
          ),
          initialChildren: children,
        );

  static const String name = 'NewPurchaseRoute';

  static const PageInfo<NewPurchaseRouteArgs> page =
      PageInfo<NewPurchaseRouteArgs>(name);
}

class NewPurchaseRouteArgs {
  const NewPurchaseRouteArgs({
    this.key,
    this.onPurchaseAdded,
  });

  final Key? key;

  final dynamic Function(Purchase)? onPurchaseAdded;

  @override
  String toString() {
    return 'NewPurchaseRouteArgs{key: $key, onPurchaseAdded: $onPurchaseAdded}';
  }
}

/// generated route for
/// [NewReservationView]
class NewReservationRoute extends PageRouteInfo<NewReservationRouteArgs> {
  NewReservationRoute({
    Key? key,
    String? reservationId,
    Reservation? initReservation,
    void Function(Reservation)? onReservationCreated,
    List<PageRouteInfo>? children,
  }) : super(
          NewReservationRoute.name,
          args: NewReservationRouteArgs(
            key: key,
            reservationId: reservationId,
            initReservation: initReservation,
            onReservationCreated: onReservationCreated,
          ),
          rawPathParams: {'id': reservationId},
          initialChildren: children,
        );

  static const String name = 'NewReservationRoute';

  static const PageInfo<NewReservationRouteArgs> page =
      PageInfo<NewReservationRouteArgs>(name);
}

class NewReservationRouteArgs {
  const NewReservationRouteArgs({
    this.key,
    this.reservationId,
    this.initReservation,
    this.onReservationCreated,
  });

  final Key? key;

  final String? reservationId;

  final Reservation? initReservation;

  final void Function(Reservation)? onReservationCreated;

  @override
  String toString() {
    return 'NewReservationRouteArgs{key: $key, reservationId: $reservationId, initReservation: $initReservation, onReservationCreated: $onReservationCreated}';
  }
}

/// generated route for
/// [OpeningHoursView]
class OpeningHoursRoute extends PageRouteInfo<OpeningHoursRouteArgs> {
  OpeningHoursRoute({
    dynamic Function(List<WeekDay>)? onWeekDaysChanged,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          OpeningHoursRoute.name,
          args: OpeningHoursRouteArgs(
            onWeekDaysChanged: onWeekDaysChanged,
            key: key,
          ),
          initialChildren: children,
        );

  static const String name = 'OpeningHoursRoute';

  static const PageInfo<OpeningHoursRouteArgs> page =
      PageInfo<OpeningHoursRouteArgs>(name);
}

class OpeningHoursRouteArgs {
  const OpeningHoursRouteArgs({
    this.onWeekDaysChanged,
    this.key,
  });

  final dynamic Function(List<WeekDay>)? onWeekDaysChanged;

  final Key? key;

  @override
  String toString() {
    return 'OpeningHoursRouteArgs{onWeekDaysChanged: $onWeekDaysChanged, key: $key}';
  }
}

/// generated route for
/// [OtpView]
class OtpRoute extends PageRouteInfo<OtpRouteArgs> {
  OtpRoute({
    required String phoneNumber,
    required String otp,
    required UserRole userRole,
    required VerificationPurpose verificationPurpose,
    Future<void> Function()? onOtpValidated,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          OtpRoute.name,
          args: OtpRouteArgs(
            phoneNumber: phoneNumber,
            otp: otp,
            userRole: userRole,
            verificationPurpose: verificationPurpose,
            onOtpValidated: onOtpValidated,
            key: key,
          ),
          initialChildren: children,
        );

  static const String name = 'OtpRoute';

  static const PageInfo<OtpRouteArgs> page = PageInfo<OtpRouteArgs>(name);
}

class OtpRouteArgs {
  const OtpRouteArgs({
    required this.phoneNumber,
    required this.otp,
    required this.userRole,
    required this.verificationPurpose,
    this.onOtpValidated,
    this.key,
  });

  final String phoneNumber;

  final String otp;

  final UserRole userRole;

  final VerificationPurpose verificationPurpose;

  final Future<void> Function()? onOtpValidated;

  final Key? key;

  @override
  String toString() {
    return 'OtpRouteArgs{phoneNumber: $phoneNumber, otp: $otp, userRole: $userRole, verificationPurpose: $verificationPurpose, onOtpValidated: $onOtpValidated, key: $key}';
  }
}

/// generated route for
/// [PlacePickerView]
class PlacePickerRoute extends PageRouteInfo<PlacePickerRouteArgs> {
  PlacePickerRoute({
    Key? key,
    LatLng? initialPosition,
    bool isPickOpeningHours = false,
    void Function(Map<String, dynamic>)? onPlacePicked,
    List<PageRouteInfo>? children,
  }) : super(
          PlacePickerRoute.name,
          args: PlacePickerRouteArgs(
            key: key,
            initialPosition: initialPosition,
            isPickOpeningHours: isPickOpeningHours,
            onPlacePicked: onPlacePicked,
          ),
          initialChildren: children,
        );

  static const String name = 'PlacePickerRoute';

  static const PageInfo<PlacePickerRouteArgs> page =
      PageInfo<PlacePickerRouteArgs>(name);
}

class PlacePickerRouteArgs {
  const PlacePickerRouteArgs({
    this.key,
    this.initialPosition,
    this.isPickOpeningHours = false,
    this.onPlacePicked,
  });

  final Key? key;

  final LatLng? initialPosition;

  final bool isPickOpeningHours;

  final void Function(Map<String, dynamic>)? onPlacePicked;

  @override
  String toString() {
    return 'PlacePickerRouteArgs{key: $key, initialPosition: $initialPosition, isPickOpeningHours: $isPickOpeningHours, onPlacePicked: $onPlacePicked}';
  }
}

/// generated route for
/// [PurchaseDetailsView]
class PurchaseDetailsRoute extends PageRouteInfo<PurchaseDetailsRouteArgs> {
  PurchaseDetailsRoute({
    required Purchase purchase,
    required List<User> beneficiaries,
    required User createdBy,
    bool isNewPurchase = false,
    void Function(Purchase)? onPurchaseUpdated,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          PurchaseDetailsRoute.name,
          args: PurchaseDetailsRouteArgs(
            purchase: purchase,
            beneficiaries: beneficiaries,
            createdBy: createdBy,
            isNewPurchase: isNewPurchase,
            onPurchaseUpdated: onPurchaseUpdated,
            key: key,
          ),
          initialChildren: children,
        );

  static const String name = 'PurchaseDetailsRoute';

  static const PageInfo<PurchaseDetailsRouteArgs> page =
      PageInfo<PurchaseDetailsRouteArgs>(name);
}

class PurchaseDetailsRouteArgs {
  const PurchaseDetailsRouteArgs({
    required this.purchase,
    required this.beneficiaries,
    required this.createdBy,
    this.isNewPurchase = false,
    this.onPurchaseUpdated,
    this.key,
  });

  final Purchase purchase;

  final List<User> beneficiaries;

  final User createdBy;

  final bool isNewPurchase;

  final void Function(Purchase)? onPurchaseUpdated;

  final Key? key;

  @override
  String toString() {
    return 'PurchaseDetailsRouteArgs{purchase: $purchase, beneficiaries: $beneficiaries, createdBy: $createdBy, isNewPurchase: $isNewPurchase, onPurchaseUpdated: $onPurchaseUpdated, key: $key}';
  }
}

/// generated route for
/// [PurchasesManagementView]
class PurchasesManagementRoute extends PageRouteInfo<void> {
  const PurchasesManagementRoute({List<PageRouteInfo>? children})
      : super(
          PurchasesManagementRoute.name,
          initialChildren: children,
        );

  static const String name = 'PurchasesManagementRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [RegisterView]
class RegisterRoute extends PageRouteInfo<RegisterRouteArgs> {
  RegisterRoute({
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          RegisterRoute.name,
          args: RegisterRouteArgs(key: key),
          initialChildren: children,
        );

  static const String name = 'RegisterRoute';

  static const PageInfo<RegisterRouteArgs> page =
      PageInfo<RegisterRouteArgs>(name);
}

class RegisterRouteArgs {
  const RegisterRouteArgs({this.key});

  final Key? key;

  @override
  String toString() {
    return 'RegisterRouteArgs{key: $key}';
  }
}

/// generated route for
/// [ReportsView]
class ReportsRoute extends PageRouteInfo<void> {
  const ReportsRoute({List<PageRouteInfo>? children})
      : super(
          ReportsRoute.name,
          initialChildren: children,
        );

  static const String name = 'ReportsRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [ReservationConfirmView]
class ReservationConfirmRoute
    extends PageRouteInfo<ReservationConfirmRouteArgs> {
  ReservationConfirmRoute({
    required Reservation reservation,
    required List<Service> services,
    required List<ServicesPackage> servicesPackages,
    required User specialist,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          ReservationConfirmRoute.name,
          args: ReservationConfirmRouteArgs(
            reservation: reservation,
            services: services,
            servicesPackages: servicesPackages,
            specialist: specialist,
            key: key,
          ),
          initialChildren: children,
        );

  static const String name = 'ReservationConfirmRoute';

  static const PageInfo<ReservationConfirmRouteArgs> page =
      PageInfo<ReservationConfirmRouteArgs>(name);
}

class ReservationConfirmRouteArgs {
  const ReservationConfirmRouteArgs({
    required this.reservation,
    required this.services,
    required this.servicesPackages,
    required this.specialist,
    this.key,
  });

  final Reservation reservation;

  final List<Service> services;

  final List<ServicesPackage> servicesPackages;

  final User specialist;

  final Key? key;

  @override
  String toString() {
    return 'ReservationConfirmRouteArgs{reservation: $reservation, services: $services, servicesPackages: $servicesPackages, specialist: $specialist, key: $key}';
  }
}

/// generated route for
/// [ReservationDetailsView]
class ReservationDetailsRoute
    extends PageRouteInfo<ReservationDetailsRouteArgs> {
  ReservationDetailsRoute({
    required Reservation reservation,
    required User specialist,
    required User createdBy,
    required List<Service> services,
    required List<ServicesPackage> servicesPackages,
    dynamic Function(Reservation)? onReservationUpdated,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          ReservationDetailsRoute.name,
          args: ReservationDetailsRouteArgs(
            reservation: reservation,
            specialist: specialist,
            createdBy: createdBy,
            services: services,
            servicesPackages: servicesPackages,
            onReservationUpdated: onReservationUpdated,
            key: key,
          ),
          initialChildren: children,
        );

  static const String name = 'ReservationDetailsRoute';

  static const PageInfo<ReservationDetailsRouteArgs> page =
      PageInfo<ReservationDetailsRouteArgs>(name);
}

class ReservationDetailsRouteArgs {
  const ReservationDetailsRouteArgs({
    required this.reservation,
    required this.specialist,
    required this.createdBy,
    required this.services,
    required this.servicesPackages,
    this.onReservationUpdated,
    this.key,
  });

  final Reservation reservation;

  final User specialist;

  final User createdBy;

  final List<Service> services;

  final List<ServicesPackage> servicesPackages;

  final dynamic Function(Reservation)? onReservationUpdated;

  final Key? key;

  @override
  String toString() {
    return 'ReservationDetailsRouteArgs{reservation: $reservation, specialist: $specialist, createdBy: $createdBy, services: $services, servicesPackages: $servicesPackages, onReservationUpdated: $onReservationUpdated, key: $key}';
  }
}

/// generated route for
/// [ReservationManagementBaseView]
class ReservationManagementBaseRoute extends PageRouteInfo<void> {
  const ReservationManagementBaseRoute({List<PageRouteInfo>? children})
      : super(
          ReservationManagementBaseRoute.name,
          initialChildren: children,
        );

  static const String name = 'ReservationManagementBaseRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [ReservationManagementView]
class ReservationManagementRoute extends PageRouteInfo<void> {
  const ReservationManagementRoute({List<PageRouteInfo>? children})
      : super(
          ReservationManagementRoute.name,
          initialChildren: children,
        );

  static const String name = 'ReservationManagementRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [ServiceEditingView]
class ServiceEditingRoute extends PageRouteInfo<ServiceEditingRouteArgs> {
  ServiceEditingRoute({
    Key? key,
    Service? service,
    dynamic Function(Service)? onServiceCreated,
    dynamic Function(Service)? onServiceUpdated,
    List<PageRouteInfo>? children,
  }) : super(
          ServiceEditingRoute.name,
          args: ServiceEditingRouteArgs(
            key: key,
            service: service,
            onServiceCreated: onServiceCreated,
            onServiceUpdated: onServiceUpdated,
          ),
          initialChildren: children,
        );

  static const String name = 'ServiceEditingRoute';

  static const PageInfo<ServiceEditingRouteArgs> page =
      PageInfo<ServiceEditingRouteArgs>(name);
}

class ServiceEditingRouteArgs {
  const ServiceEditingRouteArgs({
    this.key,
    this.service,
    this.onServiceCreated,
    this.onServiceUpdated,
  });

  final Key? key;

  final Service? service;

  final dynamic Function(Service)? onServiceCreated;

  final dynamic Function(Service)? onServiceUpdated;

  @override
  String toString() {
    return 'ServiceEditingRouteArgs{key: $key, service: $service, onServiceCreated: $onServiceCreated, onServiceUpdated: $onServiceUpdated}';
  }
}

/// generated route for
/// [ServicesManagementView]
class ServicesManagementRoute
    extends PageRouteInfo<ServicesManagementRouteArgs> {
  ServicesManagementRoute({
    dynamic Function()? onServicesChanged,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          ServicesManagementRoute.name,
          args: ServicesManagementRouteArgs(
            onServicesChanged: onServicesChanged,
            key: key,
          ),
          initialChildren: children,
        );

  static const String name = 'ServicesManagementRoute';

  static const PageInfo<ServicesManagementRouteArgs> page =
      PageInfo<ServicesManagementRouteArgs>(name);
}

class ServicesManagementRouteArgs {
  const ServicesManagementRouteArgs({
    this.onServicesChanged,
    this.key,
  });

  final dynamic Function()? onServicesChanged;

  final Key? key;

  @override
  String toString() {
    return 'ServicesManagementRouteArgs{onServicesChanged: $onServicesChanged, key: $key}';
  }
}

/// generated route for
/// [ServicesPackageEditingView]
class ServicesPackageEditingRoute
    extends PageRouteInfo<ServicesPackageEditingRouteArgs> {
  ServicesPackageEditingRoute({
    required List<Service> availableServices,
    Key? key,
    ServicesPackage? servicesPackage,
    dynamic Function(ServicesPackage)? onPackageCreated,
    dynamic Function(ServicesPackage)? onPackageUpdated,
    List<PageRouteInfo>? children,
  }) : super(
          ServicesPackageEditingRoute.name,
          args: ServicesPackageEditingRouteArgs(
            availableServices: availableServices,
            key: key,
            servicesPackage: servicesPackage,
            onPackageCreated: onPackageCreated,
            onPackageUpdated: onPackageUpdated,
          ),
          initialChildren: children,
        );

  static const String name = 'ServicesPackageEditingRoute';

  static const PageInfo<ServicesPackageEditingRouteArgs> page =
      PageInfo<ServicesPackageEditingRouteArgs>(name);
}

class ServicesPackageEditingRouteArgs {
  const ServicesPackageEditingRouteArgs({
    required this.availableServices,
    this.key,
    this.servicesPackage,
    this.onPackageCreated,
    this.onPackageUpdated,
  });

  final List<Service> availableServices;

  final Key? key;

  final ServicesPackage? servicesPackage;

  final dynamic Function(ServicesPackage)? onPackageCreated;

  final dynamic Function(ServicesPackage)? onPackageUpdated;

  @override
  String toString() {
    return 'ServicesPackageEditingRouteArgs{availableServices: $availableServices, key: $key, servicesPackage: $servicesPackage, onPackageCreated: $onPackageCreated, onPackageUpdated: $onPackageUpdated}';
  }
}

/// generated route for
/// [SetupSalonView]
class SetupSalonRoute extends PageRouteInfo<SetupSalonRouteArgs> {
  SetupSalonRoute({
    dynamic Function(
      bool,
      bool,
      bool,
    )? onSetupCompleted,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          SetupSalonRoute.name,
          args: SetupSalonRouteArgs(
            onSetupCompleted: onSetupCompleted,
            key: key,
          ),
          initialChildren: children,
        );

  static const String name = 'SetupSalonRoute';

  static const PageInfo<SetupSalonRouteArgs> page =
      PageInfo<SetupSalonRouteArgs>(name);
}

class SetupSalonRouteArgs {
  const SetupSalonRouteArgs({
    this.onSetupCompleted,
    this.key,
  });

  final dynamic Function(
    bool,
    bool,
    bool,
  )? onSetupCompleted;

  final Key? key;

  @override
  String toString() {
    return 'SetupSalonRouteArgs{onSetupCompleted: $onSetupCompleted, key: $key}';
  }
}

/// generated route for
/// [SpecialistDetailsView]
class SpecialistDetailsRoute extends PageRouteInfo<SpecialistDetailsRouteArgs> {
  SpecialistDetailsRoute({
    required User specialist,
    List<Contract>? userContracts,
    List<Incentive>? userIncentives,
    dynamic Function(User)? onSpecialistUpdated,
    dynamic Function(Contract)? onContractAdded,
    dynamic Function(Incentive)? onIncentiveAdded,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          SpecialistDetailsRoute.name,
          args: SpecialistDetailsRouteArgs(
            specialist: specialist,
            userContracts: userContracts,
            userIncentives: userIncentives,
            onSpecialistUpdated: onSpecialistUpdated,
            onContractAdded: onContractAdded,
            onIncentiveAdded: onIncentiveAdded,
            key: key,
          ),
          initialChildren: children,
        );

  static const String name = 'SpecialistDetailsRoute';

  static const PageInfo<SpecialistDetailsRouteArgs> page =
      PageInfo<SpecialistDetailsRouteArgs>(name);
}

class SpecialistDetailsRouteArgs {
  const SpecialistDetailsRouteArgs({
    required this.specialist,
    this.userContracts,
    this.userIncentives,
    this.onSpecialistUpdated,
    this.onContractAdded,
    this.onIncentiveAdded,
    this.key,
  });

  final User specialist;

  final List<Contract>? userContracts;

  final List<Incentive>? userIncentives;

  final dynamic Function(User)? onSpecialistUpdated;

  final dynamic Function(Contract)? onContractAdded;

  final dynamic Function(Incentive)? onIncentiveAdded;

  final Key? key;

  @override
  String toString() {
    return 'SpecialistDetailsRouteArgs{specialist: $specialist, userContracts: $userContracts, userIncentives: $userIncentives, onSpecialistUpdated: $onSpecialistUpdated, onContractAdded: $onContractAdded, onIncentiveAdded: $onIncentiveAdded, key: $key}';
  }
}

/// generated route for
/// [SpecialistEditingView]
class SpecialistEditingRoute extends PageRouteInfo<SpecialistEditingRouteArgs> {
  SpecialistEditingRoute({
    User? specialist,
    Key? key,
    void Function(User)? onSpecialistAdded,
    void Function(User)? onSpecialistUpdated,
    List<PageRouteInfo>? children,
  }) : super(
          SpecialistEditingRoute.name,
          args: SpecialistEditingRouteArgs(
            specialist: specialist,
            key: key,
            onSpecialistAdded: onSpecialistAdded,
            onSpecialistUpdated: onSpecialistUpdated,
          ),
          initialChildren: children,
        );

  static const String name = 'SpecialistEditingRoute';

  static const PageInfo<SpecialistEditingRouteArgs> page =
      PageInfo<SpecialistEditingRouteArgs>(name);
}

class SpecialistEditingRouteArgs {
  const SpecialistEditingRouteArgs({
    this.specialist,
    this.key,
    this.onSpecialistAdded,
    this.onSpecialistUpdated,
  });

  final User? specialist;

  final Key? key;

  final void Function(User)? onSpecialistAdded;

  final void Function(User)? onSpecialistUpdated;

  @override
  String toString() {
    return 'SpecialistEditingRouteArgs{specialist: $specialist, key: $key, onSpecialistAdded: $onSpecialistAdded, onSpecialistUpdated: $onSpecialistUpdated}';
  }
}

/// generated route for
/// [SpecialistsManagementView]
class SpecialistsManagementRoute
    extends PageRouteInfo<SpecialistsManagementRouteArgs> {
  SpecialistsManagementRoute({
    Key? key,
    bool isSetup = false,
    dynamic Function()? onSpecialistAdded,
    List<PageRouteInfo>? children,
  }) : super(
          SpecialistsManagementRoute.name,
          args: SpecialistsManagementRouteArgs(
            key: key,
            isSetup: isSetup,
            onSpecialistAdded: onSpecialistAdded,
          ),
          initialChildren: children,
        );

  static const String name = 'SpecialistsManagementRoute';

  static const PageInfo<SpecialistsManagementRouteArgs> page =
      PageInfo<SpecialistsManagementRouteArgs>(name);
}

class SpecialistsManagementRouteArgs {
  const SpecialistsManagementRouteArgs({
    this.key,
    this.isSetup = false,
    this.onSpecialistAdded,
  });

  final Key? key;

  final bool isSetup;

  final dynamic Function()? onSpecialistAdded;

  @override
  String toString() {
    return 'SpecialistsManagementRouteArgs{key: $key, isSetup: $isSetup, onSpecialistAdded: $onSpecialistAdded}';
  }
}

/// generated route for
/// [StoreView]
class StoreRoute extends PageRouteInfo<void> {
  const StoreRoute({List<PageRouteInfo>? children})
      : super(
          StoreRoute.name,
          initialChildren: children,
        );

  static const String name = 'StoreRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [SuspendedView]
class SuspendedRoute extends PageRouteInfo<void> {
  const SuspendedRoute({List<PageRouteInfo>? children})
      : super(
          SuspendedRoute.name,
          initialChildren: children,
        );

  static const String name = 'SuspendedRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [SwitchAccountView]
class SwitchAccountRoute extends PageRouteInfo<void> {
  const SwitchAccountRoute({List<PageRouteInfo>? children})
      : super(
          SwitchAccountRoute.name,
          initialChildren: children,
        );

  static const String name = 'SwitchAccountRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}
