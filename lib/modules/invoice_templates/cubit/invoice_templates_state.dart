part of 'invoice_templates_cubit.dart';

class InvoiceTemplatesState extends Equatable {
  const InvoiceTemplatesState({
    this.status = RequestStatus.initial,
    this.errorMessage,
  });

  final RequestStatus status;
  final String? errorMessage;

  InvoiceTemplatesState copyWith({
    RequestStatus? status,
    String? errorMessage,
  }) => InvoiceTemplatesState(
    status: status ?? this.status,
    errorMessage: errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => <Object?>[status, errorMessage];
}
