part of 'custom_auto_complete_text_field_cubit.dart';

class AutoCompleteTextFieldState extends Equatable {
  final String? errorMessage;

  const AutoCompleteTextFieldState({
    this.errorMessage,
  });

  AutoCompleteTextFieldState copyWith({
    String? errorMessage,
    bool clearErrorMessage = false,
  }) =>
      AutoCompleteTextFieldState(
        errorMessage:
            clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => <Object?>[
        errorMessage,
      ];
}
