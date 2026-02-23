part of 'services_bulk_editing_cubit.dart';

class ServicesBulkEditingState extends Equatable {
  final RequestStatus requestStatus;
  final String? errorMessage;
  final List<BulkEditableService> serviceDrafts;
  final List<BulkEditablePackage> packageDrafts;

  const ServicesBulkEditingState({
    this.requestStatus = RequestStatus.initial,
    this.errorMessage,
    this.serviceDrafts = const <BulkEditableService>[],
    this.packageDrafts = const <BulkEditablePackage>[],
  });

  ServicesBulkEditingState copyWith({
    RequestStatus? requestStatus,
    String? errorMessage,
    List<BulkEditableService>? serviceDrafts,
    List<BulkEditablePackage>? packageDrafts,
  }) => ServicesBulkEditingState(
    requestStatus: requestStatus ?? this.requestStatus,
    errorMessage: errorMessage,
    serviceDrafts: serviceDrafts ?? this.serviceDrafts,
    packageDrafts: packageDrafts ?? this.packageDrafts,
  );

  @override
  List<Object?> get props => <Object?>[
    requestStatus,
    errorMessage,
    serviceDrafts,
    packageDrafts,
  ];
}
