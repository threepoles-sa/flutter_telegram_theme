/// Represents a user's answer to an onboarding question
class OnboardingAnswerModel {
  final String screenId;
  final List<String> selectedOptionIds;
  final String? textInput;
  final Map<String, List<String>>? otherOptionsSelections;

  const OnboardingAnswerModel({
    required this.screenId,
    required this.selectedOptionIds,
    this.textInput,
    this.otherOptionsSelections,
  });

  /// Factory constructor from JSON
  factory OnboardingAnswerModel.fromJson(Map<String, dynamic> json) =>
      OnboardingAnswerModel(
        screenId: json['screen_id'] as String,
        selectedOptionIds: List<String>.from(
          json['selected_option_ids'] as List,
        ),
        textInput: json['text_input'] as String?,
        otherOptionsSelections: json['other_options_selections'] != null
            ? Map<String, dynamic>.from(
                json['other_options_selections'] as Map<String, dynamic>,
              ).map(
                (String k, v) =>
                    MapEntry(k, List<String>.from(v as List<dynamic>)),
              )
            : null,
      );

  /// Convert to JSON
  Map<String, dynamic> toJson() => <String, dynamic>{
    'screen_id': screenId,
    'selected_option_ids': selectedOptionIds,
    if (textInput != null) 'text_input': textInput,
    if (otherOptionsSelections != null)
      'other_options_selections': otherOptionsSelections,
  };

  /// Create a copy with updated values
  OnboardingAnswerModel copyWith({
    String? screenId,
    List<String>? selectedOptionIds,
    String? textInput,
    Map<String, List<String>>? otherOptionsSelections,
  }) => OnboardingAnswerModel(
    screenId: screenId ?? this.screenId,
    selectedOptionIds: selectedOptionIds ?? this.selectedOptionIds,
    textInput: textInput ?? this.textInput,
    otherOptionsSelections:
        otherOptionsSelections ?? this.otherOptionsSelections,
  );

  @override
  String toString() =>
      'OnboardingAnswerModel(screenId: $screenId, selectedOptionIds: $selectedOptionIds, textInput: $textInput, otherOptionsSelections: $otherOptionsSelections)';
}
