import 'package:equatable/equatable.dart';

class SimpleEvent<T> extends Equatable {
  final T state;

  const SimpleEvent(this.state);

  @override
  List<T?> get props => <T?>[state];
}
