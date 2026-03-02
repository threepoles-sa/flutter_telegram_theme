import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:three_poles_core_app/data.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:easy_localization/easy_localization.dart';

class CampaignRepository extends AbstractRepository {
  CampaignRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.userId,
  });

  Future<Either<ApiException, CampaignProfile>> getProfile() async {
    // DEBUG: return dummy data for testing (remove this block to hit network)
    return Right<ApiException, CampaignProfile>(
      CampaignProfile(
        enabled: true,
        type: CampaignType.basic,
        remainingTime: const Duration(hours: 2),
        totalDuration: const Duration(hours: 24),
      ),
    );

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: Endpoints.campaignProfile,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }

      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: Endpoints.campaignProfile,
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> data =
            response.data['data'] as Map<String, dynamic>? ??
            response.data as Map<String, dynamic>;

        final CampaignProfile profile = CampaignProfile.fromJson(data);
        return Right<ApiException, CampaignProfile>(profile);
      } else {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: Endpoints.campaignProfile,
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
          url: Endpoints.campaignProfile,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Update campaign profile on server
  Future<Either<ApiException, CampaignProfile>> updateProfile(
    CampaignProfile profile,
  ) async {
    // DEBUG: return passed profile immediately for testing
    return Right<ApiException, CampaignProfile>(profile);

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: Endpoints.campaignProfile,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }

      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: Endpoints.campaignProfile,
        body: profile.toJson(),
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> data =
            response.data['data'] as Map<String, dynamic>? ??
            response.data as Map<String, dynamic>;

        final CampaignProfile updated = CampaignProfile.fromJson(data);
        return Right<ApiException, CampaignProfile>(updated);
      } else {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: Endpoints.campaignProfile,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in updateCampaignProfile:', error: e, stackTrace: s);
      return Left<ApiException, CampaignProfile>(e);
    } catch (e, s) {
      logger.e('Error in updateCampaignProfile: ', error: e, stackTrace: s);
      return Left<ApiException, CampaignProfile>(
        UnknownException(
          url: Endpoints.campaignProfile,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Convenience: cancel campaign (set enabled = false)
  Future<Either<ApiException, CampaignProfile>> cancelCampaign() async {
    // DEBUG: simulate cancellation by returning dummy disabled profile
    return Right<ApiException, CampaignProfile>(
      CampaignProfile(
        enabled: false,
        type: CampaignType.basic,
        remainingTime: Duration.zero,
        totalDuration: const Duration(hours: 24),
      ),
    );

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: Endpoints.campaignProfile,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }

      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: Endpoints.campaignProfile,
        body: {'enabled': false},
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> data =
            response.data['data'] as Map<String, dynamic>? ??
            response.data as Map<String, dynamic>;

        final CampaignProfile updated = CampaignProfile.fromJson(data);
        return Right<ApiException, CampaignProfile>(updated);
      } else {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: Endpoints.campaignProfile,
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
          url: Endpoints.campaignProfile,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Change campaign type on server
  Future<Either<ApiException, CampaignProfile>> changeCampaignType(
    CampaignType type,
  ) async {
    // DEBUG: return profile with requested type
    return Right<ApiException, CampaignProfile>(
      CampaignProfile(
        enabled: true,
        type: type,
        remainingTime: const Duration(hours: 12),
        totalDuration: const Duration(hours: 24),
      ),
    );

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: Endpoints.campaignProfile,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }

      int numericType;
      switch (type) {
        case CampaignType.premium:
          numericType = 100;
          break;
        case CampaignType.standard:
          numericType = 50;
          break;
        case CampaignType.basic:
          numericType = 25;
          break;
      }

      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: Endpoints.campaignProfile,
        body: {'type': numericType},
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> data =
            response.data['data'] as Map<String, dynamic>? ??
            response.data as Map<String, dynamic>;

        final CampaignProfile updated = CampaignProfile.fromJson(data);
        return Right<ApiException, CampaignProfile>(updated);
      } else {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: Endpoints.campaignProfile,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in changeCampaignType:', error: e, stackTrace: s);
      return Left<ApiException, CampaignProfile>(e);
    } catch (e, s) {
      logger.e('Error in changeCampaignType: ', error: e, stackTrace: s);
      return Left<ApiException, CampaignProfile>(
        UnknownException(
          url: Endpoints.campaignProfile,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Subscribe to a campaign (enable + set type)
  Future<Either<ApiException, CampaignProfile>> subscribeCampaign(
    CampaignType type,
  ) async {
    // DEBUG: simulate subscription by returning enabled profile
    return Right<ApiException, CampaignProfile>(
      CampaignProfile(
        enabled: true,
        type: type,
        remainingTime: const Duration(hours: 24),
        totalDuration: const Duration(hours: 24),
      ),
    );

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: Endpoints.campaignProfile,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }

      int numericType;
      switch (type) {
        case CampaignType.premium:
          numericType = 100;
          break;
        case CampaignType.standard:
          numericType = 50;
          break;
        case CampaignType.basic:
          numericType = 25;
          break;
      }

      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: Endpoints.campaignProfile,
        body: {'enabled': true, 'type': numericType},
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> data =
            response.data['data'] as Map<String, dynamic>? ??
            response.data as Map<String, dynamic>;

        final CampaignProfile updated = CampaignProfile.fromJson(data);
        return Right<ApiException, CampaignProfile>(updated);
      } else {
        return Left<ApiException, CampaignProfile>(
          UnknownException(
            url: Endpoints.campaignProfile,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in subscribeCampaign:', error: e, stackTrace: s);
      return Left<ApiException, CampaignProfile>(e);
    } catch (e, s) {
      logger.e('Error in subscribeCampaign: ', error: e, stackTrace: s);
      return Left<ApiException, CampaignProfile>(
        UnknownException(
          url: Endpoints.campaignProfile,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }
}
