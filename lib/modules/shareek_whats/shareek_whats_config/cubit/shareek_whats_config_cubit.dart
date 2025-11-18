
import 'package:country_picker/country_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:salon_template/modules/shareek_whats/shareek_whats_config/cubit/shareek_whats_config_state.dart';

/// Host-side cubit to manage the ShareekWhats configuration form (dial code, phone input, loading flag).
class ShareekWhatsConfigCubit extends Cubit<ShareekWhatsConfigState> {
  ShareekWhatsConfigCubit()
    : super(
        ShareekWhatsConfigState(
          selectedCountry: CountryHelper.getInitialPhoneCountry(),
        ),
      );

  void setSelectedCountry(Country country) {
    emit(state.copyWith(selectedCountry: country));
  }

  void validatePhoneNumber(String value) {
    emit(state.copyWith(phoneNumber: value));
  }

  void clearPhoneNumber() {
    emit(state.copyWith(phoneNumber: ''));
  }

  void setLoading(bool v) => emit(state.copyWith(isLoading: v));
}
