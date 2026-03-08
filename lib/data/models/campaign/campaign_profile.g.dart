// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'campaign_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AvailableCampaign _$AvailableCampaignFromJson(Map<String, dynamic> json) =>
    _AvailableCampaign(
      id: _stringFromDynamic(json['id']),
      name: json['name'] as String,
      description: json['description'] as String?,
      status: json['status'] as String?,
      countryCode: json['country_code'] as String?,
      startsAt: json['starts_at'] == null
          ? null
          : DateTime.parse(json['starts_at'] as String),
      endsAt: json['ends_at'] == null
          ? null
          : DateTime.parse(json['ends_at'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      categories: (json['categories'] as List<dynamic>?)
          ?.map((e) => CampaignCategory.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AvailableCampaignToJson(_AvailableCampaign instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'status': instance.status,
      'country_code': instance.countryCode,
      'starts_at': instance.startsAt?.toIso8601String(),
      'ends_at': instance.endsAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'categories': instance.categories,
    };

_CampaignBenefit _$CampaignBenefitFromJson(Map<String, dynamic> json) =>
    _CampaignBenefit(
      id: _stringFromDynamic(json['id']),
      campaignCategoryId: _stringFromDynamic(json['campaign_category_id']),
      benefitKey: json['benefit_key'] as String?,
      benefitValue: json['benefit_value'] as String?,
      description: json['description'] as String,
      isActive: json['is_active'] as bool,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$CampaignBenefitToJson(_CampaignBenefit instance) =>
    <String, dynamic>{
      'id': instance.id,
      'campaign_category_id': instance.campaignCategoryId,
      'benefit_key': instance.benefitKey,
      'benefit_value': instance.benefitValue,
      'description': instance.description,
      'is_active': instance.isActive,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

_CampaignCategory _$CampaignCategoryFromJson(Map<String, dynamic> json) =>
    _CampaignCategory(
      id: _stringFromDynamic(json['id']),
      campaignId: _stringFromDynamic(json['campaign_id']),
      name: json['name'] as String,
      discountType: json['discount_type'] as String,
      discountPercent: (json['discount_percent'] as num?)?.toDouble(),
      discountAmount: (json['discount_amount'] as num?)?.toDouble(),
      maxDiscountAmount: (json['max_discount_amount'] as num?)?.toDouble(),
      maxUsesPerCustomer: (json['max_uses_per_customer'] as num?)?.toInt(),
      maxUsesPerSalon: (json['max_uses_per_salon'] as num?)?.toInt(),
      countryCode: json['country_code'] as String?,
      currency: json['currency'] as String,
      isActive: json['is_active'] as bool,
      benefits: (json['benefits'] as List<dynamic>?)
          ?.map((e) => CampaignBenefit.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$CampaignCategoryToJson(_CampaignCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'campaign_id': instance.campaignId,
      'name': instance.name,
      'discount_type': instance.discountType,
      'discount_percent': instance.discountPercent,
      'discount_amount': instance.discountAmount,
      'max_discount_amount': instance.maxDiscountAmount,
      'max_uses_per_customer': instance.maxUsesPerCustomer,
      'max_uses_per_salon': instance.maxUsesPerSalon,
      'country_code': instance.countryCode,
      'currency': instance.currency,
      'is_active': instance.isActive,
      'benefits': instance.benefits,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

_CampaignProfile _$CampaignProfileFromJson(
  Map<String, dynamic> json,
) => _CampaignProfile(
  enabled: json['enabled'] as bool,
  type: $enumDecode(_$CampaignTypeEnumMap, json['type']),
  remainingTime: Duration(microseconds: (json['remainingTime'] as num).toInt()),
  totalDuration: Duration(microseconds: (json['totalDuration'] as num).toInt()),
  id: _nullableStringFromDynamic(json['id']),
  name: json['name'] as String?,
  description: json['description'] as String?,
  status: json['status'] as String?,
  countryCode: json['country_code'] as String?,
  startsAt: json['starts_at'] == null
      ? null
      : DateTime.parse(json['starts_at'] as String),
  endsAt: json['ends_at'] == null
      ? null
      : DateTime.parse(json['ends_at'] as String),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  selectedCategory: json['selected_category'] == null
      ? null
      : CampaignCategory.fromJson(
          json['selected_category'] as Map<String, dynamic>,
        ),
  campaignSalonId: _nullableStringFromDynamic(json['campaign_salon_id']),
  salonId: _nullableStringFromDynamic(json['salon_id']),
  organizationId: _nullableStringFromDynamic(json['organization_id']),
  campaignSalonStatus: json['campaign_salon_status'] as String?,
);

Map<String, dynamic> _$CampaignProfileToJson(_CampaignProfile instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'type': _$CampaignTypeEnumMap[instance.type]!,
      'remainingTime': instance.remainingTime.inMicroseconds,
      'totalDuration': instance.totalDuration.inMicroseconds,
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'status': instance.status,
      'country_code': instance.countryCode,
      'starts_at': instance.startsAt?.toIso8601String(),
      'ends_at': instance.endsAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'selected_category': instance.selectedCategory,
      'campaign_salon_id': instance.campaignSalonId,
      'salon_id': instance.salonId,
      'organization_id': instance.organizationId,
      'campaign_salon_status': instance.campaignSalonStatus,
    };

const _$CampaignTypeEnumMap = {
  CampaignType.premium: 100,
  CampaignType.standard: 50,
  CampaignType.basic: 25,
};

_CampaignMediaRequest _$CampaignMediaRequestFromJson(
  Map<String, dynamic> json,
) => _CampaignMediaRequest(
  id: _stringFromDynamic(json['id']),
  salonId: _stringFromDynamic(json['salon_id']),
  campaignId: _stringFromDynamic(json['campaign_id']),
  campaignCategoryId: _stringFromDynamic(json['campaign_category_id']),
  title: json['title'] as String?,
  description: json['description'] as String?,
  preferredContact: json['preferred_contact'] as String?,
  mobileCountryCode: json['mobile_country_code'] as String?,
  mobileNumber: json['mobile_number'] as String?,
  email: json['email'] as String?,
  note: json['notes'] as String?,
  status: $enumDecodeNullable(
    _$CampaignMediaRequestStatusEnumMap,
    json['status'],
    unknownValue: CampaignMediaRequestStatus.unknown,
  ),
  mediaUrl: json['promo_video_url'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  services: (json['services'] as List<dynamic>?)
      ?.map(
        (e) => CampaignMediaRequestService.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$CampaignMediaRequestToJson(
  _CampaignMediaRequest instance,
) => <String, dynamic>{
  'id': instance.id,
  'salon_id': instance.salonId,
  'campaign_id': instance.campaignId,
  'campaign_category_id': instance.campaignCategoryId,
  'title': instance.title,
  'description': instance.description,
  'preferred_contact': instance.preferredContact,
  'mobile_country_code': instance.mobileCountryCode,
  'mobile_number': instance.mobileNumber,
  'email': instance.email,
  'notes': instance.note,
  'status': _$CampaignMediaRequestStatusEnumMap[instance.status],
  'promo_video_url': instance.mediaUrl,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
  'services': instance.services,
};

const _$CampaignMediaRequestStatusEnumMap = {
  CampaignMediaRequestStatus.pending: 'pending',
  CampaignMediaRequestStatus.approved: 'completed',
  CampaignMediaRequestStatus.rejected: 'rejected',
  CampaignMediaRequestStatus.unknown: 'unknown',
};

_CampaignMediaRequestService _$CampaignMediaRequestServiceFromJson(
  Map<String, dynamic> json,
) => _CampaignMediaRequestService(
  id: _stringFromDynamic(json['id']),
  requestId: _stringFromDynamic(json['promo_video_request_id']),
  serviceId: _stringFromDynamic(json['service_id']),
  service: json['service'] as Map<String, dynamic>?,
  customServiceName: json['custom_service_name'] as String?,
  sortOrder: (json['sort_order'] as num?)?.toInt(),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$CampaignMediaRequestServiceToJson(
  _CampaignMediaRequestService instance,
) => <String, dynamic>{
  'id': instance.id,
  'promo_video_request_id': instance.requestId,
  'service_id': instance.serviceId,
  'service': instance.service,
  'custom_service_name': instance.customServiceName,
  'sort_order': instance.sortOrder,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
