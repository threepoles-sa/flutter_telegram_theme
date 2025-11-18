import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_model.dart';

/// Main onboarding content model containing all screen data
class OnboardingContentModel {
  final OnboardingScreenModel welcome;
  final OnboardingScreenModel valueProp;
  final OnboardingScreenModel salonType;
  final OnboardingScreenModel previousExperience;
  final OnboardingScreenModel priority;
  final OnboardingScreenModel topFeatures;
  final OnboardingScreenModel supportAssignment;
  final OnboardingScreenModel summary;

  const OnboardingContentModel({
    required this.welcome,
    required this.valueProp,
    required this.salonType,
    required this.previousExperience,
    required this.priority,
    required this.topFeatures,
    required this.supportAssignment,
    required this.summary,
  });

  /// Factory constructor from JSON
  factory OnboardingContentModel.fromJson(Map<String, dynamic> json) =>
      OnboardingContentModel(
        welcome: OnboardingScreenModel.fromJson(
          json['welcome'] as Map<String, dynamic>? ?? <String, dynamic>{},
        ),
        valueProp: OnboardingScreenModel.fromJson(
          json['value_proposition'] as Map<String, dynamic>? ??
              <String, dynamic>{},
        ),
        salonType: OnboardingScreenModel.fromJson(
          json['salon_type'] as Map<String, dynamic>? ?? <String, dynamic>{},
        ),
        previousExperience: OnboardingScreenModel.fromJson(
          json['previous_experience'] as Map<String, dynamic>? ??
              <String, dynamic>{},
        ),
        priority: OnboardingScreenModel.fromJson(
          json['priority'] as Map<String, dynamic>? ?? <String, dynamic>{},
        ),
        topFeatures: OnboardingScreenModel.fromJson(
          json['top_features'] as Map<String, dynamic>? ?? <String, dynamic>{},
        ),
        supportAssignment: OnboardingScreenModel.fromJson(
          json['support_assignment'] as Map<String, dynamic>? ??
              <String, dynamic>{},
        ),
        summary: OnboardingScreenModel.fromJson(
          json['summary'] as Map<String, dynamic>? ?? <String, dynamic>{},
        ),
      );

  /// Convert to JSON
  Map<String, dynamic> toJson() => <String, dynamic>{
    'welcome': welcome.toJson(),
    'value_proposition': valueProp.toJson(),
    'salon_type': salonType.toJson(),
    'previous_experience': previousExperience.toJson(),
    'priority': priority.toJson(),
    'top_features': topFeatures.toJson(),
    'support_assignment': supportAssignment.toJson(),
    'summary': summary.toJson(),
  };
}
