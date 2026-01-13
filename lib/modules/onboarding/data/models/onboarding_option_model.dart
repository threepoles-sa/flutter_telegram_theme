import 'package:flutter/material.dart';

/// Represents a single option in a selection screen
class OnboardingOptionModel {
  final String id;
  final int? answerId;
  final String? type; // null or "other_option"
  final Map<String, String> text;
  final IconData? icon;
  final String? image;
  final Map<String, String>? description;
  final Map<String, String>? fieldHint;
  final Map<String, String>? fieldTitle;
  final List<OnboardingOptionModel>? otherOptions;
  final bool showField;
  final bool isFieldRequired;
  final bool isActive;
  final int sortOrder;

  const OnboardingOptionModel({
    required this.id,
    this.answerId,
    this.type,
    required this.text,
    this.icon,
    this.image,
    this.description,
    this.fieldHint,
    this.fieldTitle,
    this.otherOptions,
    this.showField = false,
    this.isFieldRequired = false,
    this.isActive = true,
    this.sortOrder = 0,
  });

  /// Check if this is a nested "other_option" type
  bool get isOtherOption => type == 'other_option';

  /// Factory constructor from JSON
  /// Backend response format:
  /// {
  ///   "id": 1,              // int - used as answerId for submission
  ///   "key": "mens_salon",  // string - used as id for local identification
  ///   "type": null,         // string or null - null for regular, "other_option" for nested
  ///   "icon": 58309,        // int codepoint
  ///   "image": null,        // string URL or null
  ///   "show_field": "text", // string or null - indicates if a text field should show
  ///   "requires_text": true, // bool - whether the field is required
  ///   "is_active": true,    // bool - whether this option is active
  ///   "sort_order": 1,      // int - display order
  ///   "text": {...},
  ///   "description": {...},
  ///   ..
  /// }
  factory OnboardingOptionModel.fromJson(Map<String, dynamic> json) {
    // Handle icon: can be int (codePoint) or String (icon name)
    IconData? iconData;
    if (json['icon'] != null) {
      if (json['icon'] is int) {
        iconData = IconData(json['icon'] as int, fontFamily: 'MaterialIcons');
      }
    }

    // Backend uses "id" as int for answerId, "key" as string for id
    final dynamic rawId = json['id'];
    final String key = json['key'] as String? ?? '';
    final int? answerId = rawId is int ? rawId : null;
    final String id = key.isNotEmpty ? key : (rawId?.toString() ?? '');

    // Backend uses "show_field" as string ("text") or null
    final dynamic showFieldValue = json['show_field'];
    final bool showField = showFieldValue != null && showFieldValue != '';

    // Backend uses "requires_text" or "is_field_required"
    final bool isFieldRequired = 
        (json['requires_text'] as bool? ?? false) ||
        (json['is_field_required'] as bool? ?? false);

    return OnboardingOptionModel(
      id: id,
      answerId: answerId,
      type: json['type'] as String?,
      text: Map<String, String>.from(
        json['text'] as Map<String, dynamic>? ?? <String, String>{},
      ),
      icon: iconData,
      image: json['image'] as String?,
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
          ? (List<Map<String, dynamic>>.from(json['other_options'] as List)
                .map(
                  (Map<String, dynamic> o) => OnboardingOptionModel.fromJson(o),
                )
                .where((option) => option.isActive)
                .toList()
              ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)))
          : null,
      showField: showField,
      isFieldRequired: isFieldRequired,
      isActive: json['is_active'] as bool? ?? true,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => <String, dynamic>{
    'key': id,
    if (answerId != null) 'id': answerId,
    if (type != null) 'type': type,
    'text': text,
    if (icon != null) 'icon': icon!.codePoint,
    if (image != null) 'image': image,
    if (description != null) 'description': description,
    if (fieldHint != null) 'field_hint': fieldHint,
    if (fieldTitle != null) 'field_title': fieldTitle,
    if (otherOptions != null)
      'other_options': otherOptions!
          .map((OnboardingOptionModel o) => o.toJson())
          .toList(),
    if (showField) 'show_field': 'text',
    if (isFieldRequired) 'requires_text': isFieldRequired,
    'is_active': isActive,
    'sort_order': sortOrder,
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

