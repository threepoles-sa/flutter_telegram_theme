import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'custom_auto_complete_text_field_state.dart';

class AutoCompleteTextFieldCubit extends Cubit<AutoCompleteTextFieldState> {
  AutoCompleteTextFieldCubit() : super(const AutoCompleteTextFieldState());

  void setErrorMessage(String? errorMessage) => emit(
        state.copyWith(
          errorMessage: errorMessage,
          clearErrorMessage: errorMessage == null,
        ),
      );
}
