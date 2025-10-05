import 'package:equatable/equatable.dart';
import 'package:sharik_app_core/data/models/request_status.dart';

class SubscriptionsState extends Equatable {
  final RequestStatus webAuthStatus;

  const SubscriptionsState({this.webAuthStatus = RequestStatus.initial});

  SubscriptionsState copyWith({RequestStatus? webAuthStatus}) =>
      SubscriptionsState(webAuthStatus: webAuthStatus ?? this.webAuthStatus);

  @override
  List<Object?> get props => <Object?>[webAuthStatus];
}
