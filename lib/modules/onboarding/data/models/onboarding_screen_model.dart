import 'package:salon_template/modules/onboarding/data/models/onboarding_option_model.dart';

/// Type of onboarding section
enum OnboardingSectionType {
  text,
  singleChoice,
  multiChoice;

  /// Parse from API string value
  static OnboardingSectionType fromString(String? value) {
    switch (value) {
      case 'single_choice':
        return OnboardingSectionType.singleChoice;
      case 'multi_choice':
        return OnboardingSectionType.multiChoice;
      case 'text':
      default:
        return OnboardingSectionType.text;
    }
  }

  /// Convert to API string value
  String toApiString() {
    switch (this) {
      case OnboardingSectionType.singleChoice:
        return 'single_choice';
      case OnboardingSectionType.multiChoice:
        return 'multi_choice';
      case OnboardingSectionType.text:
        return 'text';
    }
  }

  /// Check if this section requires option selection
  bool get requiresSelection =>
      this == OnboardingSectionType.singleChoice ||
      this == OnboardingSectionType.multiChoice;
}

/// Represents content for a single onboarding screen
class OnboardingScreenModel {
  final int? id;
  final OnboardingSectionType sectionType;
  final Map<String, String> title;
  final Map<String, String>? subtitle;
  final Map<String, String>? description;
  final List<OnboardingOptionModel>? options;
  final int? maxSelections;
  final bool isRequired;
  final bool isActive;
  final bool canAddNote;
  final int sortOrder;
  final bool beforeRegistration;

  const OnboardingScreenModel({
    this.id,
    this.sectionType = OnboardingSectionType.text,
    required this.title,
    this.subtitle,
    this.description,
    this.options,
    this.maxSelections,
    this.isRequired = false,
    this.isActive = true,
    this.canAddNote = false,
    this.sortOrder = 0,
    this.beforeRegistration = true,
  });

  /// Factory constructor from JSON
  factory OnboardingScreenModel.fromJson(Map<String, dynamic> json) {
    List<OnboardingOptionModel>? optionsList;
    if (json['options'] != null) {
      optionsList = ((json['options'] as List)
          .map((e) => OnboardingOptionModel.fromJson(e as Map<String, dynamic>))
          .where((option) => option.isActive)
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)));
    }

    return OnboardingScreenModel(
      id: json['id'] as int?,
      sectionType: OnboardingSectionType.fromString(json['type'] as String?),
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
      isRequired: json['is_required'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
      canAddNote: json['can_add_note'] as bool? ?? false,
      sortOrder: json['sort_order'] as int? ?? 0,
      beforeRegistration: json['before_registeration'] as bool? ?? true,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (id != null) 'id': id,
    'type': sectionType.toApiString(),
    'title': title,
    if (subtitle != null) 'subtitle': subtitle,
    if (description != null) 'description': description,
    if (options != null)
      'options': options!.map((OnboardingOptionModel e) => e.toJson()).toList(),
    if (maxSelections != null) 'max_selections': maxSelections,
    'is_required': isRequired,
    'is_active': isActive,
    'can_add_note': canAddNote,
    'sort_order': sortOrder,
    'before_registeration': beforeRegistration,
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

