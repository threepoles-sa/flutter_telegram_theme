part of 'invitation_cubit.dart';

class InvitationState extends Equatable {
  final RequestStatus status;
  final InvitationModel invitationModel;
  final String? errorMessage;

  const InvitationState({
    required this.invitationModel,
    this.status = RequestStatus.initial,
    this.errorMessage,
  });

  InvitationState copyWith({
    RequestStatus? status,
    InvitationModel? invitationModel,
    String? errorMessage,
  }) => InvitationState(
    status: status ?? this.status,
    invitationModel: invitationModel ?? this.invitationModel,
    errorMessage: errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => <Object?>[status, invitationModel, errorMessage];
}
