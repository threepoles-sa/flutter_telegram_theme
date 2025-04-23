import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get_it/get_it.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;

part 'account_information_state.dart';

class AccountInformationCubit extends Cubit<AccountInformationState> {
  final SalonRepository _salonRepository;
  final UserRepository _userRepository;
  final String _salonId;
  final String _userId;

  AccountInformationCubit(
    this._salonRepository,
    this._userRepository,
    this._salonId,
    this._userId, {
    required User user,
    Salon? salon,
  }) : super(
          AccountInformationState(
            user: user,
            salon: salon,
            name: user.role.isAdmin ? salon?.name ?? '' : user.name,
            phoneNumber: user.phoneNumber,
            email: user.email,
            placeGeometry: user.role.isAdmin ? salon?.placeGeometry : null,
            requestStatus: RequestStatus.initial,
            selectedCountry:
                CountryParser.tryParsePhoneCode(user.dialCode ?? '') ??
                    Country.parse(
                      DeviceHelper.getCurrentLocale()?.countryCode ?? 'SA',
                    ),
          ),
        );

  /// Update address
  ///
  /// param:
  /// - [Placemark] address
  /// - [PlaceGeometry] placeGeometry
  void addressChanged({
    required Placemark placemark,
    required PlaceGeometry placeGeometry,
    bool initial = false,
  }) =>
      emit(
        state.copyWith(
          placemark: placemark,
          placeGeometry: placeGeometry,
          requestStatus: initial ? null : RequestStatus.ready,
        ),
      );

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
        state.copyWith(
          phoneNumber: input,
          requestStatus: RequestStatus.ready,
        ),
      );
    }
  }

  /// Validate email address
  void setEmail(String? email) {
    final String input = email?.trim() ?? '';

    if (input.isEmail) {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.ready,
          email: input,
        ),
      );
    } else {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.initial,
          email: input,
        ),
      );
    }
  }

  /// Validate password
  void validatePassword(String? password) {
    if (password == null ||
        password.length < 6 ||
        password.contains(RegExp(r'\s'))) {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.initial,
        ),
      );
    } else {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.ready,
        ),
      );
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
  ) =>
      emit(
        state.copyWith(
          clearCommercialRegister: commercialRegister == null,
          commercialRegister: commercialRegister,
          isPickedRegisterPhoto: isPickedRegisterPhoto,
          requestStatus: RequestStatus.ready,
        ),
      );

  /// Load image
  ///
  void imageChanged(PlatformFile? image) => emit(
        state.copyWith(
          image: image,
          requestStatus: RequestStatus.ready,
        ),
      );

  void setSelectedCountry(Country? country) =>
      emit(state.copyWith(selectedCountry: country));

  void setName(String? name) => emit(
        state.copyWith(
          name: name?.trim(),
          requestStatus: RequestStatus.ready,
        ),
      );

  // // If there is changes in the form before, then this method will not emit a new state.
  // void onFormChange() => state.requestStatus.isReady
  //     ? null
  //     : emit(state.copyWith(requestStatus: RequestStatus.ready));

  Future<Either<String, Salon>> updateSalonInformation({
    String? salonName,
    String? phoneNumber,
    PlaceGeometry? placeGeometry,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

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

      return await _salonRepository
          .updateSalon(
            salonId: _salonId,
            name: salonName,
            phoneNumber: phoneNumber,
            placeGeometry: placeGeometry,
            salonLogo: salonLogo,
            commercialRegister: commercialRegister,
          )
          .then(
            (Either<ApiException, Salon> value) => value.fold(
              (ApiException l) {
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                return Left<String, Salon>(l.message);
              },
              (Salon r) {
                emit(
                  state.copyWith(
                    requestStatus: RequestStatus.success,
                    salon: r,
                  ),
                );

                // Updating local data
                GetIt.I<AppServices>().updateSalon(r);
                return Right<String, Salon>(r);
              },
            ),
          );
    } catch (e, s) {
      logger.e('Error while updating salon', error: e, stackTrace: s);
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return Left<String, Salon>(LocaleKeys.error_happend.tr());
    }
  }

  /// Update user data
  Future<Either<String, User>> updateUser({
    String? phoneNumber,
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
            phoneNumber: phoneNumber,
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
                emit(
                  state.copyWith(
                    requestStatus: RequestStatus.success,
                    user: r,
                  ),
                );

                // Updating local data
                GetIt.I<AppServices>().user = r;
                return Right<String, User>(r);
              },
            ),
          );
    } catch (e, s) {
      logger.e('Error while updating user', error: e, stackTrace: s);
      emit(state.copyWith(requestStatus: RequestStatus.failure));

      return Left<String, User>(LocaleKeys.error_happend.tr());
    }
  }
}
