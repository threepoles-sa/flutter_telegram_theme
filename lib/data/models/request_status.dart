/// This code defines two enums: [RequestStatus] and [RequestType].
/// [RequestStatus] represents the status of a request, with possible values:
///   - [initial]: Represents the initial state of a request.
///   - [loading]: Represents the state when a request is being loaded.
///   - [success]: Represents the state when a request is successful.
///   - [failure]: Represents the state when a request fails.
///   - [ready]: Represents the state when a request is ready to be executed.
/// It also provides helper methods to check the current status of a request.
///
enum RequestStatus {
  initial,
  loading,
  success,
  failure,

  ready;

  bool get isLoading => this == RequestStatus.loading;

  bool get isInitializing => this == RequestStatus.initial;

  bool get isSuccess => this == RequestStatus.success;

  bool get isFailure => this == RequestStatus.failure;

  bool get isReady => this == RequestStatus.ready;
}

/// [RequestType] represents the type of a request, with possible values:
///   - [initial]: Represents the initial type of a request.
///   - [reloading]: Represents the type when a request is being reloaded.
/// It also provides helper methods to check the current type of a request.
///
enum RequestType {
  initial,
  reloading;

  bool get isInitializing => this == RequestType.initial;

  bool get isReloading => this == RequestType.reloading;
}
