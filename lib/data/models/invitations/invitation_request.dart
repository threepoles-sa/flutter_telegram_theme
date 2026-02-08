import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';

part '../freezed/invitations/invitation_request.freezed.dart';

part 'invitation_request.g.dart';

enum InvitationType {
  salonToUser,
  userToSalon,
}

enum InvitationStatus {
  pending,
  accepted,
  rejected,
  cancelled,
}

@freezed
abstract class InvitationRequest with _$InvitationRequest {
  const factory InvitationRequest({
    String? id,
    /// Is the invitation sent by salon or user
    @Default(InvitationType.salonToUser) InvitationType type,
    Salon? salon,
    User? user,
    @Default(InvitationStatus.pending) InvitationStatus status,
  }) = _InvitationRequest;

  const InvitationRequest._();

  factory InvitationRequest.fromJson(Map<String, Object?> json) =>
      _$InvitationRequestFromJson(json);
}
