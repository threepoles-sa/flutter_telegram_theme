enum RequestStatus {
  initial,
  loading,
  success,
  failure;

  bool get isLoading => this == RequestStatus.loading;

  bool get isInitializing => this == RequestStatus.initial;

  bool get isSuccess => this == RequestStatus.success;

  bool get isFailure => this == RequestStatus.failure;
}

enum RequestType {
  initial,
  reloading;

  bool get isInitializing => this == RequestType.initial;

  bool get isReloading => this == RequestType.reloading;
}
