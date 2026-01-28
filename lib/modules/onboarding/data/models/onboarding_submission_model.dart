import 'package:salon_template/modules/onboarding/data/models/onboarding_answer_model.dart';

/// Represents the user's complete onboarding submission
class OnboardingSubmissionModel {
  final List<OnboardingAnswerModel> answers;
  final String? status;

  const OnboardingSubmissionModel({required this.answers, this.status});

  /// Factory constructor from JSON
  factory OnboardingSubmissionModel.fromJson(Map<String, dynamic> json) =>
      OnboardingSubmissionModel(
        answers: (json['answers'] as List)
            .map(
              (e) => OnboardingAnswerModel.fromJson(e as Map<String, dynamic>),
            )
            .toList(),
        status: json['status'] as String?,
      );

  /// Convert to JSON - produces the new API structure
  Map<String, dynamic> toJson() => <String, dynamic>{
    'answers': answers.map((OnboardingAnswerModel e) => e.toJson()).toList(),
    if (status != null) 'status': status,
  };

  @override
  String toString() => 'OnboardingSubmissionModel(answers: $answers, status: $status)';
}
