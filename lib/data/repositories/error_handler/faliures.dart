import 'package:equatable/equatable.dart';

class Failure extends Equatable {
  final String message;

  const Failure({required this.message});
  @override
  List<Object?> get props => <Object?>[message];
}

class ServerFailure extends Failure {
  const ServerFailure({required super.message});
} // for remote data

class EmptyFailure extends Failure {
  const EmptyFailure() : super(message: '');
} // for remote data

class LocationFailure extends Failure {
  const LocationFailure({required super.message});
} // for location failures
