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
    LoginRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const LoginView(),
      );
    },
    NavigationBarRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const NavigationBarView(),
      );
    },
    NewReservationRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const NewReservationView(),
      );
    },
    OtpRoute.name: (routeData) {
      final args = routeData.argsAs<OtpRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: OtpView(
          phoneNumber: args.phoneNumber,
          otp: args.otp,
          isFromLogin: args.isFromLogin,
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
        ),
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
          specialist: args.specialist,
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
    StoreRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const StoreView(),
      );
    },
  };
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
class NavigationBarRoute extends PageRouteInfo<void> {
  const NavigationBarRoute({List<PageRouteInfo>? children})
      : super(
          NavigationBarRoute.name,
          initialChildren: children,
        );

  static const String name = 'NavigationBarRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [NewReservationView]
class NewReservationRoute extends PageRouteInfo<void> {
  const NewReservationRoute({List<PageRouteInfo>? children})
      : super(
          NewReservationRoute.name,
          initialChildren: children,
        );

  static const String name = 'NewReservationRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [OtpView]
class OtpRoute extends PageRouteInfo<OtpRouteArgs> {
  OtpRoute({
    required String phoneNumber,
    required String otp,
    required bool isFromLogin,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          OtpRoute.name,
          args: OtpRouteArgs(
            phoneNumber: phoneNumber,
            otp: otp,
            isFromLogin: isFromLogin,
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
    required this.isFromLogin,
    this.key,
  });

  final String phoneNumber;

  final String otp;

  final bool isFromLogin;

  final Key? key;

  @override
  String toString() {
    return 'OtpRouteArgs{phoneNumber: $phoneNumber, otp: $otp, isFromLogin: $isFromLogin, key: $key}';
  }
}

/// generated route for
/// [PlacePickerView]
class PlacePickerRoute extends PageRouteInfo<PlacePickerRouteArgs> {
  PlacePickerRoute({
    Key? key,
    LatLng? initialPosition,
    List<PageRouteInfo>? children,
  }) : super(
          PlacePickerRoute.name,
          args: PlacePickerRouteArgs(
            key: key,
            initialPosition: initialPosition,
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
  });

  final Key? key;

  final LatLng? initialPosition;

  @override
  String toString() {
    return 'PlacePickerRouteArgs{key: $key, initialPosition: $initialPosition}';
  }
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
    required Specialist specialist,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          ReservationConfirmRoute.name,
          args: ReservationConfirmRouteArgs(
            reservation: reservation,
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
    required this.specialist,
    this.key,
  });

  final Reservation reservation;

  final Specialist specialist;

  final Key? key;

  @override
  String toString() {
    return 'ReservationConfirmRouteArgs{reservation: $reservation, specialist: $specialist, key: $key}';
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
