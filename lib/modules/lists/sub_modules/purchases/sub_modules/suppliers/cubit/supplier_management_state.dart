part of 'supplier_management_cubit.dart';

class SupplierManagementState extends Equatable {
  final QueryList<Supplier> suppliers;
  final RequestStatus requestStatus;
  final bool isLoadingMore;
  final String? errorMessage;

  const SupplierManagementState({
    this.suppliers = const QueryList<Supplier>(data: <Supplier>[]),
    this.requestStatus = RequestStatus.initial,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  SupplierManagementState copyWith({
    QueryList<Supplier>? suppliers,
    RequestStatus? requestStatus,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
  }) => SupplierManagementState(
    suppliers: suppliers ?? this.suppliers,
    requestStatus: requestStatus ?? this.requestStatus,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => <Object?>[
    suppliers,
    requestStatus,
    isLoadingMore,
    errorMessage,
  ];
}
