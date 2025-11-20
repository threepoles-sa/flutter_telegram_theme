import 'package:dartz/dartz.dart';

import 'package:salon_template/modules/onboarding/data/models/onboarding_content_model.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class OnboardingRemoteDataSource {
  final ApiBaseHelper _apiBaseHelper;

  OnboardingRemoteDataSource(this._apiBaseHelper);

  Future<Either<ApiException, OnboardingContentModel>>
  fetchOnboardingContent() async {
    try {
      // final response = await _apiBaseHelper.get('/onboarding/content');
      // return Right(OnboardingContentModel.fromJson(response));

      // Simulating a network error for now to force fallback to local/dummy
      // until the backend is ready.
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return Left<ApiException, OnboardingContentModel>(
        UnknownException(
          message: 'API not implemented yet',
          url: '/onboarding/content',
        ),
      );
    } catch (e) {
      return Left<ApiException, OnboardingContentModel>(
        UnknownException(message: e.toString(), url: '/onboarding/content'),
      );
    }
  }
}
