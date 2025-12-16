import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

part 'specialist_editing_state.dart';

class SpecialistEditingCubit extends Cubit<SpecialistEditingState> {
  final UserRepository _userRepository;

  SpecialistEditingCubit(
    this._userRepository, {
    User? specialist,
    String? national,
  }) : super(
         SpecialistEditingState(
           specialist: specialist,
           selectedRoles: _getUserRoles(specialist),
           national: specialist?.nationality,
           email: specialist?.email,
           averageServiceTime: specialist?.aveTime,
           phoneNumber: specialist?.phoneNumber,
           name: specialist?.name,
           selectedCountry:
               CountryParser.tryParsePhoneCode(specialist?.dialCode ?? '') ??
               CountryHelper.getInitialPhoneCountry(),
         ),
       );

  static List<UserRole> _getUserRoles(User? specialist) =>
      specialist?.roles ?? <UserRole>[];

  static bool _rolesEqual(List<UserRole> roles1, List<UserRole> roles2) {
    if (roles1.length != roles2.length) {
      return false;
    }
    final Set<String> values1 = roles1.map((r) => r.value).toSet();
    final Set<String> values2 = roles2.map((r) => r.value).toSet();
    return values1.difference(values2).isEmpty &&
        values2.difference(values1).isEmpty;
  }

  void onChangeRole(UserRole? role) {
    if (role == null) {
      return;
    }

    final List<UserRole> currentRoles = List<UserRole>.from(
      state.selectedRoles,
    );

    if (currentRoles.any((r) => r.value == role.value)) {
      // Prevent removing the last role - user must have at least one role
      if (currentRoles.length <= 1) {
        return;
      }
      // Remove role if already selected
      currentRoles.removeWhere((r) => r.value == role.value);
    } else {
      // Add role if not selected
      currentRoles.add(role);
    }

    emit(state.copyWith(selectedRoles: currentRoles));
  }

  void setName(String? name) {
    final String? input = name?.trim(); // Trim input

    if (input == null || input.isBlank) {
      emit(state.copyWith(name: input, requestStatus: RequestStatus.initial));
    } else {
      emit(state.copyWith(name: input, requestStatus: RequestStatus.ready));
    }
  }

  /// If the phone number is valid, the button will be enabled, otherwise it will be disabled.
  void setPhoneNumber(String? phoneNumber) {
    final int phoneNumberLength =
        state.selectedCountry.intlCountry?.maxLength ?? 0;

    final String? input = phoneNumber?.trim(); // Trim input
    if (input == null || input.length != phoneNumberLength) {
      emit(
        state.copyWith(
          phoneNumber: input,
          requestStatus: RequestStatus.initial,
        ),
      );
    } else {
      emit(
        state.copyWith(phoneNumber: input, requestStatus: RequestStatus.ready),
      );
    }
  }

  /// Validate average service time
  void setAverageServiceTime(String? averageServiceTime) {
    final String input = averageServiceTime?.trim() ?? '';

    if (input.isBlank) {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.initial,
          averageServiceTime: input,
        ),
      );
    } else {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.ready,
          averageServiceTime: input,
        ),
      );
    }
  }

  /// Validate email address
  void setEmail(String? email) {
    final String input = email?.trim() ?? '';

    if (input.isEmail) {
      emit(state.copyWith(requestStatus: RequestStatus.ready, email: input));
    } else {
      emit(state.copyWith(requestStatus: RequestStatus.initial, email: input));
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

  void setSelectedCountry(Country country) =>
      emit(state.copyWith(selectedCountry: country));

  /// Load image
  ///
  void imageChanged(PlatformFile? image) =>
      emit(state.copyWith(image: image, requestStatus: RequestStatus.ready));

  void onChangeNationality(String value) =>
      emit(state.copyWith(national: value, requestStatus: RequestStatus.ready));

  void resetState() =>
      emit(SpecialistEditingState(selectedCountry: state.selectedCountry));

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
              dialCode: state.specialist?.phoneNumber != specialist.phoneNumber
                  ? state.selectedCountry.phoneCode
                  : null,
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

        // Update roles if changed
        if (state.selectedRoles.isNotEmpty &&
            !_rolesEqual(state.selectedRoles, specialist.roles))
          _userRepository.setUserRole(
            userId: specialist.id ?? '',
            roles: state.selectedRoles,
          ),
      ]).then(
        (List<Object?> value) => result?.fold(
          (ApiException l) =>
              emit(state.copyWith(requestStatus: RequestStatus.failure)),
          (User r) => emit(
            state.copyWith(requestStatus: RequestStatus.success, specialist: r),
          ),
        ),
      );
      return result ??
          Left<ApiException, User>(
            UnknownException(message: LocaleKeys.error_happened.tr()),
          );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return Left<ApiException, User>(
        UnknownException(message: LocaleKeys.error_happened.tr()),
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
                  appServices
                    ..updateSalon(
                      GetIt.I<AppServices>().salon!.copyWith(
                        specialists: <String>[
                          ...appServices.salon?.specialists ?? <String>[],
                          user.id ?? '',
                        ],
                      ),
                    )
                    ..updateSetupProgress(isSpecialistsCompleted: true);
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
        UnknownException(message: LocaleKeys.error_happened.tr()),
      );
    }
  }
}
