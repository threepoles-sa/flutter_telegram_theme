import 'package:dynamic_page/dynamic_page.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';

class RemoteHelpCenterDataSource extends AbstractRepository {
  RemoteHelpCenterDataSource({
    required super.apiBaseHelper,
    required super.userId,
    required super.salonId,
  });
  Future<Either<ApiException, List<WidgetData>>> getHelpCenterWidgets(
    String? query,
  ) async {
    try {
      if (true) {
        await Future.delayed(const Duration(milliseconds: 1000));

        final List<Map<String, dynamic>> jsonData = _getHelpCenterData(query);
        final List<WidgetData> widgets = jsonData
            .map((Map<String, dynamic> map) => DynamicWidgetHelper.fromMap(map))
            .toList();

        return Right<ApiException, List<WidgetData>>(widgets);
      } else {
        final Response<dynamic> response = await apiBaseHelper.get(
          endpoint: query ?? Endpoints.helpCenterPage,
        );

        final List<WidgetData> widgets = (response.data?['data'] as List)
            .map((map) => DynamicWidgetHelper.fromMap(map))
            .toList();

        return Right<ApiException, List<WidgetData>>(
          widgets,
        );
      }
    } catch (e) {
      return Left<ApiException, List<WidgetData>>(
        UnknownException(message: e.toString()),
      );
    }
  }

  List<Map<String, dynamic>> _getHelpCenterData(String? query) {
    switch (query) {
      case null:
        return _getMainHelpCenter();
      case 'account_setup':
        return _getAccountSetupContent();
      case 'privacy':
        return _getPrivacyContent();
      case 'payment':
        return _getPaymentContent();
      case 'technical_support':
        return _getTechnicalSupportContent();
      case 'notifications':
        return _getNotificationsContent();
      case 'app_features':
        return _getAppFeaturesContent();
      default:
        return _getMainHelpCenter();
    }
  }

  /// Main Help Center - Landing Page
  List<Map<String, dynamic>> _getMainHelpCenter() => <Map<String, dynamic>>[
        // Header Section
        <String, dynamic>{
          'type': 'header',
          'title': 'مركز المساعدة',
          'items': <Map<String, Object>>[
            <String, Object>{
              'subtitle': 'نحن هنا لمساعدتك! ابحث عن الإجابات أو تصفح المواضيع',
            }
          ],
        },

        // Popular Topics Grid
        <String, dynamic>{
          'type': 'cardGrid',
          'title': 'المواضيع الشائعة',
          'rows': 2,
          'items': <Map<String, Object>>[
            <String, Object>{
              'title': 'إعداد الحساب',
              'description': 'تعلم كيفية إنشاء وإعداد حسابك الشخصي',
              'icon': 'account_circle',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'account_setup',
            },
            <String, Object>{
              'title': 'المشاركة والخصوصية',
              'description': 'إدارة إعدادات الخصوصية والمشاركة',
              'icon': 'privacy_tip',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'privacy',
            },
            <String, Object>{
              'title': 'الدفع والفواتير',
              'description': 'معلومات حول المدفوعات والاشتراكات',
              'icon': 'payment',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'payment',
            },
            <String, Object>{
              'title': 'الإشعارات',
              'description': 'تخصيص وإدارة الإشعارات',
              'icon': 'notifications',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'notifications',
            },
            <String, Object>{
              'title': 'ميزات التطبيق',
              'description': 'اكتشف جميع ميزات التطبيق المتاحة',
              'icon': 'app_settings_alt',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'app_features',
            },
            <String, Object>{
              'title': 'الدعم الفني',
              'description': 'تواصل مع فريق الدعم',
              'icon': 'support_agent',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'technical_support',
            },
          ],
        },

        // Main FAQ Section
        <String, dynamic>{
          'type': 'faq',
          'title': 'الأسئلة الشائعة',
          'items': <Map<String, Object>>[
            <String, Object>{
              'question': 'كيف يمكنني إنشاء حساب جديد؟',
              'answer':
                  'يمكنك إنشاء حساب جديد من خلال النقر على "تسجيل جديد" في الصفحة الرئيسية، ثم ملء المعلومات المطلوبة.',
            },
            <String, Object>{
              'question': 'هل التطبيق مجاني؟',
              'answer':
                  'نعم، التطبيق مجاني للتحميل والاستخدام. تتوفر بعض الميزات المتقدمة مع الاشتراك المدفوع.',
            },
            <String, Object>{
              'question': 'كيف يمكنني تغيير كلمة المرور؟',
              'answer':
                  'انتقل إلى الإعدادات > الأمان > تغيير كلمة المرور، ثم اتبع الخطوات المطلوبة.',
            },
            <String, Object>{
              'question': 'كيف أتواصل مع الدعم الفني؟',
              'answer':
                  'يمكنك التواصل معنا عبر البريد الإلكتروني أو الدردشة المباشرة من قسم "الدعم الفني".',
            },
          ],
        },

        // Contact Button
        <String, dynamic>{
          'type': 'button',
          'items': <Map<String, Object>>[
            <String, Object>{
              'title': 'تواصل معنا',
              'action': 'external',
              'path': 'mailto:support@example.com',
            },
          ],
        },
      ];

