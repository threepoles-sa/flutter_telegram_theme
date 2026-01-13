import 'package:equatable/equatable.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_answer_item_model.dart';

/// Represents a user's answer to an onboarding question section.
///
/// Maps to the new API structure with `section_key` and `items` array.
class OnboardingAnswerModel extends Equatable {
  final String sectionKey;
  final List<OnboardingAnswerItemModel> items;

  const OnboardingAnswerModel({
    required this.sectionKey,
    required this.items,
  });

  factory OnboardingAnswerModel.fromJson(Map<String, dynamic> json) =>
      OnboardingAnswerModel(
        sectionKey: json['section_key'] as String,
        items: (json['items'] as List)
            .map(
              (e) =>
                  OnboardingAnswerItemModel.fromJson(e as Map<String, dynamic>),
            )
            .toList(),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'section_key': sectionKey,
    'items': items.map((OnboardingAnswerItemModel e) => e.toJson()).toList(),
  };

  OnboardingAnswerModel copyWith({
    String? sectionKey,
    List<OnboardingAnswerItemModel>? items,
  }) =>
      OnboardingAnswerModel(
        sectionKey: sectionKey ?? this.sectionKey,
        items: items ?? this.items,
      );

  /// Add or update an item in the items list by optionId.
  OnboardingAnswerModel addOrUpdateItem(OnboardingAnswerItemModel newItem) {
    final List<OnboardingAnswerItemModel> updatedItems =
        List<OnboardingAnswerItemModel>.from(items);
    final int existingIndex =
        updatedItems.indexWhere((e) => e.optionId == newItem.optionId);
    if (existingIndex >= 0) {
      updatedItems[existingIndex] = newItem;
    } else {
      updatedItems.add(newItem);
    }
    return copyWith(items: updatedItems);
  }

  /// Remove an item from the items list by optionId.
  OnboardingAnswerModel removeItem(int optionId) {
    final List<OnboardingAnswerItemModel> updatedItems =
        items.where((e) => e.optionId != optionId).toList();
    return copyWith(items: updatedItems);
  }

  /// Check if an optionId is selected.
  bool hasOption(int optionId) =>
      items.any((e) => e.optionId == optionId);

  /// Get item by optionId.
  OnboardingAnswerItemModel? getItem(int optionId) {
    final int index = items.indexWhere((e) => e.optionId == optionId);
    return index >= 0 ? items[index] : null;
  }

  @override
  List<Object?> get props => <Object?>[sectionKey, items];

  @override
  String toString() =>
      'OnboardingAnswerModel(sectionKey: $sectionKey, items: $items)';
}
