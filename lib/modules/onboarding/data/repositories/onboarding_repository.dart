import 'package:dartz/dartz.dart';
import 'package:salon_template/modules/onboarding/data/datasources/onboarding_dummy_data_source.dart';
import 'package:salon_template/modules/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:salon_template/modules/onboarding/data/datasources/onboarding_remote_data_source.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_content_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_submission_model.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class OnboardingRepository {
  final OnboardingRemoteDataSource _remoteDataSource;
  final OnboardingLocalDataSource _localDataSource;
  final OnboardingDummyDataSource _dummyDataSource;

  OnboardingRepository({
    required OnboardingRemoteDataSource remoteDataSource,
    required OnboardingLocalDataSource localDataSource,
    required OnboardingDummyDataSource dummyDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _dummyDataSource = dummyDataSource;

  Future<OnboardingContentModel> fetchOnboardingContent() async {
    // 1. Try fetching from Remote API
    final Either<ApiException, OnboardingContentModel> remoteResult =
        await _remoteDataSource.fetchOnboardingContent();

    return remoteResult.fold(
      (ApiException remoteError) async {
        // 2. If Remote fails, try fetching from Local Cache
        final Either<ApiException, OnboardingContentModel> localResult =
            await _localDataSource.getCachedOnboardingContent();

        return localResult.fold(
          (ApiException localError) async {
            // 3. If Local fails, use Dummy Data
            return _dummyDataSource.getOnboardingContent();
          },
          (OnboardingContentModel localData) => localData,
        );
      },
      (OnboardingContentModel remoteData) async {
        // Cache the successful remote data
        await _localDataSource.cacheOnboardingContent(remoteData.toJson());
        return remoteData;
      },
    );
  }

  /// Submit onboarding answers to the backend.
  /// Returns Either<Failure, void> for error handling.
  Future<Either<ApiException, void>> submitOnboardingAnswers(
    OnboardingSubmissionModel submission,
  ) async {
    return _remoteDataSource.submitOnboardingAnswers(submission);
  }
}
