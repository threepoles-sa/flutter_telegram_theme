import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:salon_template/helper/phone_field_helper.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

part 'public_registration_state.dart';

class PublicRegistrationCubit extends Cubit<PublicRegistrationState> {
  final UserRepository _userRepository;

  PublicRegistrationCubit(this._userRepository)
    : super(
        PublicRegistrationState(
          selectedCountry: CountryHelper.getInitialPhoneCountry(),
        ),
      );

  void setName(String? name) {
    final String? input = name?.trim();
    emit(
      state.copyWith(
        name: input,
        requestStatus: (input == null || input.isBlank)
            ? RequestStatus.initial
            : RequestStatus.ready,
      ),
    );
  }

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

  void setEmail(String? email) {
    final String input = email?.trim() ?? '';
    emit(state.copyWith(email: input));
  }

  void setAverageServiceTime(String? value) {
    final String input = value?.trim() ?? '';
    emit(
      state.copyWith(
        averageServiceTime: input,
        requestStatus: input.isBlank
            ? RequestStatus.initial
            : RequestStatus.ready,
      ),
    );
  }

  void onChangeNationality(String countryCode) => emit(
    state.copyWith(national: countryCode, requestStatus: RequestStatus.ready),
  );

  void updateRoles(List<UserRole> roles) =>
      emit(state.copyWith(selectedRoles: roles));

  void setSelectedCountry(Country country) =>
      emit(state.copyWith(selectedCountry: country));

  void imageChanged(PlatformFile? image) =>
      emit(state.copyWith(image: image, requestStatus: RequestStatus.ready));

  void updateCurrentFocusNode(String? node) => emit(
    state.copyWith(currentFocusNode: node, clearCurrentFocusNode: node == null),
  );

  Future<Either<ApiException, User>> registerByPublicURL({
    required String salonCode,
    required User user,
    PlatformFile? image,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    final MultipartFile? multipartImage = image != null
        ? await image.createMultipartFile()
        : null;

    final Either<ApiException, User> result = await _userRepository
        .createUserByPublicURL(
          url: salonCode,
          user: user,
          image: multipartImage,
        );

    result.fold(
      (ApiException l) =>
          emit(state.copyWith(requestStatus: RequestStatus.failure)),
      (User r) => emit(state.copyWith(requestStatus: RequestStatus.success)),
    );

    return result;
  }
}
