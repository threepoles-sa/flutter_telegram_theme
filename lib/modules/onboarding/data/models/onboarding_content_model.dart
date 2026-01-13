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

  /// Factory constructor from backend JSON response.
  /// The backend returns: { "data": [ { "section_key": "...", ... }, ... ] }
  factory OnboardingContentModel.fromJson(Map<String, dynamic> json) {
    // Convert array to map keyed by section_key
    final List<dynamic> dataList = json['data'] as List<dynamic>? ?? <dynamic>[];
    final Map<String, Map<String, dynamic>> sections = <String, Map<String, dynamic>>{};
    
    for (final dynamic item in dataList) {
      if (item is Map<String, dynamic>) {
        final String? sectionKey = item['section_key'] as String?;
        if (sectionKey != null) {
          sections[sectionKey] = item;
        }
      }
    }

    return OnboardingContentModel(
      welcome: OnboardingScreenModel.fromJson(
        sections['welcome'] ?? <String, dynamic>{},
      ),
      valueProp: OnboardingScreenModel.fromJson(
        sections['value_proposition'] ?? <String, dynamic>{},
      ),
      salonType: OnboardingScreenModel.fromJson(
        sections['salon_type'] ?? <String, dynamic>{},
      ),
      previousExperience: OnboardingScreenModel.fromJson(
        sections['previous_experience'] ?? <String, dynamic>{},
      ),
      priority: OnboardingScreenModel.fromJson(
        sections['priority'] ?? <String, dynamic>{},
      ),
      topFeatures: OnboardingScreenModel.fromJson(
        sections['top_features'] ?? <String, dynamic>{},
      ),
      supportAssignment: OnboardingScreenModel.fromJson(
        sections['support_assignment'] ?? <String, dynamic>{},
      ),
      summary: OnboardingScreenModel.fromJson(
        sections['summary'] ?? <String, dynamic>{},
      ),
    );
  }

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
