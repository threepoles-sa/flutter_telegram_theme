import 'package:flutter/material.dart';
import 'package:salon_template/modules/terms_conditions/data/models/terms_model.dart';
import 'package:salon_template/modules/terms_conditions/data/models/terms_section_model.dart';

class TermsRepository {
  TermsModel getTerms() => TermsModel(
        sections: _getTermsSections(),
        lastUpdated: DateTime(2025, 5, 28),
      );

  List<TermsSection> _getTermsSections() => <TermsSection>[
        const TermsSection(
          titleAr: 'سياسة الخصوصية لتطبيق شريك',
          titleEn: 'Sharik App Privacy Policy',
          contentAr:
              'تطبيق شريك هو منصة SaaS مملوكة لشركة ثلاث أقطاب القابضة، المسجلة في المملكة العربية السعودية، ويُستخدم لإدارة وتشغيل الصالونات ومراكز التجميل. نحرص على حماية خصوصيتك وبياناتك الشخصية ونتعامل معها بكل شفافية ومسؤولية.',
          contentEn:
              'Sharik App is a SaaS platform owned by Three Poles Holding Company, registered in Saudi Arabia, and used to manage and operate salons and beauty centers. We are committed to protecting your privacy and personal data and handling it with complete transparency and responsibility.',
          icon: Icons.info_outline,
        ),
        const TermsSection(
          titleAr: 'المعلومات التي نقوم بجمعها',
          titleEn: 'Information We Collect',
          contentAr:
              'نقوم بجمع أنواع مختلفة من المعلومات لتقديم خدماتنا وتحسين تجربة المستخدم، وتشمل:\nأ. المعلومات التي يقدمها المستخدم:\n• الاسم، البريد الإلكتروني، رقم الهاتف.\n• بيانات العمل مثل اسم الصالون، الموقع، الموظفين.\n• معلومات الدفع والفوترة.\nب. المعلومات التي يتم جمعها تلقائيًا:\n• نوع الجهاز ونظام التشغيل.\n• عنوان الـ IP، لغة الجهاز، وسجل الاستخدام.\n• بيانات الموقع الجغرافي (بموافقتك).',
          contentEn:
              'We collect various types of information to provide our services and improve user experience, including:\na. Information provided by the user:\n• Name, email, phone number.\n• Business data such as salon name, location, employees.\n• Payment and billing information.\nb. Information collected automatically:\n• Device type and operating system.\n• IP address, device language, and usage log.\n• Geographic location data (with your consent).',
          icon: Icons.data_usage,
        ),
        const TermsSection(
          titleAr: 'كيف نستخدم البيانات',
          titleEn: 'How We Use Data',
          contentAr:
              '• توفير وتحسين خدمات إدارة الصالونات.\n• إرسال الإشعارات والمراسلات المتعلقة بالخدمة.\n• تحليل الأداء وتحسين جودة الخدمة.\n• الالتزام بالمتطلبات القانونية والتنظيمية.\n• دعم خصائص تعتمد على الذكاء الاصطناعي إن وُجدت، مثل التوصيات أو التحليلات الذكية.',
          contentEn:
              '• Provide and improve salon management services.\n• Send notifications and communications related to the service.\n• Analyze performance and improve service quality.\n• Comply with legal and regulatory requirements.\n• Support AI-powered features if available, such as recommendations or smart analytics.',
          icon: Icons.settings_applications,
        ),
        const TermsSection(
          titleAr: 'مشاركة البيانات',
          titleEn: 'Data Sharing',
          contentAr:
              'نحن لا نبيع بياناتك الشخصية، ولكن قد نشاركها مع:\n• مزودي الخدمات (مثل بوابات الدفع، خدمات الإشعارات).\n• الجهات التنظيمية عند الطلب وفقًا للقانون.\n• شركاء موثوقين لأغراض تحليل البيانات أو الدعم الفني.\n• خدمات الطرف الثالث مثل Google Maps، Firebase، Stripe وغيرها، مع التزامها بسياسات الخصوصية الخاصة بها.',
          contentEn:
              'We do not sell your personal data, but may share it with:\n• Service providers (such as payment gateways, notification services).\n• Regulatory authorities when requested in accordance with law.\n• Trusted partners for data analysis or technical support purposes.\n• Third-party services such as Google Maps, Firebase, Stripe and others, with their commitment to their own privacy policies.',
          icon: Icons.share,
        ),
        const TermsSection(
          titleAr: 'حماية البيانات',
          titleEn: 'Data Protection',
          contentAr:
              'نستخدم إجراءات حماية تقنية وتنظيمية مثل:\n• التشفير باستخدام SSL.\n• التحكم في الوصول والصلاحيات.\n• نسخ احتياطي دوري للبيانات.\n• أنظمة كشف الانتهاكات والهجمات المحتملة.',
          contentEn:
              'We use technical and organizational protection measures such as:\n• SSL encryption.\n• Access control and permissions.\n• Regular data backups.\n• Systems for detecting breaches and potential attacks.',
          icon: Icons.security,
        ),
        const TermsSection(
          titleAr: 'الاحتفاظ بالبيانات',
          titleEn: 'Data Retention',
          contentAr:
              'نحتفظ ببيانات المستخدمين طالما أن الحساب نشط أو عند الحاجة للامتثال للمتطلبات القانونية أو لتقديم الدعم.',
          contentEn:
              'We retain user data as long as the account is active or when needed to comply with legal requirements or provide support.',
          icon: Icons.storage,
        ),
        const TermsSection(
          titleAr: 'حقوق المستخدم',
          titleEn: 'User Rights',
          contentAr:
              'وفقًا لقوانين حماية البيانات في المملكة العربية السعودية ومصر والإمارات وبعض قوانين الخصوصية الدولية مثل GDPR، يحق للمستخدم:\n• الوصول إلى البيانات الخاصة به.\n• طلب تعديل أو حذف بياناته.\n• سحب الموافقة (إذا تم الاعتماد عليها في المعالجة).\n• طلب نقل بياناته إلى خدمة أخرى (Data Portability).\nلطلب تنفيذ أي من هذه الحقوق، يمكن التواصل معنا عبر البريد الإلكتروني أدناه.',
          contentEn:
              'In accordance with data protection laws in Saudi Arabia, Egypt, UAE and some international privacy laws such as GDPR, the user has the right to:\n• Access their personal data.\n• Request modification or deletion of their data.\n• Withdraw consent (if relied upon for processing).\n• Request transfer of their data to another service (Data Portability).\nTo request implementation of any of these rights, you can contact us via the email below.',
          icon: Icons.person_outline,
        ),
        const TermsSection(
          titleAr: 'خصوصية الأطفال',
          titleEn: 'Children\'s Privacy',
          contentAr:
              'لا يستهدف تطبيق شريك المستخدمين دون عمر 13 عامًا. في حال علمنا أننا جمعنا بيانات من طفل دون هذا العمر، فسيتم حذفها فورًا.',
          contentEn:
              'Sharik app does not target users under 13 years of age. If we learn that we have collected data from a child under this age, it will be deleted immediately.',
          icon: Icons.child_care,
        ),
        const TermsSection(
          titleAr: 'ملفات تعريف الارتباط (Cookies)',
          titleEn: 'Cookies',
          contentAr:
              'نستخدم ملفات تعريف الارتباط وتقنيات مشابهة لتحسين الأداء وتخصيص المحتوى. يمكن للمستخدم التحكم في إعدادات المتصفح أو إعدادات التطبيق لتعطيل ملفات الارتباط، لكن ذلك قد يؤثر على وظائف معينة.',
          contentEn:
              'We use cookies and similar technologies to improve performance and customize content. Users can control browser settings or app settings to disable cookies, but this may affect certain functions.',
          icon: Icons.cookie,
        ),
        const TermsSection(
          titleAr: 'التخزين والنقل الدولي للبيانات',
          titleEn: 'International Data Storage and Transfer',
          contentAr:
              'قد يتم نقل بياناتك وتخزينها في خوادم خارج بلدك، بما في ذلك الاتحاد الأوروبي أو الولايات المتحدة، مع الالتزام بنفس معايير الحماية.',
          contentEn:
              'Your data may be transferred and stored on servers outside your country, including the European Union or the United States, with commitment to the same protection standards.',
          icon: Icons.public,
        ),
        const TermsSection(
          titleAr: 'إدارة الحوادث والانتهاكات',
          titleEn: 'Incident and Breach Management',
          contentAr:
              'نقوم بمراقبة الأنظمة واكتشاف أي خرق أمني محتمل، وإذا تم الكشف عن خرق يُعرض بيانات المستخدمين للخطر، سنقوم بإبلاغ المستخدمين والجهات المختصة خلال فترة زمنية معقولة وفقًا للقانون.',
          contentEn:
              'We monitor systems and detect any potential security breaches, and if a breach is detected that puts user data at risk, we will notify users and relevant authorities within a reasonable time frame according to law.',
          icon: Icons.warning_amber_outlined,
        ),
        const TermsSection(
          titleAr: 'التحديثات على سياسة الخصوصية',
          titleEn: 'Privacy Policy Updates',
          contentAr:
              'قد نقوم بتحديث هذه السياسة من وقت لآخر. سيتم إشعار المستخدمين عبر التطبيق أو البريد الإلكتروني بأي تغييرات جوهرية.',
          contentEn:
              'We may update this policy from time to time. Users will be notified via the app or email of any material changes.',
          icon: Icons.update,
        ),
        const TermsSection(
          titleAr: 'التواصل معنا',
          titleEn: 'Contact Us',
          contentAr:
              'إذا كان لديك أي استفسار أو طلب يتعلق بسياسة الخصوصية، يمكنك التواصل معنا عبر:\n📧 privacy@shariktech.com',
          contentEn:
              'If you have any questions or requests regarding the privacy policy, you can contact us via:\n📧 privacy@shariktech.com',
          icon: Icons.contact_mail,
        ),
      ];
}
