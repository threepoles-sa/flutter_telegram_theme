import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/core/refresh/stale_key.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:salon_template/helper/phone_field_helper.dart';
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
  final SalonRepository _salonRepository;

  SpecialistEditingCubit(
    this._userRepository,
    this._salonRepository, {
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
       ) {
    // Preload public invitation key to reduce latency when needed (fire-and-forget).
    loadPublicInvitationKey();
  }

  static List<UserRole> _getUserRoles(User? specialist) {
    // If specialist exists and has roles, return them; otherwise return empty list
    final List<UserRole>? roles = specialist?.roles;
    if (roles != null && roles.isNotEmpty) {
      return roles;
    }

    return <UserRole>[];
  }

  static bool _rolesEqual(List<UserRole> roles1, List<UserRole> roles2) {
    if (roles1.length != roles2.length) {
      return false;
    }
    final Set<String> values1 = roles1.map((UserRole r) => r.value).toSet();
    final Set<String> values2 = roles2.map((UserRole r) => r.value).toSet();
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

    if (currentRoles.any((UserRole r) => r.value == role.value)) {
      // Prevent removing the last role - user must have at least one role
      if (currentRoles.length <= 1) {
        return;
      }
      // Remove role if already selected
      currentRoles.removeWhere((UserRole r) => r.value == role.value);
    } else {
      // Add role if not selected
      currentRoles.add(role);
    }

    emit(state.copyWith(selectedRoles: currentRoles));
  }

  /// Updates the specialist's roles after returning from role editing page
  void updateRoles(List<UserRole> roles) {
    emit(state.copyWith(selectedRoles: roles));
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
    final String? input = phoneNumber?.trim();
    final String digits = PhoneFieldHelper.digitsOnly(
      input ?? '',
      state.selectedCountry.countryCode,
    );
    final bool valid = PhoneFieldHelper.isValid(
      digits,
      state.selectedCountry.countryCode,
    );
    emit(
      state.copyWith(
        phoneNumber: digits,
        requestStatus: valid ? RequestStatus.ready : RequestStatus.initial,
      ),
    );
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

  Future<Either<ApiException, String>> loadPublicInvitationKey() async {
    final Either<ApiException, String> result = await _salonRepository
        .getSalonPublicInvitationUrl();

    return result.fold(
      (ApiException error) => Left<ApiException, String>(error),
      (String key) {
        emit(state.copyWith(publicInvitationKey: key));
        return Right<ApiException, String>(key);
      },
    );
  }

  Future<Either<ApiException, User>> updateSpecialist({
    required User specialist,
    PlatformFile? image,
  }) async {
    try {
      emit(state.copyWith(requestStatus: RequestStatus.loading));

      // Check if there are any user field changes
      final bool phoneChanged =
          state.specialist?.phoneNumber != specialist.phoneNumber;
      final String prevEmailNorm = (state.specialist?.email ?? '').trim();
      final String currEmailNorm = (specialist.email ?? '').trim();
      final bool emailChanged = prevEmailNorm != currEmailNorm;
      final bool aveTimeChanged =
          state.specialist?.aveTime != specialist.aveTime;
      final bool nameChanged = specialist.name != state.specialist?.name;
      final bool isActiveChanged =
          specialist.isActivated != state.specialist?.isActivated;
      final bool nationalityChanged =
          state.national != state.specialist?.nationality;
      final bool hasImageChange = image != null;

      final bool hasUserChanges =
          phoneChanged ||
          emailChanged ||
          aveTimeChanged ||
          nameChanged ||
          isActiveChanged ||
          nationalityChanged ||
          hasImageChange;

      // Check if roles changed
      final bool rolesChanged =
          state.selectedRoles.isNotEmpty &&
          !_rolesEqual(state.selectedRoles, specialist.roles);

      // If no changes at all, return early
      if (!hasUserChanges && !rolesChanged) {
        emit(state.copyWith(requestStatus: RequestStatus.success));
        return Right<ApiException, User>(specialist);
      }

      Either<ApiException, User>? result;

      // If both user fields and roles changed, run both operations in parallel
      if (hasUserChanges && rolesChanged) {
        final Future<Either<ApiException, User>> userFuture = _userRepository
            .updateUser(
              userId: specialist.id ?? '',
              dialCode: phoneChanged ? state.selectedCountry.phoneCode : null,
              phoneNumber: phoneChanged ? specialist.phoneNumber : null,
              email: emailChanged ? specialist.email : null,
              aveTime: aveTimeChanged ? specialist.aveTime : null,
              name: nameChanged ? specialist.name : null,
              isActive: isActiveChanged ? specialist.isActivated : null,
              nationality: nationalityChanged ? state.national : null,
              userImage: await image?.createMultipartFile(),
            );

        final Future<Either<ApiException, void>> roleFuture = _userRepository
            .setUserRole(
              userId: specialist.id ?? '',
              roles: state.selectedRoles,
            );

        final List<Object?> results = await Future.wait<Object?>(
          <Future<Object?>>[userFuture, roleFuture],
        );

        final Either<ApiException, User> userRes =
            results[0] as Either<ApiException, User>;
        final Either<ApiException, void> roleRes =
            results[1] as Either<ApiException, void>;

        // Handle user result
        Either<ApiException, User> userHandled = userRes.fold(
          (ApiException l) {
            emit(state.copyWith(requestStatus: RequestStatus.failure));
            return Left<ApiException, User>(l);
          },
          (User user) {
            // update specialist with returned user
            emit(
              state.copyWith(
                requestStatus: RequestStatus.success,
                specialist: user,
              ),
            );
            return Right<ApiException, User>(user);
          },
        );

        if (userHandled.isLeft()) {
          return userHandled;
        }

        // Handle role result and update specialist roles on success
        roleRes.fold(
          (ApiException l) {
            emit(state.copyWith(requestStatus: RequestStatus.failure));
            // keep userHandled as result
          },
          (_) {
            final User updatedUser = userHandled
                .fold((_) => specialist, (User u) => u)
                .copyWith(roles: state.selectedRoles);
            emit(
              state.copyWith(
                requestStatus: RequestStatus.success,
                specialist: updatedUser,
              ),
            );
            result = Right<ApiException, User>(updatedUser);
          },
        );
      } else if (hasUserChanges) {
        // Only user changes
        final Either<ApiException, User> updateResult = await _userRepository
            .updateUser(
              userId: specialist.id ?? '',
              dialCode: phoneChanged ? state.selectedCountry.phoneCode : null,
              phoneNumber: phoneChanged ? specialist.phoneNumber : null,
              email: emailChanged ? specialist.email : null,
              aveTime: aveTimeChanged ? specialist.aveTime : null,
              name: nameChanged ? specialist.name : null,
              isActive: isActiveChanged ? specialist.isActivated : null,
              nationality: nationalityChanged ? state.national : null,
              userImage: await image?.createMultipartFile(),
            );

        result = updateResult.fold(
          (ApiException l) {
            emit(state.copyWith(requestStatus: RequestStatus.failure));
            return Left<ApiException, User>(l);
          },
          (User user) {
            emit(
              state.copyWith(
                requestStatus: RequestStatus.success,
                specialist: user,
              ),
            );
            GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
              StaleKey.specialists,
              StaleKey.contracts,
              StaleKey.home,
              StaleKey.reservationManagement,
              StaleKey.purchasesManagement,
            ]);
            return Right<ApiException, User>(user);
          },
        );
      } else if (rolesChanged) {
        // Only roles changed
        final Either<ApiException, void> roleResult = await _userRepository
            .setUserRole(
              userId: specialist.id ?? '',
              roles: state.selectedRoles,
            );

        roleResult.fold(
          (ApiException l) {
            emit(state.copyWith(requestStatus: RequestStatus.failure));
          },
          (_) {
            final User updated = specialist.copyWith(
              roles: state.selectedRoles,
            );
            emit(
              state.copyWith(
                requestStatus: RequestStatus.success,
                specialist: updated,
              ),
            );
            result = Right<ApiException, User>(updated);
            GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
              StaleKey.specialists,
              StaleKey.contracts,
              StaleKey.home,
              StaleKey.reservationManagement,
              StaleKey.purchasesManagement,
            ]);
          },
        );
      }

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
                // Notify global listeners about the new specialist
                GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
                  StaleKey.specialists,
                  StaleKey.contracts,
                  StaleKey.home,
                  StaleKey.reservationManagement,
                  StaleKey.purchasesManagement,
                ]);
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
