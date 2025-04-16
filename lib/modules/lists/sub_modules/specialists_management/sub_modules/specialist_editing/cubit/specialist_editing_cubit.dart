import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/extensions/file_picker_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';

part 'specialist_editing_state.dart';

class SpecialistEditingCubit extends Cubit<SpecialistEditingState> {
  final UserRepository _userRepository;

  SpecialistEditingCubit(
    this._userRepository, {
    User? specialist,
    bool isSupervisor = false,
    String? national,
  }) : super(
          SpecialistEditingState(
            selectedCountry: Country.parse(
                DeviceHelper.getCurrentLocale()?.countryCode ?? 'US'),
            specialist: specialist,
            isSupervisor: specialist?.role.isSupervisor ?? false,
            national: specialist?.nationality,
          ),
        );

  void validatePhoneNumber(String? phoneNumber) {
    if (phoneNumber == null || phoneNumber.length < 12) {
      emit(state.copyWith(requestStatus: RequestStatus.initial));
    } else {
      emit(state.copyWith(requestStatus: RequestStatus.ready));
    }
  }

  /// Validate average service time
  void validateAverageServiceTime(String? averageServiceTime) {
    if (averageServiceTime == null || averageServiceTime.isBlank) {
      emit(state.copyWith(requestStatus: RequestStatus.initial));
    } else {
      emit(state.copyWith(requestStatus: RequestStatus.ready));
    }
  }

  /// Validate password
  void validatePassword(String? password) {
    if (password == null ||
        password.length < 6 ||
        password.contains(RegExp(r'\s'))) {
      emit(state.copyWith(requestStatus: RequestStatus.initial));
    } else {
      emit(state.copyWith(requestStatus: RequestStatus.ready));
    }
  }

  /// Validate email
  void validateEmail(String? email) {
    if (email == null || !email.isEmail) {
      emit(state.copyWith(requestStatus: RequestStatus.initial));
    } else {
      emit(state.copyWith(requestStatus: RequestStatus.ready));
    }
  }

  /// Update current focus node.
  /// if [currentFocusNode] is null, the current focus node will be cleared.
  void updateCurrentFocusNode(String? currentFocusNode) => emit(
        state.copyWith(
          currentFocusNode: currentFocusNode,
          clearCurrentFocusNode: currentFocusNode == null,
        ),
      );

  void setSelectedCountry(Country country) => emit(state.copyWith(
        selectedCountry: country,
      ));

  /// Load image
  ///
  void imageChanged(image) =>
      emit(state.copyWith(image: image, requestStatus: RequestStatus.ready));

  // If there is changes in the form before, then this method will not emit a new state.
  void onFormChange() => state.requestStatus.isReady
      ? null
      : emit(state.copyWith(requestStatus: RequestStatus.ready));

  void changeSupervisorStatus(bool isSupervisor) => emit(
        state.copyWith(
          isSupervisor: isSupervisor,
          requestStatus: RequestStatus.ready,
        ),
      );

  void onChangeNationality(String value) =>
      emit(state.copyWith(national: value, requestStatus: RequestStatus.ready));

  Future<Either<ApiException, User>> updateSpecialist({
    required User specialist,
    PlatformFile? image,
  }) async {
    try {
      emit(state.copyWith(requestStatus: RequestStatus.loading));
      Either<ApiException, User>? result;

      await Future.wait(<Future<Object?>>[
        _userRepository
            .updateUser(
              userId: specialist.id ?? '',
              phoneNumber:
                  state.specialist?.phoneNumber != specialist.phoneNumber
                      ? specialist.phoneNumber
                      : null,
              email: state.specialist?.email != specialist.email
                  ? specialist.email
                  : null,
              aveTime: state.specialist?.aveTime != specialist.aveTime
                  ? specialist.aveTime
                  : null,
              name: specialist.name != state.specialist?.name
                  ? specialist.name
                  : null,
              isActive: specialist.isActivated,
              nationality: state.national,
              userImage: await image?.createMultipartFile(),
            )
            .then(
              (Either<ApiException, User> value) => value.fold(
                (ApiException l) {
                  emit(state.copyWith(requestStatus: RequestStatus.failure));
                  result = Left<ApiException, User>(l);
                  return null;
                },
                (User user) async {
                  emit(
                    state.copyWith(
                      requestStatus: RequestStatus.success,
                      specialist: user,
                    ),
                  );
                  result = Right<ApiException, User>(user);
                  return null;
                },
              ),
            ),

        // Upgrade or downgrade the role, if is it changed
        if (state.isSupervisor != specialist.role.isSupervisor)
          _userRepository.changeRole(
            userId: specialist.id ?? '',
            isUpgrade: state.isSupervisor,
          ),
      ]).then(
        (List<Object?> value) => result?.fold(
          (ApiException l) =>
              emit(state.copyWith(requestStatus: RequestStatus.failure)),
          (User r) =>
              emit(state.copyWith(requestStatus: RequestStatus.success)),
        ),
      );
      return result ??
          Left<ApiException, User>(
            UnknownException(message: LocaleKeys.error_happend.tr()),
          );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return Left<ApiException, User>(
        UnknownException(message: LocaleKeys.error_happend.tr()),
      );
    }
  }

  Future<Either<ApiException, User>> createSpecialist({
    required User specialist,
    PlatformFile? image,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    try {
      return await _userRepository
          .createUser(
            user: specialist,
            image: await image?.createMultipartFile(),
          )
          .then(
            (Either<ApiException, User> value) => value.fold(
              (ApiException l) {
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                return Left<ApiException, User>(l);
              },
              (User user) async {
                // Update local data
                final AppServices? appServices =
                    GetIt.I.isRegistered<AppServices>()
                        ? GetIt.I<AppServices>()
                        : null;

                if (appServices != null &&
                    appServices.isAbleToCompleteSetupProcess &&
                    !(appServices.salon?.hasSpecialists ?? false)) {
                  GetIt.I<AppServices>()
                    ..updateSalon(
                      GetIt.I<AppServices>().salon!.copyWith(
                        specialists: <String>[
                          ...appServices.salon?.specialists ?? <String>[],
                          user.id ?? '',
                        ],
                      ),
                    )
                    ..updateSpecialistsSetupStatus(
                      isSpecialistsCompleted: true,
                      permanently: true,
                    );
                }

                emit(
                  state.copyWith(
                    requestStatus: RequestStatus.success,
                    specialist: user,
                  ),
                );
                return Right<ApiException, User>(user);
              },
            ),
          );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return Left<ApiException, User>(
        UnknownException(message: LocaleKeys.error_happend.tr()),
      );
    }
  }
}
