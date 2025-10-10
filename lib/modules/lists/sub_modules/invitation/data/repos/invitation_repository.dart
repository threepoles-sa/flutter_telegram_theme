import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/data/models/invitation_model.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class InvitationRepository {
  final ApiBaseHelper _apiBaseHelper;
  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;

  InvitationRepository(this._apiBaseHelper);

  Future<Either<ApiException, InvitationModel>> fetchInvitationData({
    required String languageCode,
  }) async {
    try {
      final List<String> benefits = _parseLocalizedBenefits(languageCode);

      final Response response = await _apiBaseHelper.get(
        endpoint: Endpoints.referralCodes,
      );
      if (response.data == null ||
          response.data is! Map<String, dynamic> ||
          response.data['referral_code'] == null) {
        if (kDebugMode) {
          return Right<ApiException, InvitationModel>(
            InvitationModel(referralCode: 'testcode', benefits: benefits),
          );
        } else {
          return Left<ApiException, InvitationModel>(
            ApiException(
              LocaleKeys.error_happened.tr(),
              response.statusCode.toString(),
              Endpoints.referralCodes,
            ),
          );
        }
      }

      return Right<ApiException, InvitationModel>(
        InvitationModel(
          referralCode: response.data['referral_code'],
          benefits: benefits,
        ),
      );
    } catch (e) {
      return Left<ApiException, InvitationModel>(
        UnknownException(message: e.toString(), url: 'remote_config'),
      );
    }
  }

  List<String> _parseLocalizedBenefits(String languageCode) {
    final String json = _remoteConfig.getString(
      RemoteConfigKeys.invitationBenefits,
    );

    if (json.isNotEmpty) {
      try {
        final dynamic decoded = jsonDecode(json);
        if (decoded is Map<String, dynamic>) {
          final dynamic inviteSalon = decoded['invite_salon'];
          if (inviteSalon is Map<String, dynamic>) {
            final dynamic list = inviteSalon[languageCode];
            if (list is List && list.isNotEmpty) {
              return list.map((e) => e.toString()).toList();
            }
          }
        }
      } catch (_) {
        // Parse error, use fallback
      }
    }

    // Fallback benefits
    return _testFallbackBenefits()[languageCode] ??
        _testFallbackBenefits()['en']!;
  }

  // Test-only fallback benefits when Remote Config returns an empty list.
  Map<String, List<String>> _testFallbackBenefits() => <String, List<String>>{
    'en': <String>[
      'Share the app with your friends and get 1 month free subscription',
    ],
    'ar': <String>['شارك التطبيق مع أصدقائك واحصل على اشتراك مجاني لمدة شهر'],
  };
}
