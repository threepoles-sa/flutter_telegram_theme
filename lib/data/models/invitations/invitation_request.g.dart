// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InvitationRequest _$InvitationRequestFromJson(Map<String, dynamic> json) =>
    _InvitationRequest(
      id: json['id'] as String?,
      code: json['code'] as String?,
      type:
          $enumDecodeNullable(_$InvitationTypeEnumMap, json['type']) ??
          InvitationType.salonToUser,
      salon: json['salon'] == null
          ? null
          : Salon.fromJson(json['salon'] as Map<String, dynamic>),
      user: json['user'] == null
          ? null
          : User.fromJson(json['user'] as Map<String, dynamic>),
      status:
          $enumDecodeNullable(_$InvitationStatusEnumMap, json['status']) ??
          InvitationStatus.pending,
    );

Map<String, dynamic> _$InvitationRequestToJson(_InvitationRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'type': _$InvitationTypeEnumMap[instance.type]!,
      'salon': instance.salon,
      'user': instance.user,
      'status': _$InvitationStatusEnumMap[instance.status]!,
    };

const _$InvitationTypeEnumMap = {
  InvitationType.salonToUser: 'salonToUser',
  InvitationType.userToSalon: 'userToSalon',
};

const _$InvitationStatusEnumMap = {
  InvitationStatus.pending: 'pending',
  InvitationStatus.accepted: 'accepted',
  InvitationStatus.rejected: 'rejected',
  InvitationStatus.cancelled: 'cancelled',
};
