import 'package:salon_template/modules/onboarding/data/models/onboarding_content_model.dart';

class OnboardingDummyDataSource {
  Future<OnboardingContentModel> getOnboardingContent() async {
    return OnboardingContentModel.fromJson(_getMockContent());
  }

  Map<String, dynamic> _getMockContent() => <String, dynamic>{
    'welcome': <String, dynamic>{
      'title': <String, String>{
        'en': 'Welcome to Shareek',
        'ar': 'مرحباً بك في شريك',
      },
      'subtitle': <String, String>{
        'en': 'Smart Salon Management',
        'ar': 'إدارة ذكية للصالونات',
      },
    },

    'value_proposition': <String, dynamic>{
      'title': <String, String>{
        'en': 'Welcome to Shareek!',
        'ar': 'مرحباً بك في شريك!',
      },
      'subtitle': <String, String>{
        'en': 'Design your business to earn more',
        'ar': 'صمم عملك ليربح أكثر',
      },
      'description': <String, String>{
        'en':
            'Integrated management for your salon. We help you optimize operations, reduce errors, and increase profits.',
        'ar':
            'إدارة متكاملة لصالونك. نساعدك على تحسين العمليات وتقليل الأخطاء وزيادة الأرباح.',
      },
    },

    'salon_type': <String, dynamic>{
      'title': <String, String>{
        'en': 'What type of salon do you manage?',
        'ar': 'ما نوع الصالون الذي تديره؟',
      },
      'options': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'mens_salon',
          'text': <String, String>{'en': "Men's Salon", 'ar': 'صالون رجالي'},
          'icon': 0xe3c5,
        },
        <String, dynamic>{
          'id': 'womens_salon',
          'text': <String, String>{'en': "Women's Salon", 'ar': 'صالون نسائي'},
          'icon': 0xe261,
        },
        <String, dynamic>{
          'id': 'other_sector',
          'text': <String, String>{'en': 'Other Sector', 'ar': 'قطاع آخر'},
          'icon': 0xe45f,
          'show_field': true,
          'is_field_required': false,
          'field_hint': <String, String>{
            'en': 'Sector name',
            'ar': 'اسم القطاع',
          },
          'field_title': <String, String>{
            'en': 'Please specify your sector',
            'ar': 'يرجى تحديد القطاع',
          },
        },
      ],
    },

    'previous_experience': <String, dynamic>{
      'title': <String, String>{
        'en': 'Do you have previous experience with management systems?',
        'ar': 'هل لديك خبرة سابقة في استخدام أنظمة الإدارة؟',
      },
      'options': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'yes',
          'text': <String, String>{
            'en': 'Yes, I have experience',
            'ar': 'نعم لدي خبرة',
          },
          'icon': 0xe156,
          'show_field': true,
          'is_field_required': false,
          'field_hint': <String, String>{
            'en': 'System name',
            'ar': 'اسم النظام',
          },
          'field_title': <String, String>{
            'en': 'Please specify which system',
            'ar': 'يرجى تحديد اسم النظام',
          },
          'other_options': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'microsoft_excel',
              'text': <String, String>{
                'en': 'Microsoft Excel',
                'ar': 'مايكروسوفت إكسل',
              },
              'icon': 0xe16a,
              },
            <String, dynamic>{
              'id': 'manual_paper',
              'text': <String, String>{
                'en': 'Manual / Paper-based',
                'ar': 'يدوي / ورقي',
              },
              'icon': 0xe3f3,
            },
          ],
        },
        <String, dynamic>{
          'id': 'no',
          'text': <String, String>{
            'en': 'No, this is my first time',
            'ar': 'لا، هذه أول مرة',
          },
          'icon': 0xe16a,
        },
      ],
    },

    'priority': <String, dynamic>{
      'title': <String, String>{
        'en': "What's your top priority for developing your business?",
        'ar': 'ما هي أولويتك القصوى لتطوير عملك؟',
      },
      'options': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'increase_profits',
          'text': <String, String>{
            'en': 'Increase Net Profits',
            'ar': 'رفع الأرباح الصافية',
          },
          'icon': 0xe67f,
          'description': <String, String>{
            'en': 'Focus on maximizing revenue and reducing costs',
            'ar': 'التركيز على زيادة الإيرادات وتقليل التكاليف',
          },
        },
        <String, dynamic>{
          'id': 'automate_operations',
          'text': <String, String>{
            'en': 'Automate Operations & Reduce Errors',
            'ar': 'أتمتة العمليات وتقليل الأخطاء',
          },
          'icon': 0xe0b7,
          'description': <String, String>{
            'en': 'Streamline processes and minimize mistakes',
            'ar': 'تبسيط العمليات وتقليل الأخطاء',
          },
        },
        <String, dynamic>{
          'id': 'simple_interface',
          'text': <String, String>{
            'en': 'Simple User Interface',
            'ar': 'واجهة مستخدم بسيطة',
          },
          'icon': 0xe590,
          'description': <String, String>{
            'en': 'Easy to use for you and your team',
            'ar': 'سهلة الاستخدام لك ولفريقك',
          },
        },
        <String, dynamic>{
          'id': 'innovative_features',
          'text': <String, String>{
            'en': 'Innovative Features',
            'ar': 'مزايا مبتكرة',
          },
          'icon': 0xe600,
          'description': <String, String>{
            'en': 'Access to cutting-edge salon management tools',
            'ar': 'الوصول إلى أدوات إدارة صالونات متقدمة',
          },
        },
        <String, dynamic>{
          'id': 'solve_previous_issues',
          'text': <String, String>{
            'en': 'Solve Previous System Issues',
            'ar': 'حل مشكلات نظام سابق',
          },
          'icon': 0xe116,
          'description': <String, String>{
            'en': 'Fix problems you faced with other platforms',
            'ar': 'إصلاح المشاكل التي واجهتها مع منصات أخرى',
          },
        },
      ],
    },

    'top_features': <String, dynamic>{
      'title': <String, String>{
        'en': 'Select your top 3 most needed features',
        'ar': 'اختر أهم 3 مزايا تحتاجها',
      },
      'max_selections': 3,
      'options': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'reservation_management',
          'text': <String, String>{
            'en': 'Smart Reservation Management',
            'ar': 'إدارة الحجوزات الذكية',
          },
          'icon': 0xe122,
          'description': <String, String>{
            'en': 'Efficiently manage appointments and bookings',
            'ar': 'إدارة المواعيد والحجوزات بكفاءة',
          },
        },
        <String, dynamic>{
          'id': 'staff_management',
          'text': <String, String>{
            'en': 'Staff Management',
            'ar': 'إدارة الموظفين',
          },
          'icon': 0xe486,
          'description': <String, String>{
            'en': 'Track staff schedules, performance, and commissions',
            'ar': 'تتبع جداول الموظفين والأداء والعمولات',
          },
        },
        <String, dynamic>{
          'id': 'financial_reports',
          'text': <String, String>{
            'en': 'Financial Reports & Analytics',
            'ar': 'التقارير المالية والتحليلات',
          },
          'icon': 0xe083, // Icons.analytics
          'description': <String, String>{
            'en': 'Track revenue, expenses, and profitability',
            'ar': 'تتبع الإيرادات والمصروفات والربحية',
          },
        },
        <String, dynamic>{
          'id': 'inventory_management',
          'text': <String, String>{
            'en': 'Inventory Management',
            'ar': 'إدارة المخزون',
          },
          'icon': 0xe349, // Icons.inventory
          'description': <String, String>{
            'en': 'Track products and supplies',
            'ar': 'تتبع المنتجات والمستلزمات',
          },
        },
        <String, dynamic>{
          'id': 'customer_management',
          'text': <String, String>{
            'en': 'Customer Management (CRM)',
            'ar': 'إدارة العملاء',
          },
          'icon': 0xe491, // Icons.person
          'description': <String, String>{
            'en': 'Build customer profiles and history',
            'ar': 'بناء ملفات تعريف العملاء والتاريخ',
          },
        },
        <String, dynamic>{
          'id': 'pos_payments',
          'text': <String, String>{
            'en': 'Point of Sale & Payments',
            'ar': 'نقاط البيع والمدفوعات',
          },
          'icon': 0xe481, // Icons.payment
          'description': <String, String>{
            'en': 'Quick checkout and multiple payment methods',
            'ar': 'دفع سريع وطرق دفع متعددة',
          },
        },
        <String, dynamic>{
          'id': 'marketing_tools',
          'text': <String, String>{
            'en': 'Marketing & Promotions',
            'ar': 'التسويق والعروض الترويجية',
          },
          'icon': 0xe138, // Icons.campaign
          'description': <String, String>{
            'en': 'SMS, notifications, and special offers',
            'ar': 'رسائل نصية وإشعارات وعروض خاصة',
          },
        },
        <String, dynamic>{
          'id': 'online_booking',
          'text': <String, String>{
            'en': 'Online Booking Portal',
            'ar': 'بوابة الحجز عبر الإنترنت',
          },
          'icon': 0xe6dd, // Icons.web
          'description': <String, String>{
            'en': 'Let customers book online 24/7',
            'ar': 'السماح للعملاء بالحجز عبر الإنترنت على مدار الساعة',
          },
        },
      ],
    },

    // ========== PHASE 3: SUPPORT & COMPLETION ==========

    // Screen 7: Support Assignment
    'support_assignment': <String, dynamic>{
      'title': <String, String>{
        'en': 'Would you like to schedule a support call?',
        'ar': 'هل ترغب في جدولة مكالمة دعم؟',
      },
      'subtitle': <String, String>{
        'en': 'Shareek team is ready to help you get started',
        'ar': 'فريق شريك مستعد لمساعدتك على الانطلاق',
      },
      'options': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'schedule_support',
          'text': <String, String>{'en': 'Yes', 'ar': 'نعم'},
          'icon': 0xe156,
          'description': <String, String>{
            'en': 'Get personalized guidance from our team',
            'ar': 'احصل على إرشادات شخصية من فريقنا',
          },
        },
        <String, dynamic>{
          'id': 'no_support',
          'text': <String, String>{'en': 'No', 'ar': 'لا'},
          'icon': 0xe16a,
          'description': <String, String>{
            'en': 'Skip for now and explore on your own',
            'ar': 'تخطي الآن واستكشف بنفسك',
          },
        },
      ],
    },

    // Screen 8: Summary & Start
    'summary': <String, dynamic>{
      'title': <String, String>{
        'en': 'Your expectations are our priority',
        'ar': 'توقعاتك أولويتنا',
      },
      'subtitle': <String, String>{
        'en': "Let's start turning them into profits",
        'ar': 'لنبدأ بتحويلها إلى أرباح',
      },
      'description': <String, String>{
        'en': 'Review your selections and start your journey with Shareek',
        'ar': 'راجع اختياراتك وابدأ رحلتك مع شريك',
      },
    },
  };
}
