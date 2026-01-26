import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_model.dart';

/// Main onboarding content model containing all screen data
class OnboardingContentModel {
  final List<OnboardingScreenModel> sections;

  const OnboardingContentModel({
    required this.sections,
  });

  /// Factory constructor from backend JSON response.
  /// The backend returns: { "data": [ { "section_key": "...", ... }, ... ] }
  factory OnboardingContentModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> dataList = json['data'] as List<dynamic>? ?? <dynamic>[];
    
    final List<OnboardingScreenModel> sectionsList = dataList
        .map((dynamic item) => 
            OnboardingScreenModel.fromJson(item as Map<String, dynamic>))
        .toList()
      ..sort((OnboardingScreenModel a, OnboardingScreenModel b) => 
          (a.sortOrder).compareTo(b.sortOrder));

    return OnboardingContentModel(sections: sectionsList);
  }

  /// Get sections that should appear before registration/account completion
  List<OnboardingScreenModel> get beforeRegistrationSections =>
      sections.where((OnboardingScreenModel s) => s.beforeRegistration).toList();

  /// Get sections that should appear after registration/account completion
  List<OnboardingScreenModel> get afterRegistrationSections =>
      sections.where((OnboardingScreenModel s) => !s.beforeRegistration).toList();

  /// Helper to get a specific section by its key
  OnboardingScreenModel? getSection(String key) {
    try {
      return sections.firstWhere((OnboardingScreenModel s) => s.sectionKey == key);
    } catch (_) {
      return null;
    }
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => <String, dynamic>{
    'data': sections.map((OnboardingScreenModel s) => s.toJson()).toList(),
  };

  // Keep old getters for backward compatibility during transition
  OnboardingScreenModel? get welcome => getSection('welcome');

  /// Returns an ordered list of unique progress tab titles from all sections.
  /// The order is based on first occurrence (sorted by sortOrder).
  /// Excludes the welcome section since it's not counted in progress.
  List<String> getProgressTabs(String languageCode) {
    final List<String> tabs = <String>[];
    for (final OnboardingScreenModel section in sections) {
      // Skip welcome section - it's not part of progress tracking
      if (section.sectionKey == 'welcome') continue;
      
      final String? title = section.getProgressTabTitle(languageCode);
      if (title != null && title.isNotEmpty && !tabs.contains(title)) {
        tabs.add(title);
      }
    }
    return tabs;
  }

  /// Returns the progress tab index (0-based) for a given section key.
  /// Returns 0 if the section is not found or has no progress tab.
  int getProgressTabIndex(String? sectionKey, String languageCode) {
    if (sectionKey == null) return 0;
    final OnboardingScreenModel? section = getSection(sectionKey);
    if (section == null) return 0;
    final String? title = section.getProgressTabTitle(languageCode);
    if (title == null || title.isEmpty) return 0;
    final int index = getProgressTabs(languageCode).indexOf(title);
    return index >= 0 ? index : 0;
  }

  /// Returns the progress tab title for a given screen.
  /// For dynamic screens, returns their progress_tab_title.
  /// For static screens (register, OTP, complete), inherits from the last
  /// before-registration section.
  String? getProgressTabTitleForScreen(String? sectionKey, String languageCode) {
    if (sectionKey == null) return null;
    
    // Try to get the section directly
    final OnboardingScreenModel? section = getSection(sectionKey);
    if (section != null) {
      return section.getProgressTabTitle(languageCode);
    }
    
    // For static screens, inherit from the last before-registration section
    final List<OnboardingScreenModel> beforeReg = beforeRegistrationSections;
    if (beforeReg.isNotEmpty) {
      return beforeReg.last.getProgressTabTitle(languageCode);
    }
    return null;
  }
}
