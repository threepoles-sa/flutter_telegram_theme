import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_content_model.dart';

class OnboardingDummyDataSource {
  /// Path to the JSON file containing mock onboarding data.
  static const String _jsonPath = 'onboarding_response.json';

  /// Cache the parsed content to avoid repeated file reads.
  OnboardingContentModel? _cachedContent;

  Future<OnboardingContentModel> getOnboardingContent() async {
    // Return cached content if available
    if (_cachedContent != null) {
      return _cachedContent!;
    }

    try {
      // Load JSON from the file in the project root
      final String jsonString = await rootBundle.loadString(_jsonPath);
      final Map<String, dynamic> jsonData = 
          json.decode(jsonString) as Map<String, dynamic>;
      
      _cachedContent = OnboardingContentModel.fromJson(jsonData);
      return _cachedContent!;
    } catch (e) {
      // Fallback to hardcoded minimal data if file read fails
      return OnboardingContentModel.fromJson(_getFallbackContent());
    }
  }

  /// Minimal fallback content in case the JSON file is not found.
  Map<String, dynamic> _getFallbackContent() => <String, dynamic>{
    'data': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'section_key': 'welcome',
        'type': 'text',
        'is_required': false,
        'is_active': true,
        'sort_order': 1,
        'before_registeration': true,
        'progress_tab_title': <String, String>{
          'en': 'Account Info',
          'ar': 'بيانات الحساب',
        },
        'title': <String, String>{
          'en': 'Welcome to Shareek',
          'ar': 'مرحباً بك في شريك',
        },
        'subtitle': <String, String>{
          'en': 'Smart Salon Management',
          'ar': 'إدارة ذكية للصالونات',
        },
      },
    ],
  };
}
