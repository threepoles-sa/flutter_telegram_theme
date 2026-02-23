import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/navigation_bar/cubit/navigation_cubit.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/cubit_x.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/core/refresh/stale_key.dart';

part 'account_information_state.dart';

class AccountInformationCubit extends Cubit<AccountInformationState> {
  final SalonRepository _salonRepository;
  final UserRepository _userRepository;
  final String _salonId;
  final String _userId;
  User? currentUser;
  Salon? currentSalon;

  AccountInformationCubit(
    this._salonRepository,
    this._userRepository,
    this._salonId,
    this._userId,
  ) : super(
        AccountInformationState(
          user: kNullUser,
          salon: null,
          name: '',
          email: '',
          placeGeometry: null,
          requestStatus: RequestStatus.loading,
        ),
      );

  /// Initialize the cubit by loading fresh data from API
  Future<void> init() async {
    emit(
      state.copyWith(
        requestStatus: RequestStatus.loading,
        clearErrorMessage: true,
      ),
    );

    try {
      await _userRepository.getCurrentUser().then((
        Either<ApiException, Tuple2<Salon?, User>> result,
      ) {
        result.fold(
          (ApiException error) {
            emit(
              state.copyWith(
                requestStatus: RequestStatus.failure,
                errorMessage: error.message,
              ),
            );
          },
          (Tuple2<Salon?, User> data) {
            final User freshUser = data.value2;
            final Salon freshSalon = data.value1 ?? kNullSalon;

            currentUser = freshUser;
            currentSalon = freshSalon;

            emit(
              state.copyWith(
                user: freshUser,
                salon: freshSalon,
                name: freshUser.roles.any((r) => r.isAdmin)
                    ? freshSalon.name
                    : freshUser.name,
                email: freshUser.email,
                placeGeometry: freshUser.roles.any((r) => r.isAdmin)
                    ? freshSalon.placeGeometry
                    : null,
                requestStatus: RequestStatus.initial,
                clearErrorMessage: true,
              ),
            );
          },
        );
      });
    } catch (e) {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.failure,
          errorMessage: 'Failed to load account data: ${e.toString()}',
        ),
      );
    }
  }

  /// Update address
  ///
  /// param:
  /// - [Placemark] address
  /// - [PlaceGeometry] placeGeometry
  void addressChanged({
    required Placemark placemark,
    required PlaceGeometry placeGeometry,
    bool initial = false,
  }) => emit(
    state.copyWith(
      placemark: placemark,
      placeGeometry: placeGeometry,
      requestStatus: initial ? null : RequestStatus.ready,
    ),
  );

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

  /// Load commercial register
  ///
  /// param: commercialRegister
  void commercialRegisterChanged(
    PlatformFile? commercialRegister,
    bool isPickedRegisterPhoto,
  ) => emit(
    state.copyWith(
      clearCommercialRegister: commercialRegister == null,
      commercialRegister: commercialRegister,
      isPickedRegisterPhoto: isPickedRegisterPhoto,
      requestStatus: RequestStatus.ready,
    ),
  );

  /// Load image
  ///
  void imageChanged(PlatformFile? image) =>
      emit(state.copyWith(image: image, requestStatus: RequestStatus.ready));

  void setName(String? name) => emit(
    state.copyWith(name: name?.trim(), requestStatus: RequestStatus.ready),
  );

  // // If there is changes in the form before, then this method will not emit a new state.
  // void onFormChange() => state.requestStatus.isReady
  //     ? null
  //     : emit(state.copyWith(requestStatus: RequestStatus.ready));

  Future<Either<String, Tuple2<Salon, User>>> updateSalonInformation({
    String? salonName,
    PlaceGeometry? placeGeometry,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    Salon? updatedSalon = state.salon;
    User? updatedUser = state.user;
    String? errorMessage;
    MultipartFile? salonLogo;
    MultipartFile? commercialRegister;

    try {
      // Creating multipart file for salon logo and commercial register
      await Future.wait(<Future<MultipartFile>>[
        if (state.image != null)
          state.image!.createMultipartFile().then(
            (MultipartFile value) => salonLogo = value,
          ),
        if (state.commercialRegister != null)
          state.commercialRegister!.createMultipartFile().then(
            (MultipartFile value) => commercialRegister = value,
          ),
      ]);

      final NavigationCubit? navigationCubit =
          GetIt.I.isRegistered<NavigationCubit>()
          ? GetIt.I<NavigationCubit>()
          : null;
      final AppServices? appServices = GetIt.I.isRegistered<AppServices>()
          ? GetIt.I<AppServices>()
          : null;

      await Future.wait(<Future<void>>[
        // Updating salon information (name, image, location, commercial register)
        if (commercialRegister != null ||
            placeGeometry != null ||
            salonName != null ||
            salonLogo != null)
          _salonRepository
              .updateSalon(
                salonId: _salonId,
                name: salonName,
                placeGeometry: placeGeometry,
                salonLogo: salonLogo,
                commercialRegister: commercialRegister,
              )
              .then(
                (Either<ApiException, Salon> value) => value.fold(
                  (ApiException l) => errorMessage = l.message,
                  (Salon r) {
                    updatedSalon = currentSalon = r;

                    // Updating local data
                    appServices?.updateSalon(r);
                  },
                ),
              ),
      ]).then(
        (List<void> value) async => _userRepository.getCurrentUser().then(
          (
            Either<ApiException, Tuple2<Salon?, User>> value,
          ) => value.fold((ApiException l) {}, (Tuple2<Salon?, User> r) {
            updatedUser = currentUser = r.value2;
            updatedSalon = currentSalon = r.value1 ?? updatedSalon;

            // Update controller data
            appServices?.setUser(currentUser!);
            if (currentSalon != null) {
              appServices?.updateSalon(currentSalon!);
            }

            // If image updated successfully, then update the image in NavigationCubit
            if (state.image != null && navigationCubit != null) {
              navigationCubit.setUser(r.value2);
            }
          }),
        ),
      );

      if (errorMessage != null) {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.failure,
            salon: updatedSalon,
            user: updatedUser,
          ),
        );
        return Left<String, Tuple2<Salon, User>>(errorMessage!);
      } else {
        GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
          StaleKey.reservationManagement,
          StaleKey.purchasesManagement,
          StaleKey.home,
          StaleKey.settings,
        ]);
        emit(
          state.copyWith(
            requestStatus: RequestStatus.success,
            salon: updatedSalon,
            user: updatedUser,
            clearImage: true,
            clearCommercialRegister: true,
          ),
        );
        return Right<String, Tuple2<Salon, User>>(
          Tuple2<Salon, User>(updatedSalon!, updatedUser!),
        );
      }
    } catch (e, s) {
      logger.e('Error while updating salon', error: e, stackTrace: s);
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return Left<String, Tuple2<Salon, User>>(LocaleKeys.error_happened.tr());
    }
  }

  /// Update user data
  Future<Either<String, User>> updateUser({
    String? name,
    String? email,
    String? password,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    MultipartFile? userImage;

    // Creating multipart file for user image
    if (state.image != null) {
      userImage = await state.image!.createMultipartFile();
    }

    try {
      return await _userRepository
          .updateUser(
            userId: _userId,
            name: name,
            email: email,
            password: password,
            userImage: userImage,
          )
          .then(
            (Either<ApiException, User> value) => value.fold(
              (ApiException l) {
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                return Left<String, User>(l.message);
              },
              (User r) {
                // Updating local data
                currentUser = r;
                GetIt.I<AppServices>().user = r;

                GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
                  StaleKey.reservationManagement,
                  StaleKey.purchasesManagement,
                  StaleKey.home,
                  StaleKey.settings,
                ]);

                // If image updated successfully, then update the image in NavigationCubit
                if (state.image != null) {
                  final NavigationCubit? navigationCubit =
                      GetIt.I.isRegistered<NavigationCubit>()
                      ? GetIt.I<NavigationCubit>()
                      : null;
                  navigationCubit?.setUser(r);
                }

                emit(
                  state.copyWith(
                    requestStatus: RequestStatus.success,
                    user: r,
                    clearImage: true,
                    clearCommercialRegister: true,
                  ),
                );
                return Right<String, User>(r);
              },
            ),
          );
    } catch (e, s) {
      logger.e('Error while updating user', error: e, stackTrace: s);
      emit(state.copyWith(requestStatus: RequestStatus.failure));

      return Left<String, User>(LocaleKeys.error_happened.tr());
    }
  }

  /// Start the login process.
  /// return true if the login process is successful, otherwise return false.
  ///
  Future<Either<String, Map<String, dynamic>>> sendDeletingOtp() async {
    try {
      emit(state.copyWith(loginStatus: RequestStatus.loading));
      // Login user.
      return _userRepository
          .sendOtp(
            dialCode: state.user.dialCode ?? '',
            phoneNumber: state.user.phoneNumber ?? '',
          )
          .then(
            (Either<ApiException, Map<String, dynamic>> value) => value.fold(
              (ApiException l) {
                safeEmit(state.copyWith(loginStatus: RequestStatus.failure));
                return Left<String, Map<String, dynamic>>(l.message);
              },
              (Map<String, dynamic> data) {
                safeEmit(state.copyWith(loginStatus: RequestStatus.success));

                return Right<String, Map<String, dynamic>>(data);
              },
            ),
          );
    } catch (error) {
      safeEmit(state.copyWith(loginStatus: RequestStatus.failure));
      logger.e(error);
      return Left<String, Map<String, dynamic>>(LocaleKeys.error_happened.tr());
    }
  }
}
