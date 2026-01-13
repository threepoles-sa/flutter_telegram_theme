import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/global.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'lists_state.dart';

class ListsCubit extends Cubit<ListsState> {
  final UserRepository _userRepository;

  final GlobalKey specialistsKey = GlobalKey();
  final GlobalKey servicesKey = GlobalKey();
  final GlobalKey workingHoursKey = GlobalKey();

  ListsCubit({
    required User user,
    required Salon salon,
    required ApiBaseHelper apiBaseHelper,
  }) : _userRepository = UserRepository(
         userId: user.id,
         salonId: salon.id,
         apiBaseHelper: apiBaseHelper,
       ),
       super(
         ListsState(
           user: user,
           salon: salon,
           isSpecialistsCompleted: salon.specialists.length > 1,
           isServicesCompleted: salon.services.isNotEmpty,
           isWorkingHoursCompleted: salon.weekDays.isNotEmpty,
         ),
       ) {
    fetchAppVersion();
  }

  bool centerSalonSettingsOnOpen = false;
  void requestCenterOnSalonSettingsOpen() {
    centerSalonSettingsOnOpen = true;
  }

  /// Update user
  void updateUser(User user) => emit(state.copyWith(user: user));

  /// Update salon
  void updateSalon(Salon salon) => emit(state.copyWith(salon: salon));

  /// Update setup statuses for specialists, services and working hours
  void checkSalonSetupStatus({
    bool? isSpecialistsCompleted,
    bool? isServicesCompleted,
    bool? isWorkingHoursCompleted,
  }) => emit(
    state.copyWith(
      isSpecialistsCompleted: isSpecialistsCompleted,
      isServicesCompleted: isServicesCompleted,
      isWorkingHoursCompleted: isWorkingHoursCompleted,
    ),
  );

  Future<void> refreshUserData() async => _userRepository.getCurrentUser().then(
    (Either<ApiException, Tuple2<Salon, User>> value) =>
        value.fold((ApiException l) async {}, (Tuple2<Salon, User> r) {
          final Salon salon = r.value1;
          final User user = r.value2;

          emit(state.copyWith(user: user, salon: salon));
        }),
  );

  Future<void> fetchAppVersion() => PackageInfo.fromPlatform()
      .then((PackageInfo packageInfo) {
        String appVersion = packageInfo.version;
        if (flavor.isNotProduction) {
          appVersion += ' + (${packageInfo.buildNumber})';
        }
        emit(state.copyWith(appVersion: appVersion));
      })
      .catchError((error) {
        // Handle error if needed
        logger.e('Error fetching app version: $error');
      });

  void scrollToIncompleteSetup({bool center = false}) {
    final double alignment = center ? 0.5 : 0.25;
    final Duration duration = const Duration(milliseconds: 400);
    final Curve curve = Curves.easeInOut;

    if (!state.isSpecialistsCompleted &&
        specialistsKey.currentContext != null) {
      Scrollable.ensureVisible(
        specialistsKey.currentContext!,
        duration: duration,
        alignment: alignment,
        curve: curve,
      );
    } else if (!state.isServicesCompleted &&
        servicesKey.currentContext != null) {
      Scrollable.ensureVisible(
        servicesKey.currentContext!,
        duration: duration,
        alignment: alignment,
        curve: curve,
      );
    } else if (!state.isWorkingHoursCompleted &&
        workingHoursKey.currentContext != null) {
      Scrollable.ensureVisible(
        workingHoursKey.currentContext!,
        duration: duration,
        alignment: alignment,
        curve: curve,
      );
    }
  }

  @override
  Future<void> close() {
    // Unregister the cubit from GetIt if it was registered
    if (GetIt.I.isRegistered<ListsCubit>()) {
      GetIt.I.unregister<ListsCubit>();
    }

    return super.close();
  }
}
