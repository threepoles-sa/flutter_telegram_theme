import 'package:flutter/material.dart';

/// Represents a single option in a selection screen
class OnboardingOptionModel {
  final String id;
  final Map<String, String> text;
  final IconData? icon;
  final Map<String, String>? description;
  final Map<String, String>? fieldHint;
  final Map<String, String>? fieldTitle;
  final List<OnboardingOptionModel>? otherOptions;
  final bool showField;
  final bool isFieldRequired;

  const OnboardingOptionModel({
    required this.id,
    required this.text,
    this.icon,
    this.description,
    this.fieldHint,
    this.fieldTitle,
    this.otherOptions,
    this.showField = false,
    this.isFieldRequired = false,
  });

  /// Factory constructor from JSON
  factory OnboardingOptionModel.fromJson(Map<String, dynamic> json) {
    // Handle icon: can be int (codePoint) or String (icon name)
    IconData? iconData;
    if (json['icon'] != null) {
      if (json['icon'] is int) {
        iconData = IconData(json['icon'] as int, fontFamily: 'MaterialIcons');
      }
    }

    return OnboardingOptionModel(
      id: json['id'] as String? ?? '',
      text: Map<String, String>.from(
        json['text'] as Map<String, dynamic>? ?? <String, String>{},
      ),
      icon: iconData,
      description: json['description'] != null
          ? Map<String, String>.from(
              json['description'] as Map<String, dynamic>,
            )
          : null,
      fieldHint: json['field_hint'] != null
          ? Map<String, String>.from(json['field_hint'] as Map<String, dynamic>)
          : null,
      fieldTitle: json['field_title'] != null
          ? Map<String, String>.from(
              json['field_title'] as Map<String, dynamic>,
            )
          : null,
      otherOptions: json['other_options'] != null
          ? List<Map<String, dynamic>>.from(json['other_options'] as List)
                .map(
                  (Map<String, dynamic> o) => OnboardingOptionModel.fromJson(o),
                )
                .toList()
          : null,
      showField: json['show_field'] as bool? ?? false,
      isFieldRequired: json['is_field_required'] as bool? ?? false,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'text': text,
    if (icon != null) 'icon': icon!.codePoint,
    if (description != null) 'description': description,
    if (fieldHint != null) 'field_hint': fieldHint,
    if (fieldTitle != null) 'field_title': fieldTitle,
    if (otherOptions != null)
      'other_options': otherOptions!
          .map((OnboardingOptionModel o) => o.toJson())
          .toList(),
    if (showField) 'show_field': showField,
    if (isFieldRequired) 'is_field_required': isFieldRequired,
  };

  /// Get localized text
  String getText(String languageCode) => text[languageCode] ?? text['en'] ?? '';

  /// Get localized description
  String? getDescription(String languageCode) =>
      description?[languageCode] ?? description?['en'];

  /// Get localized field hint
  String? getFieldHint(String languageCode) =>
      fieldHint?[languageCode] ?? fieldHint?['en'];

  /// Get localized field title
  String? getFieldTitle(String languageCode) =>
      fieldTitle?[languageCode] ?? fieldTitle?['en'];

  /// Get nested other options
  List<OnboardingOptionModel>? getOtherOptions() => otherOptions;
}
