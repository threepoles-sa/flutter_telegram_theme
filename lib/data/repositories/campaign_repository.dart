import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:three_poles_core_app/data.dart';
import 'package:three_poles_core_app/global.dart';

class CampaignRepository extends AbstractRepository {
  CampaignRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.userId,
  });

  Future<Either<ApiException, CampaignProfile>> getProfile({
    String? salonId,
  }) async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: Endpoints.campaign,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }

      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: Endpoints.campaign,
        headers: <String, dynamic>{
          if (salonId != null) AppStrings.xSalonIdHeader: salonId,
        },
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> payload =
            response.data['data'] as Map<String, dynamic>? ??
            response.data as Map<String, dynamic>;

        // API historically returned campaign under `campaign`.  newer
        // versions (and the sample payload above) embed the profile
        // inside `campaign_salon`; handle both transparently.
        Map<String, dynamic>? campaignJson =
            payload['campaign'] as Map<String, dynamic>?;
        campaignJson ??= payload['campaign_salon'] as Map<String, dynamic>?;
        final Map<String, dynamic> data = campaignJson ?? payload;

        final CampaignProfile profile = CampaignProfile.fromApiJson(data);
        return Right<ApiException, CampaignProfile>(profile);
      } else {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: Endpoints.campaign,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in getCampaignProfile:', error: e, stackTrace: s);
      return Left<ApiException, CampaignProfile>(e);
    } catch (e, s) {
      logger.e('Error in getCampaignProfile: ', error: e, stackTrace: s);
      return Left<ApiException, CampaignProfile>(
        UnknownException(
          url: Endpoints.campaign,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Retrieve list of campaigns available for the salon.
  Future<Either<ApiException, List<AvailableCampaign>>>
  getAvailableCampaigns() async {
    final String endpoint = '/campaigns';
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return Left<ApiException, List<AvailableCampaign>>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }

      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: endpoint,
      );

      if (response.isSuccessful && response.data != null) {
        final List<dynamic> list =
            response.data['data'] as List<dynamic>? ?? <dynamic>[];
        final List<AvailableCampaign> campaigns = list
            .map((e) => AvailableCampaign.fromJson(e as Map<String, dynamic>))
            .toList();
        return Right<ApiException, List<AvailableCampaign>>(campaigns);
      } else {
        return Left<ApiException, List<AvailableCampaign>>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in getAvailableCampaigns:', error: e, stackTrace: s);
      return Left<ApiException, List<AvailableCampaign>>(e);
    } catch (e, s) {
      logger.e('Error in getAvailableCampaigns: ', error: e, stackTrace: s);
      return Left<ApiException, List<AvailableCampaign>>(
        UnknownException(
          url: endpoint,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Convenience: cancel campaign (set enabled = false)
  Future<Either<ApiException, CampaignProfile>> cancelCampaign(
    String campaignSalonId,
  ) async {
    final String endpoint = '${Endpoints.campaign}/cancel';
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }

      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, String>{'campaign_salon_id': campaignSalonId},
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> payload =
            response.data['data'] as Map<String, dynamic>? ??
            response.data as Map<String, dynamic>;
        final Map<String, dynamic>? campaignJson =
            payload['campaign'] as Map<String, dynamic>?;
        final Map<String, dynamic> data = campaignJson ?? payload;

        final CampaignProfile updated = CampaignProfile.fromApiJson(data);
        return Right<ApiException, CampaignProfile>(updated);
      } else {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in cancelCampaign:', error: e, stackTrace: s);
      return Left<ApiException, CampaignProfile>(e);
    } catch (e, s) {
      logger.e('Error in cancelCampaign: ', error: e, stackTrace: s);
      return Left<ApiException, CampaignProfile>(
        UnknownException(
          url: endpoint,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Subscribe to a specific campaign category (by id).
  /// This is a dedicated endpoint to enable and select a category.
  Future<Either<ApiException, CampaignProfile>> subscribeToCategory({
    required String campaignId,
    required String categoryId,
    String? salonId,
    String? cityId,
    String? districtId,
  }) async {
    final String endpoint = '${Endpoints.campaign}/join';

    // return Right<ApiException, CampaignProfile>(CampaignProfile(
    //   id: 'mock',
    //   enabled: true,
    //   type: .premium,
    //   remainingTime: const Duration(days: 30),
    //   totalDuration: const Duration(days: 30),
    // ));

    // return Left<ApiException, CampaignProfile>(
    //   UnknownException(
    //     url: endpoint,
    //     message: 'Subscription is disabled in demo',
    //   ),
    // );

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }

      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: endpoint,
        headers: <String, dynamic>{
          if (salonId != null) AppStrings.xSalonIdHeader: salonId,
        },
        body: <String, String>{
          'campaign_id': campaignId,
          'campaign_category_id': categoryId,
          if (cityId != null) 'city_id': cityId,
          if (districtId != null) 'district_id': districtId,
        },
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> payload =
            response.data['data'] as Map<String, dynamic>? ??
            response.data as Map<String, dynamic>;
        final Map<String, dynamic>? campaignJson =
            payload['campaign'] as Map<String, dynamic>?;
        final Map<String, dynamic> data = campaignJson ?? payload;

        final CampaignProfile updated = CampaignProfile.fromApiJson(data);
        return Right<ApiException, CampaignProfile>(updated);
      } else {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in subscribeToCategory:', error: e, stackTrace: s);
      return Left<ApiException, CampaignProfile>(e);
    } catch (e, s) {
      logger.e('Error in subscribeToCategory: ', error: e, stackTrace: s);
      return Left<ApiException, CampaignProfile>(
        UnknownException(
          url: endpoint,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Fetch the current promotional media request for the enrolled campaign.
  /// Returns null on 404 (no request yet).
  Future<Either<ApiException, CampaignMediaRequest?>> getMediaRequest() async {
    final String endpoint = '${Endpoints.campaign}/promos/requests';
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return Left<ApiException, CampaignMediaRequest?>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }

      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: endpoint,
      );

      if (response.statusCode == 404 ||
          response.data == null ||
          (response.data is Map<String, dynamic> &&
              response.data['data'] == null)) {
        return const Right<ApiException, CampaignMediaRequest?>(null);
      }

      if (response.isSuccessful) {
        final Map<String, dynamic> payload =
            response.data['data'] as Map<String, dynamic>? ??
            response.data as Map<String, dynamic>;
        final CampaignMediaRequest req = CampaignMediaRequest.fromJson(payload);
        return Right<ApiException, CampaignMediaRequest?>(req);
      } else {
        return Left<ApiException, CampaignMediaRequest?>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in getMediaRequest:', error: e, stackTrace: s);
      return Left<ApiException, CampaignMediaRequest?>(e);
    } catch (e, s) {
      logger.e('Error in getMediaRequest:', error: e, stackTrace: s);
      return Left<ApiException, CampaignMediaRequest?>(
        UnknownException(
          url: endpoint,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Submit a promotional media request with a note.
  ///
  /// Parameters:
  /// - [note]: Required note to accompany the media request.
  /// - [dialCode]: Optional country dial code for contact number (e.g. "966").
  /// - [phoneNumber]: Optional phone number for contact.
  /// - [email]: Optional email address for contact.
  /// - [preferredContactMethod]: Optional preferred contact method (e.g. "phone" or "whatsapp").
  /// - [serviceIds]: Optional salon service ids to highlight in the promo.
  /// - [packageIds]: Optional package ids to highlight in the promo.
  Future<Either<ApiException, CampaignMediaRequest>> createMediaRequest({
    required String note,
    required List<Service> services,
    String? dialCode,
    String? phoneNumber,
    String? email,
    String? preferredContactMethod,
  }) async {
    final String endpoint = '${Endpoints.campaign}/promos/requests';
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return Left<ApiException, CampaignMediaRequest>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }

      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: jsonEncode(<String, dynamic>{
          'notes': note,
          if (dialCode != null) 'dial_code': dialCode,
          if (phoneNumber != null) 'phone_number': phoneNumber,
          if (email != null) 'email': email,
          if (preferredContactMethod != null)
            'preferred_contact_method': preferredContactMethod,
          if (services.isNotEmpty)
            'services': services
                .map(
                  (Service s) => <String, Object>{
                    'service_id': s.id,
                    'custom_service_name': s.name,
                    'sort_order': services.indexOf(s),
                  },
                )
                .toList(),
          // if (packageIds.isNotEmpty) 'packageIds': packageIds,
        }),
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> payload =
            response.data['data'] as Map<String, dynamic>? ??
            response.data as Map<String, dynamic>;
        final CampaignMediaRequest req = CampaignMediaRequest.fromJson(payload);
        return Right<ApiException, CampaignMediaRequest>(req);
      } else {
        return Left<ApiException, CampaignMediaRequest>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in createMediaRequest:', error: e, stackTrace: s);
      return Left<ApiException, CampaignMediaRequest>(e);
    } catch (e, s) {
      logger.e('Error in createMediaRequest:', error: e, stackTrace: s);
      return Left<ApiException, CampaignMediaRequest>(
        UnknownException(
          url: endpoint,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Change selected campaign category (by id) on server
  Future<Either<ApiException, CampaignProfile>> changeCampaignCategory(
    String categoryId,
  ) async {
    final String endpoint = '${Endpoints.campaign}/categories/switch';

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }

      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, String>{'campaign_category_id': categoryId},
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> payload =
            response.data['data'] as Map<String, dynamic>? ??
            response.data as Map<String, dynamic>;
        final Map<String, dynamic>? campaignJson =
            payload['campaign'] as Map<String, dynamic>?;
        final Map<String, dynamic> data = campaignJson ?? payload;

        final CampaignProfile updated = CampaignProfile.fromApiJson(data);
        return Right<ApiException, CampaignProfile>(updated);
      } else {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in changeCampaignCategory:', error: e, stackTrace: s);
      return Left<ApiException, CampaignProfile>(e);
    } catch (e, s) {
      logger.e('Error in changeCampaignCategory: ', error: e, stackTrace: s);
      return Left<ApiException, CampaignProfile>(
        UnknownException(
          url: endpoint,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }
}
