part of 'borderless_text_field_cubit.dart';

class BorderlessTextFieldState extends Equatable {
  final String? errorMessage;

  const BorderlessTextFieldState({
    this.errorMessage,
  });

  BorderlessTextFieldState copyWith({
    String? errorMessage,
    bool clearErrorMessage = false,
  }) =>
      BorderlessTextFieldState(
        errorMessage:
            clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => <Object?>[
        errorMessage,
      ];
}
