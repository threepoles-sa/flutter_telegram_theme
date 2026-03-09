part of 'services_bulk_editing_cubit.dart';

class ServicesBulkEditingState extends Equatable {
  final RequestStatus requestStatus;
  final String? errorMessage;
  final List<BulkEditableService>? serviceDrafts;
  final List<BulkEditablePackage>? packageDrafts;

  static const Object _unset = Object();

  const ServicesBulkEditingState({
    this.requestStatus = RequestStatus.initial,
    this.errorMessage,
    this.serviceDrafts,
    this.packageDrafts,
  });

  ServicesBulkEditingState copyWith({
    RequestStatus? requestStatus,
    String? errorMessage,
    Object? serviceDrafts = _unset,
    Object? packageDrafts = _unset,
  }) => ServicesBulkEditingState(
    requestStatus: requestStatus ?? this.requestStatus,
    errorMessage: errorMessage,
    serviceDrafts: identical(serviceDrafts, _unset)
        ? this.serviceDrafts
        : serviceDrafts as List<BulkEditableService>?,
    packageDrafts: identical(packageDrafts, _unset)
        ? this.packageDrafts
        : packageDrafts as List<BulkEditablePackage>?,
  );

  @override
  List<Object?> get props => <Object?>[
    requestStatus,
    errorMessage,
    serviceDrafts,
    packageDrafts,
  ];
}
