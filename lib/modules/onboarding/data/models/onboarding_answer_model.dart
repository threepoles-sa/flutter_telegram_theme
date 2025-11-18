/// Represents a user's answer to an onboarding question
class OnboardingAnswerModel {
  final String screenId;
  final List<String> selectedOptionIds;
  final String? textInput;

  const OnboardingAnswerModel({
    required this.screenId,
    required this.selectedOptionIds,
    this.textInput,
  });

  /// Factory constructor from JSON
  factory OnboardingAnswerModel.fromJson(Map<String, dynamic> json) =>
      OnboardingAnswerModel(
        screenId: json['screen_id'] as String,
        selectedOptionIds: List<String>.from(
          json['selected_option_ids'] as List,
        ),
        textInput: json['text_input'] as String?,
      );

  /// Convert to JSON
  Map<String, dynamic> toJson() => <String, dynamic>{
    'screen_id': screenId,
    'selected_option_ids': selectedOptionIds,
    if (textInput != null) 'text_input': textInput,
  };

  /// Create a copy with updated values
  OnboardingAnswerModel copyWith({
    String? screenId,
    List<String>? selectedOptionIds,
    String? textInput,
  }) => OnboardingAnswerModel(
    screenId: screenId ?? this.screenId,
    selectedOptionIds: selectedOptionIds ?? this.selectedOptionIds,
    textInput: textInput ?? this.textInput,
  );

  @override
  String toString() =>
      'OnboardingAnswerModel(screenId: $screenId, selectedOptionIds: $selectedOptionIds, textInput: $textInput)';
}
