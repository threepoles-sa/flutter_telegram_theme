import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'borderless_text_field_state.dart';

class BorderlessTextFieldCubit extends Cubit<BorderlessTextFieldState> {
  BorderlessTextFieldCubit() : super(const BorderlessTextFieldState());

  void setErrorMessage(String? errorMessage) => emit(
        state.copyWith(
          errorMessage: errorMessage,
          clearErrorMessage: errorMessage == null,
        ),
      );
}
