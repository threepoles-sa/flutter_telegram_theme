part of 'custom_templates_cubit.dart';

class CustomTemplatesState extends Equatable {
  const CustomTemplatesState({
    this.status = RequestStatus.initial,
    this.errorMessage,
  });

  final RequestStatus status;
  final String? errorMessage;

  CustomTemplatesState copyWith({
    RequestStatus? status,
    String? errorMessage,
  }) => CustomTemplatesState(
    status: status ?? this.status,
    errorMessage: errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => <Object?>[status, errorMessage];
}
