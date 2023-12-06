abstract class SimpleState<T> {
  const SimpleState();
}

class InitialState<T> extends SimpleState<T> {
  const InitialState();
}

class LoadingState<T> extends SimpleState<T> {
  T? data;

  LoadingState(this.data);
}

class ErrorState<T> extends SimpleState<T> {
  final String errorMessage;

  const ErrorState(this.errorMessage);
}

class DataState<T> extends SimpleState<T> {
  final T data;

  const DataState(this.data);
}
