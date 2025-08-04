import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'lists_state.dart';

class ListsCubit extends Cubit<ListsState> {
  final UserRepository _userRepository;

  ListsCubit({
    required User user,
    required Salon salon,
    required ApiBaseHelper apiBaseHelper,
  })  : _userRepository = UserRepository(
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

  /// Update user
  void updateUser(User user) => emit(state.copyWith(user: user));

  /// Update salon
  void updateSalon(Salon salon) => emit(state.copyWith(salon: salon));

  /// Update setup statuses for specialists, services and working hours
  void updateSetupStatus({
    bool? isSpecialistsCompleted,
    bool? isServicesCompleted,
    bool? isWorkingHoursCompleted,
  }) =>
      emit(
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

          emit(
            state.copyWith(
              user: user,
              salon: salon,
            ),
          );
        }),
      );

  Future<void> fetchAppVersion() => PackageInfo.fromPlatform().then(
        (PackageInfo packageInfo) {
          final String appVersion = packageInfo.version;
          emit(state.copyWith(appVersion: appVersion));
        },
      ).catchError((error) {
        // Handle error if needed
        logger.e('Error fetching app version: $error');
      });
}