  /// Account Setup Content
  List<Map<String, dynamic>> _getAccountSetupContent() =>
      <Map<String, dynamic>>[
        <String, dynamic>{
          'type': 'header',
          'title': 'إعداد الحساب',
          'items': <Map<String, Object>>[
            <String, Object>{
              'subtitle': 'دليل شامل لإنشاء وإعداد حسابك',
            }
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'خطوات إنشاء الحساب',
          'items': <Map<String, Object>>[
            <String, Object>{
              'content': '1. افتح التطبيق واختر "إنشاء حساب جديد"',
            },
            <String, Object>{
              'content': '2. أدخل عنوان بريدك الإلكتروني ورقم هاتفك',
            },
            <String, Object>{
              'content': '3. اختر كلمة مرور قوية (8 أحرف على الأقل)',
            },
            <String, Object>{
              'content': '4. أكمل عملية التحقق من البريد الإلكتروني',
            },
            <String, Object>{
              'content': '5. أضف صورة شخصية ومعلومات ملفك الشخصي',
            },
          ],
        },
        <String, dynamic>{
          'type': 'faq',
          'title': 'أسئلة شائعة حول الحساب',
          'items': <Map<String, Object>>[
            <String, Object>{
              'question': 'هل يمكنني استخدام رقم هاتف واحد لعدة حسابات؟',
              'answer':
                  'لا، كل رقم هاتف يمكن ربطه بحساب واحد فقط لضمان الأمان.',
            },
            <String, Object>{
              'question': 'ماذا لو نسيت كلمة المرور؟',
              'answer':
                  'يمكنك إعادة تعيين كلمة المرور عبر الرابط "نسيت كلمة المرور" في صفحة تسجيل الدخول.',
            },
            <String, Object>{
              'question': 'كيف يمكنني حذف حسابي؟',
              'answer':
                  'انتقل إلى الإعدادات > إدارة الحساب > حذف الحساب. انتبه أن هذا الإجراء لا يمكن التراجع عنه.',
            },
          ],
        },
        <String, dynamic>{
          'type': 'cardGrid',
          'title': 'مواضيع ذات صلة',
          'rows': 1,
          'items': <Map<String, Object>>[
            <String, Object>{
              'title': 'الخصوصية والأمان',
              'description': 'تعلم كيفية حماية حسابك',
              'icon': 'security',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'privacy',
            },
            <String, Object>{
              'title': 'الإشعارات',
              'description': 'إعداد التنبيهات المناسبة',
              'icon': 'notifications',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'notifications',
            },
          ],
        },
      ];

  /// Privacy Content
  List<Map<String, dynamic>> _getPrivacyContent() => <Map<String, dynamic>>[
        <String, dynamic>{
          'type': 'header',
          'title': 'الخصوصية والأمان',
          'items': <Map<String, Object>>[
            <String, Object>{
              'subtitle': 'احم بياناتك الشخصية وتحكم في خصوصيتك',
            }
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'نحن نحترم خصوصيتك',
          'items': <Map<String, Object>>[
            <String, Object>{
              'content':
                  'خصوصيتك مهمة جداً بالنسبة لنا. نحن نلتزم بحماية معلوماتك الشخصية وعدم مشاركتها مع أطراف ثالثة دون موافقتك.',
            },
            <String, Object>{
              'content':
                  'جميع البيانات محمية بتشفير عالي المستوى ومخزنة في خوادم آمنة.',
            },
          ],
        },
        <String, dynamic>{
          'type': 'cardGrid',
          'title': 'إعدادات الخصوصية',
          'rows': 2,
          'items': <Map<String, Object>>[
            <String, Object>{
              'title': 'ملف شخصي خاص',
              'description': 'اجعل ملفك الشخصي مرئياً للأصدقاء فقط',
              'icon': 'person_lock',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'privacy_profile',
            },
            <String, Object>{
              'title': 'إدارة البيانات',
              'description': 'تحكم في البيانات التي نجمعها',
              'icon': 'data_usage',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'data_management',
            },
            <String, Object>{
              'title': 'المشاركة',
              'description': 'اختر ما تريد مشاركته',
              'icon': 'share',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'sharing_settings',
            },
            <String, Object>{
              'title': 'الحظر والإبلاغ',
              'description': 'إدارة المستخدمين المحظورين',
              'icon': 'block',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'blocking',
            },
          ],
        },
        <String, dynamic>{
          'type': 'faq',
          'title': 'أسئلة الخصوصية',
          'items': <Map<String, Object>>[
            <String, Object>{
              'question': 'ما البيانات التي تجمعونها؟',
              'answer':
                  'نجمع فقط البيانات الضرورية لتشغيل الخدمة مثل الاسم والبريد الإلكتروني ومعلومات الاستخدام الأساسية.',
            },
            <String, Object>{
              'question': 'هل تبيعون بياناتي؟',
              'answer': 'لا، نحن لا نبيع أو نؤجر بياناتك الشخصية لأي طرف ثالث.',
            },
            <String, Object>{
              'question': 'كيف يمكنني حذف بياناتي؟',
              'answer':
                  'يمكنك طلب حذف جميع بياناتك من خلال الإعدادات أو التواصل مع الدعم الفني.',
            },
          ],
        },
      ];

  /// Payment Content
  List<Map<String, dynamic>> _getPaymentContent() => <Map<String, dynamic>>[
        <String, dynamic>{
          'type': 'header',
          'title': 'الدفع والفواتير',
          'items': <Map<String, Object>>[
            <String, Object>{
              'subtitle': 'معلومات شاملة حول المدفوعات والاشتراكات',
            }
          ],
        },
        <String, dynamic>{
          'type': 'cardGrid',
          'title': 'طرق الدفع المتاحة',
          'rows': 2,
          'items': <Map<String, Object>>[
            <String, Object>{
              'title': 'بطاقة ائتمانية',
              'description': 'Visa, Mastercard, American Express',
              'icon': 'credit_card',
            },
            <String, Object>{
              'title': 'محافظ رقمية',
              'description': 'Apple Pay, Google Pay, PayPal',
              'icon': 'account_balance_wallet',
            },
            <String, Object>{
              'title': 'التحويل البنكي',
              'description': 'حوالة مباشرة من البنك',
              'icon': 'account_balance',
            },
            <String, Object>{
              'title': 'العملات المشفرة',
              'description': 'Bitcoin, Ethereum',
              'icon': 'currency_bitcoin',
            },
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'خطط الاشتراك',
          'items': <Map<String, Object>>[
            <String, Object>{
              'content': 'الخطة المجانية: الميزات الأساسية مدى الحياة',
            },
            <String, Object>{
              'content': 'الخطة المميزة: 9.99 دولار شهرياً - ميزات متقدمة',
            },
            <String, Object>{
              'content': 'الخطة الاحترافية: 19.99 دولار شهرياً - جميع الميزات',
            },
          ],
        },
        <String, dynamic>{
          'type': 'faq',
          'title': 'أسئلة الدفع',
          'items': <Map<String, Object>>[
            <String, Object>{
              'question': 'هل يمكنني إلغاء الاشتراك في أي وقت؟',
              'answer':
                  'نعم، يمكنك إلغاء اشتراكك في أي وقت من الإعدادات. سيستمر حتى نهاية الفترة المدفوعة.',
            },
            <String, Object>{
              'question': 'هل تدعمون الاسترداد؟',
              'answer': 'نعم، نوفر استرداد كامل خلال 14 يوم من بداية الاشتراك.',
            },
            <String, Object>{
              'question': 'كيف أحصل على الفاتورة؟',
              'answer':
                  'ستصلك الفاتورة على بريدك الإلكتروني، كما يمكنك تحميلها من قسم "الفواتير" في الإعدادات.',
            },
          ],
        },
        <String, dynamic>{
          'type': 'button',
          'items': <Map<String, Object>>[
            <String, Object>{
              'title': 'ترقية الحساب',
              'description': 'احصل على الميزات المتقدمة',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'upgrade',
            },
          ],
        },
      ];

  /// Technical Support Content
  List<Map<String, dynamic>> _getTechnicalSupportContent() =>
      <Map<String, dynamic>>[
        <String, dynamic>{
          'type': 'header',
          'title': 'الدعم الفني',
          'items': <Map<String, Object>>[
            <String, Object>{
              'subtitle': 'نحن هنا لمساعدتك في حل أي مشكلة تقنية',
            }
          ],
        },
        <String, dynamic>{
          'type': 'cardGrid',
          'title': 'طرق التواصل',
          'rows': 2,
          'items': <Map<String, Object>>[
            <String, Object>{
              'title': 'دردشة مباشرة',
              'description': 'تواصل فوري مع فريق الدعم',
              'icon': 'chat',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'live_chat',
            },
            <String, Object>{
              'title': 'البريد الإلكتروني',
              'description': 'support@example.com',
              'icon': 'email',
              'action': 'external',
              'path': 'mailto:support@example.com',
            },
            <String, Object>{
              'title': 'الهاتف',
              'description': '+966 11 123 4567',
              'icon': 'phone',
              'action': 'external',
              'path': 'tel:+966111234567',
            },
            <String, Object>{
              'title': 'تذكرة دعم',
              'description': 'أرسل طلب دعم مفصل',
              'icon': 'support',
              'action': 'deeplink',
              'path': 'help_center',
              'query': 'create_ticket',
            },
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'قبل التواصل معنا',
          'items': <Map<String, Object>>[
            <String, Object>{
              'content': '• تأكد من أن لديك أحدث إصدار من التطبيق',
            },
            <String, Object>{
              'content': '• جرب إعادة تشغيل التطبيق أو الجهاز',
            },
            <String, Object>{
              'content': '• تحقق من اتصال الإنترنت',
            },
            <String, Object>{
              'content': '• راجع الأسئلة الشائعة أدناه',
            },
          ],
        },
        <String, dynamic>{
          'type': 'faq',
          'title': 'مشاكل شائعة وحلولها',
          'items': <Map<String, Object>>[
            <String, Object>{
              'question': 'التطبيق لا يعمل بشكل صحيح',
              'answer':
                  'جرب إغلاق التطبيق تماماً وإعادة فتحه. إذا استمرت المشكلة، احذف التطبيق وأعد تحميله.',
            },
            <String, Object>{
              'question': 'لا أتلقى الإشعارات',
              'answer':
                  'تحقق من إعدادات الإشعارات في التطبيق وفي إعدادات الجهاز. تأكد من تفعيل الإشعارات.',
            },
            <String, Object>{
              'question': 'التطبيق بطيء جداً',
              'answer':
                  'تأكد من وجود مساحة كافية على الجهاز وإغلاق التطبيقات الأخرى غير المستخدمة.',
            },
          ],
        },
      ];

  /// Notifications Content
  List<Map<String, dynamic>> _getNotificationsContent() =>
      <Map<String, dynamic>>[
        <String, dynamic>{
          'type': 'header',
          'title': 'إدارة الإشعارات',
          'items': <Map<String, Object>>[
            <String, Object>{
              'subtitle': 'تخصيص الإشعارات حسب احتياجاتك',
            }
          ],
        },
        <String, dynamic>{
          'type': 'cardGrid',
          'title': 'أنواع الإشعارات',
          'rows': 2,
          'items': <Map<String, Object>>[
            <String, Object>{
              'title': 'إشعارات فورية',
              'description': 'رسائل ومكالمات جديدة',
              'icon': 'notifications_active',
            },
            <String, Object>{
              'title': 'التحديثات',
              'description': 'تحديثات التطبيق والنظام',
              'icon': 'system_update',
            },
            <String, Object>{
              'title': 'التذكيرات',
              'description': 'تذكيرات المهام والمواعيد',
              'icon': 'schedule',
            },
            <String, Object>{
              'title': 'الأخبار',
              'description': 'آخر الأخبار والمقالات',
              'icon': 'newspaper',
            },
          ],
        },
        <String, dynamic>{
          'type': 'faq',
          'title': 'أسئلة الإشعارات',
          'items': <Map<String, Object>>[
            <String, Object>{
              'question': 'كيف أوقف إشعارات معينة؟',
              'answer':
                  'انتقل إلى الإعدادات > الإشعارات واختر نوع الإشعار الذي تريد إيقافه.',
            },
            <String, Object>{
              'question': 'لماذا لا أتلقى إشعارات؟',
              'answer':
                  'تحقق من إعدادات الإشعارات في الهاتف وتأكد من السماح للتطبيق بإرسال الإشعارات.',
            },
          ],
        },
      ];

  /// App Features Content
  List<Map<String, dynamic>> _getAppFeaturesContent() => <Map<String, dynamic>>[
        <String, dynamic>{
          'type': 'header',
          'title': 'ميزات التطبيق',
          'items': <Map<String, Object>>[
            <String, Object>{
              'subtitle': 'اكتشف جميع الإمكانيات المتاحة',
            }
          ],
        },
        <String, dynamic>{
          'type': 'image',
          'width': 420,
          'height': 240,
          'items': <Map<String, Object>>[
            <String, Object>{
              'image_url':
                  'https://plus.unsplash.com/premium_photo-1687819872154-9d4fd3cb7cca?q=80&w=1974&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
              'alt_text': 'ميزات التطبيق',
            }
          ],
        },
        <String, dynamic>{
          'type': 'cardGrid',
          'title': 'الميزات الرئيسية',
          'rows': 3,
          'items': <Map<String, Object>>[
            <String, Object>{
              'title': 'واجهة سهلة',
              'description': 'تصميم بسيط وسهل الاستخدام',
              // 'icon': 'touch_app',
            },
            <String, Object>{
              'title': 'أمان عالي',
              'description': 'حماية متقدمة لبياناتك',
              // 'icon': 'security',
            },
            <String, Object>{
              'title': 'دعم متعدد اللغات',
              'description': 'متوفر بالعربية والإنجليزية',
              // 'icon': 'language',
            },
            <String, Object>{
              'title': 'مزامنة سحابية',
              'description': 'بياناتك متاحة على جميع أجهزتك',
              // 'icon': 'cloud_sync',
            },
            <String, Object>{
              'title': 'وضع الظلام',
              'description': 'تبديل بين الثيم الفاتح والداكن',
              'icon': 'dark_mode',
            },
            <String, Object>{
              'title': 'دعم أصحاب الهمم',
              'description': 'ميزات إمكانية الوصول',
              'icon': 'accessibility',
            },
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'التحديثات القادمة',
          'items': <Map<String, Object>>[
            <String, Object>{
              'content': 'مزامنة محسّنة مع الخدمات السحابية',
            },
            <String, Object>{
              'content': 'ثيمات جديدة وتخصيص أكثر',
            },
            <String, Object>{
              'content': 'محرك بحث محسّن',
            },
            <String, Object>{
              'content': 'دعم أجهزة إضافية',
            },
          ],
        },
      ];
}
