class OnboardingPageDataModel {
  final Map<String, String> title;
  final Map<String, String> subtitle;
  final String imagePath;

  OnboardingPageDataModel({
    required this.title,
    required this.subtitle,
    required this.imagePath,
  });

  static List<OnboardingPageDataModel> getPages = <OnboardingPageDataModel>[
    OnboardingPageDataModel(
      title: <String, String>{
        'en': 'Manage Salon Team',
        'ar': 'إدارة فريق الصالون',
      },
      subtitle: <String, String>{
        'en': 'Add, assign and manage staff members efficiently.',
        'ar': 'إضافة وتعيين وإدارة الموظفين بسهولة.',
      },
      imagePath: 'assets/images/onboarding1.png',
    ),
    OnboardingPageDataModel(
      title: <String, String>{'en': 'Book with Ease', 'ar': 'احجز بسهولة'},
      subtitle: <String, String>{
        'en': 'View, confirm and manage reservations with ease.',
        'ar': 'عرض وتأكيد وإدارة الحجوزات بسهولة.',
      },
      imagePath: 'assets/images/onboarding2.png',
    ),
    OnboardingPageDataModel(
      title: <String, String>{
        'en': 'Manage Services & Packages',
        'ar': 'إدارة الخدمات والباقات',
      },
      subtitle: <String, String>{
        'en': 'Create, organize and price services and packages.',
        'ar': 'إنشاء وتنظيم وتحديد أسعار الخدمات والباقات.',
      },
      imagePath: 'assets/images/onboarding3.png',
    ),
  ];
}
