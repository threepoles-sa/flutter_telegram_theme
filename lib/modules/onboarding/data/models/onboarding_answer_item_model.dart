import 'package:equatable/equatable.dart';

/// Represents a single answer item in an onboarding submission.
///
/// This model maps to the API's expected structure for each selected option.
class OnboardingAnswerItemModel extends Equatable {
  final int optionId;
  final String? optionText;
  final bool? optionBool;
  final String? notes;

  const OnboardingAnswerItemModel({
    required this.optionId,
    this.optionText,
    this.optionBool,
    this.notes,
  });

  factory OnboardingAnswerItemModel.fromJson(Map<String, dynamic> json) =>
      OnboardingAnswerItemModel(
        optionId: json['option_id'] as int,
        optionText: json['option_text'] as String?,
        optionBool: json['option_bool'] as bool?,
        notes: json['notes'] as String?,
      );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = <String, dynamic>{
      'option_id': optionId,
    };
    if (optionText != null) json['option_text'] = optionText;
    if (optionBool != null) json['option_bool'] = optionBool;
    if (notes != null) json['notes'] = notes;
    return json;
  }

  OnboardingAnswerItemModel copyWith({
    int? optionId,
    String? optionText,
    bool? optionBool,
    String? notes,
  }) =>
      OnboardingAnswerItemModel(
        optionId: optionId ?? this.optionId,
        optionText: optionText ?? this.optionText,
        optionBool: optionBool ?? this.optionBool,
        notes: notes ?? this.notes,
      );

  @override
  List<Object?> get props => <Object?>[optionId, optionText, optionBool, notes];

  @override
  String toString() =>
      'OnboardingAnswerItemModel(optionId: $optionId, optionText: $optionText, optionBool: $optionBool, notes: $notes)';
}
