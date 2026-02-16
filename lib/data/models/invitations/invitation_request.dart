import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';

part '../freezed/invitations/invitation_request.freezed.dart';

part 'invitation_request.g.dart';

enum InvitationType { salonToUser, userToSalon }

enum InvitationStatus { pending, accepted, rejected, cancelled }

@freezed
abstract class InvitationRequest with _$InvitationRequest {
  const factory InvitationRequest({
    String? id,
    String? code,

    /// Is the invitation sent by salon or user
    @Default(InvitationType.salonToUser) InvitationType type,
    Salon? salon,
    User? user,
    @Default(InvitationStatus.pending) InvitationStatus status,
  }) = _InvitationRequest;

  const InvitationRequest._();

  factory InvitationRequest.fromJson(Map<String, Object?> json) =>
      _$InvitationRequestFromJson(json);

  /// Create an [InvitationRequest] from an API response node that follows the
  /// JSON:API-like structure such as:
  /// {
  ///   "type": "invitations",
  ///   "id": "1",
  ///   "attributes": { ... }
  /// }
  factory InvitationRequest.fromResponse(Map<String, dynamic> response) {
    final Map<String, dynamic>? attributes =
        (response['attributes'] as Map<String, dynamic>?) ??
        (response['data'] is Map
            ? (response['data'] as Map)['attributes'] as Map<String, dynamic>?
            : null);

    final String? id =
        response['id']?.toString() ?? attributes?['id']?.toString();

    final Map<String, dynamic>? salonJson =
        attributes?['salon'] as Map<String, dynamic>?;
    final Map<String, dynamic>? userJson =
        attributes?['user'] as Map<String, dynamic>?;

    // Extract invitation code (supports multiple possible keys returned by API)
    final String? code =
        attributes?['private_url']?.toString() ??
        attributes?['code']?.toString() ??
        attributes?['invitation_code']?.toString() ??
        attributes?['invite_code']?.toString() ??
        attributes?['user_code']?.toString();

    // Map status string to InvitationStatus enum
    InvitationStatus status = InvitationStatus.pending;
    final String? statusStr = (attributes?['status'] as String?)?.toLowerCase();
    switch (statusStr) {
      case 'accepted':
        status = InvitationStatus.accepted;
        break;
      case 'rejected':
        status = InvitationStatus.rejected;
        break;
      case 'cancelled':
      case 'canceled':
        status = InvitationStatus.cancelled;
        break;
      case 'pending':
      default:
        status = InvitationStatus.pending;
    }

    // Heuristic for type: if attributes['user_id'] is present and attributes['salon_id'] is present
    // we assume it's a salon->user invitation (salonToUser). If the API provides an explicit
    // direction in attributes['direction'] or attributes['type'] we could use it here.
    InvitationType type = InvitationType.salonToUser;
    final String? typeStr = (attributes?['type'] as String?)?.toLowerCase();
    if (typeStr != null) {
      if (typeStr.contains('user') && typeStr.contains('salon')) {
        // ambiguous, keep default
      } else if (typeStr.contains('user')) {
        type = InvitationType.userToSalon;
      } else if (typeStr.contains('salon')) {
        type = InvitationType.salonToUser;
      } else if (typeStr == 'invitation') {
        type = InvitationType.salonToUser;
      }
    }

    return InvitationRequest(
      id: id,
      code: code,
      type: type,
      salon: salonJson != null ? Salon.fromResponse(salonJson) : null,
      user: userJson != null ? User.fromResponse(userJson) : null,
      status: status,
    );
  }
}
