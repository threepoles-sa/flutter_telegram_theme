part of 'invitation_cubit.dart';

class InvitationState extends Equatable {
  final RequestStatus status;
  final String url;
  final List<String> benefits;
  final String? errorMessage;

  const InvitationState({
    this.status = RequestStatus.initial,
    this.url = AppStrings.invitationUrl,
    this.benefits = const <String>[],
    this.errorMessage,
  });

  InvitationState copyWith({
    RequestStatus? status,
    String? url,
    List<String>? benefits,
    String? errorMessage,
  }) => InvitationState(
    status: status ?? this.status,
    url: url ?? this.url,
    benefits: benefits ?? this.benefits,
    errorMessage: errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => <Object?>[status, url, benefits, errorMessage];
}
