import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/data/models/invitation_model.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class InvitationRepository {
  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;

  InvitationRepository();

  Either<ApiException, InvitationModel> fetchInvitationData({
    required String languageCode,
  }) {
    try {
      final String url = _remoteConfig.getString(
        RemoteConfigKeys.invitationUrl,
      );
      final List<String> benefits = _parseLocalizedBenefits(languageCode);

      return Right<ApiException, InvitationModel>(
        InvitationModel(
          url: (url.isEmpty) ? AppStrings.invitationUrl : url,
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
    // First try a localized object: {"en":[],"ar":[]}
    final String localizedJson = _remoteConfig.getString(
      RemoteConfigKeys.invitationBenefits,
    );
    List<String> benefits = <String>[];
    if (localizedJson.isNotEmpty) {
      try {
        final dynamic decoded = json.decode(localizedJson);
        if (decoded is Map<String, dynamic>) {
          final dynamic list = decoded[languageCode];
          if (list is List) {
            benefits = list.map((e) => e.toString()).toList();
          }
        }
      } catch (_) {
        // Ignore JSON parse error, fallback to legacy keys below
      }
    }

    if (benefits.isNotEmpty) {
      return benefits;
    }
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
