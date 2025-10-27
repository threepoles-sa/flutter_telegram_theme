import 'package:flutter/material.dart';

class OnboardingPageDataModel {
  final Map<String, String> title;
  final Map<String, String> subtitle;
  final IconData icon;

  OnboardingPageDataModel({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  static List<OnboardingPageDataModel> getPages = <OnboardingPageDataModel>[
    OnboardingPageDataModel(
      title: <String, String>{
        'en': 'Discover Your Perfect Salon',
        'ar': 'اكتشف صالونك المثالي',
      },
      subtitle: <String, String>{
        'en':
            'Explore a variety of salons in your area with detailed services and reviews.',
        'ar':
            'استكشف مجموعة متنوعة من الصالونات في منطقتك مع خدمات وتقييمات مفصلة.',
      },
      icon: Icons.search,
    ),
    OnboardingPageDataModel(
      title: <String, String>{'en': 'Book with Ease', 'ar': 'احجز بسهولة'},
      subtitle: <String, String>{
        'en': 'Schedule appointments effortlessly with real-time availability.',
        'ar': 'جدولة المواعيد بسهولة مع التوفر في الوقت الحقيقي.',
      },
      icon: Icons.calendar_today,
    ),
    OnboardingPageDataModel(
      title: <String, String>{
        'en': 'Enjoy a Premium Experience',
        'ar': 'استمتع بتجربة مميزة',
      },
      subtitle: <String, String>{
        'en': 'Get personalized recommendations and exclusive offers.',
        'ar': 'احصل على توصيات مخصصة وعروض حصرية.',
      },
      icon: Icons.star_border,
    ),
  ];
}
