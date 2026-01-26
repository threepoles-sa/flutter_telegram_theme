import 'package:dartz/dartz.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_content_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_submission_model.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class OnboardingRemoteDataSource {
  final ApiBaseHelper _apiBaseHelper;

  OnboardingRemoteDataSource(this._apiBaseHelper);

  Future<Either<ApiException, OnboardingContentModel>>
  fetchOnboardingContent() async {
    try {
      final Response response = await _apiBaseHelper.get(
        endpoint: '/onboarding/flow',
      );
      return Right(
        OnboardingContentModel.fromJson(response.data as Map<String, dynamic>),
      );
    } catch (e) {
      return Left<ApiException, OnboardingContentModel>(
        UnknownException(message: e.toString(), url: '/onboarding/flow'),
      );
    }
  }

  /// Submit onboarding answers to the backend.
  Future<Either<ApiException, void>> submitOnboardingAnswers(
    OnboardingSubmissionModel submission,
  ) async {
    try {
      await _apiBaseHelper.post(
        endpoint: '/onboarding/answers',
        body: submission.toJson(),
      );
      print('---===--- answers: ${submission.toJson()}');
      return const Right<ApiException, void>(null);
    } catch (e) {
      return Left<ApiException, void>(
        UnknownException(message: e.toString(), url: '/onboarding/answers'),
      );
    }
  }
}
