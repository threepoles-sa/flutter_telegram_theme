import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_content_model.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class OnboardingLocalDataSource {
  static const String _boxName = 'onboarding_content_box';
  static const String _key = 'onboarding_content';

  Future<bool> cacheOnboardingContent(Map<String, dynamic> json) async {
    try {
      final Box<dynamic> box = await Hive.openBox<dynamic>(_boxName);
      await box.put(_key, jsonEncode(json));
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Either<ApiException, OnboardingContentModel>>
  getCachedOnboardingContent() async {
    try {
      final Box<dynamic> box = await Hive.openBox<dynamic>(_boxName);
      final String? jsonString = box.get(_key) as String?;

      if (jsonString != null) {
        final Map<String, dynamic> json =
            jsonDecode(jsonString) as Map<String, dynamic>;
        return Right<ApiException, OnboardingContentModel>(
          OnboardingContentModel.fromJson(json),
        );
      } else {
        return Left<ApiException, OnboardingContentModel>(
          UnknownException(message: 'No cached content found', url: 'local_cache'),
        );
      }
    } catch (e) {
      return Left<ApiException, OnboardingContentModel>(
        UnknownException(message: e.toString(), url: 'local_cache'),
      );
    }
  }
}
