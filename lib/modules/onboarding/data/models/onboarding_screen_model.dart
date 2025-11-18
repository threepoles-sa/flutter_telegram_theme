import 'package:salon_template/modules/onboarding/data/models/onboarding_option_model.dart';

/// Represents content for a single onboarding screen
class OnboardingScreenModel {
  final Map<String, String> title;
  final Map<String, String>? subtitle;
  final Map<String, String>? description;
  final List<OnboardingOptionModel>? options;
  final int? maxSelections; // for multi-select screens like top_features

  const OnboardingScreenModel({
    required this.title,
    this.subtitle,
    this.description,
    this.options,
    this.maxSelections,
  });

  /// Factory constructor from JSON
  factory OnboardingScreenModel.fromJson(Map<String, dynamic> json) {
    List<OnboardingOptionModel>? optionsList;
    if (json['options'] != null) {
      optionsList = (json['options'] as List)
          .map((e) => OnboardingOptionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return OnboardingScreenModel(
      title: Map<String, String>.from(
        json['title'] as Map<String, dynamic>? ?? <String, String>{},
      ),
      subtitle: json['subtitle'] != null
          ? Map<String, String>.from(json['subtitle'] as Map<String, dynamic>)
          : null,
      description: json['description'] != null
          ? Map<String, String>.from(
              json['description'] as Map<String, dynamic>,
            )
          : null,
      options: optionsList,
      maxSelections: json['max_selections'] as int?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => <String, dynamic>{
    'title': title,
    if (subtitle != null) 'subtitle': subtitle,
    if (description != null) 'description': description,
    if (options != null)
      'options': options!.map((OnboardingOptionModel e) => e.toJson()).toList(),
    if (maxSelections != null) 'max_selections': maxSelections,
  };

  /// Get localized title
  String getTitle(String languageCode) =>
      title[languageCode] ?? title['en'] ?? '';

  /// Get localized subtitle
  String? getSubtitle(String languageCode) =>
      subtitle?[languageCode] ?? subtitle?['en'];

  /// Get localized description
  String? getDescription(String languageCode) =>
      description?[languageCode] ?? description?['en'];
}
