import 'package:dynamic_page/dynamic_page.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';

class RemoteTermsDataSource extends AbstractRepository {
  RemoteTermsDataSource({
    required super.apiBaseHelper,
    required super.userId,
    required super.salonId,
  });

  Future<Either<ApiException, List<WidgetData>>>
      getTermsAndConditionsWidgets() async {
    try {
      if (true) {
        await Future.delayed(const Duration(milliseconds: 500));

        final List<Map<String, dynamic>> jsonData =
            _getTermsAndConditionsData();
        final List<WidgetData> widgets = jsonData
            .map((Map<String, dynamic> map) => DynamicWidgetHelper.fromMap(map))
            .toList();

        return Right<ApiException, List<WidgetData>>(widgets);
      } else {
        final Response<dynamic> response =
            await apiBaseHelper.get(endpoint: Endpoints.termsPage);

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

  List<Map<String, dynamic>> _getTermsAndConditionsData() =>
      <Map<String, dynamic>>[
        <String, dynamic>{
          'type': 'header',
          'title': 'آخر تحديث: ٣٠ يوليو ٢٠٢٥',
          'items': <Map<String, Object>>[
            <String, Object>{
              'background_color': '#1959A096',
              'text_color': '#666666',
              'border_radius': 12,
              'font_size': 14,
            }
          ],
        },
        <String, dynamic>{
          'type': 'space',
          'height': 24,
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'سياسة الخصوصية لتطبيق شريك',
          'items': <Map<String, String>>[
            <String, String>{
              'style': 'section',
              'icon': 'info',
              'content':
                  'تطبيق شريك هو منصة SaaS مملوكة لشركة ثلاث أقطاب القابضة، المسجلة في المملكة العربية السعودية، ويُستخدم لإدارة وتشغيل الصالونات ومراكز التجميل. نحرص على حماية خصوصيتك وبياناتك الشخصية ونتعامل معها بكل شفافية ومسؤولية.',
            }
          ],
        },
        <String, dynamic>{
          'type': 'divider',
          'items': <Map<String, Object>>[
            <String, Object>{
              'thickness': 1,
              'vertical_margin': 8,
              'color': '#EFEFF0',
            },
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'المعلومات التي نقوم بجمعها',
          'items': <Map<String, String>>[
            <String, String>{
              'style': 'section',
              'icon': 'data_collection',
              'content':
                  'نقوم بجمع أنواع مختلفة من المعلومات لتقديم خدماتنا وتحسين تجربة المستخدم، وتشمل:\nأ. المعلومات التي يقدمها المستخدم:\n• الاسم، البريد الإلكتروني، رقم الهاتف.\n• بيانات العمل مثل اسم الصالون، الموقع، الموظفين.\n• معلومات الدفع والفوترة.\nب. المعلومات التي يتم جمعها تلقائيًا:\n• نوع الجهاز ونظام التشغيل.\n• عنوان الـ IP، لغة الجهاز، وسجل الاستخدام.\n• بيانات الموقع الجغرافي (بموافقتك).',
            }
          ],
        },
        <String, dynamic>{
          'type': 'divider',
          'items': <Map<String, Object>>[
            <String, Object>{
              'thickness': 1,
              'vertical_margin': 8,
              'color': '#EFEFF0',
            },
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'كيف نستخدم البيانات',
          'items': <Map<String, String>>[
            <String, String>{
              'style': 'section',
              'icon': 'data_usage',
              'content':
                  '• توفير وتحسين خدمات إدارة الصالونات.\n• إرسال الإشعارات والمراسلات المتعلقة بالخدمة.\n• تحليل الأداء وتحسين جودة الخدمة.\n• الالتزام بالمتطلبات القانونية والتنظيمية.\n• دعم خصائص تعتمد على الذكاء الاصطناعي إن وُجدت، مثل التوصيات أو التحليلات الذكية.',
            }
          ],
        },
        <String, dynamic>{
          'type': 'divider',
          'items': <Map<String, Object>>[
            <String, Object>{
              'thickness': 1,
              'vertical_margin': 8,
              'color': '#EFEFF0',
            },
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'مشاركة البيانات',
          'items': <Map<String, String>>[
            <String, String>{
              'style': 'section',
              'icon': 'share',
              'content':
                  'نحن لا نبيع بياناتك الشخصية، ولكن قد نشاركها مع:\n• مزودي الخدمات (مثل بوابات الدفع، خدمات الإشعارات).\n• الجهات التنظيمية عند الطلب وفقًا للقانون.\n• شركاء موثوقين لأغراض تحليل البيانات أو الدعم الفني.\n• خدمات الطرف الثالث مثل Google Maps، Firebase، Stripe وغيرها، مع التزامها بسياسات الخصوصية الخاصة بها.',
            }
          ],
        },
        <String, dynamic>{
          'type': 'divider',
          'items': <Map<String, Object>>[
            <String, Object>{
              'thickness': 1,
              'vertical_margin': 8,
              'color': '#EFEFF0',
            },
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'حماية البيانات',
          'items': <Map<String, String>>[
            <String, String>{
              'style': 'section',
              'icon': 'security',
              'content':
                  'نستخدم إجراءات حماية تقنية وتنظيمية مثل:\n• التشفير باستخدام SSL.\n• التحكم في الوصول والصلاحيات.\n• نسخ احتياطي دوري للبيانات.\n• أنظمة كشف الانتهاكات والهجمات المحتملة.',
            }
          ],
        },
        <String, dynamic>{
          'type': 'divider',
          'items': <Map<String, Object>>[
            <String, Object>{
              'thickness': 1,
              'vertical_margin': 8,
              'color': '#EFEFF0',
            },
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'الاحتفاظ بالبيانات',
          'items': <Map<String, String>>[
            <String, String>{
              'style': 'section',
              'icon': 'data_storage',
              'content':
                  'نحتفظ ببيانات المستخدمين طالما أن الحساب نشط أو عند الحاجة للامتثال للمتطلبات القانونية أو لتقديم الدعم.',
            }
          ],
        },
        <String, dynamic>{
          'type': 'divider',
          'items': <Map<String, Object>>[
            <String, Object>{
              'thickness': 1,
              'vertical_margin': 8,
              'color': '#EFEFF0',
            },
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'حقوق المستخدم',
          'items': <Map<String, String>>[
            <String, String>{
              'style': 'section',
              'icon': 'user_rights',
              'content':
                  'وفقًا لقوانين حماية البيانات في المملكة العربية السعودية ومصر والإمارات وبعض قوانين الخصوصية الدولية مثل GDPR، يحق للمستخدم:\n• الوصول إلى البيانات الخاصة به.\n• طلب تعديل أو حذف بياناته.\n• سحب الموافقة (إذا تم الاعتماد عليها في المعالجة).\n• طلب نقل بياناته إلى خدمة أخرى (Data Portability).\nلطلب تنفيذ أي من هذه الحقوق، يمكن التواصل معنا عبر البريد الإلكتروني أدناه.',
            }
          ],
        },
        <String, dynamic>{
          'type': 'divider',
          'items': <Map<String, Object>>[
            <String, Object>{
              'thickness': 1,
              'vertical_margin': 8,
              'color': '#EFEFF0',
            },
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'خصوصية الأطفال',
          'items': <Map<String, String>>[
            <String, String>{
              'style': 'section',
              'icon': 'child_protection',
              'content':
                  'لا يستهدف تطبيق شريك المستخدمين دون عمر 13 عامًا. في حال علمنا أننا جمعنا بيانات من طفل دون هذا العمر، فسيتم حذفها فورًا.',
            }
          ],
        },
        <String, dynamic>{
          'type': 'divider',
          'items': <Map<String, Object>>[
            <String, Object>{
              'thickness': 1,
              'vertical_margin': 8,
              'color': '#EFEFF0',
            },
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'ملفات تعريف الارتباط (Cookies)',
          'items': <Map<String, String>>[
            <String, String>{
              'style': 'section',
              'icon': 'cookie_policy',
              'content':
                  'نستخدم ملفات تعريف الارتباط وتقنيات مشابهة لتحسين الأداء وتخصيص المحتوى. يمكن للمستخدم التحكم في إعدادات المتصفح أو إعدادات التطبيق لتعطيل ملفات الارتباط، لكن ذلك قد يؤثر على وظائف معينة.',
            }
          ],
        },
        <String, dynamic>{
          'type': 'divider',
          'items': <Map<String, Object>>[
            <String, Object>{
              'thickness': 1,
              'vertical_margin': 8,
              'color': '#EFEFF0',
            },
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'التخزين والنقل الدولي للبيانات',
          'items': <Map<String, String>>[
            <String, String>{
              'style': 'section',
              'icon': 'data_transfer',
              'content':
                  'قد يتم نقل بياناتك وتخزينها في خوادم خارج بلدك، بما في ذلك الاتحاد الأوروبي أو الولايات المتحدة، مع الالتزام بنفس معايير الحماية.',
            }
          ],
        },
        <String, dynamic>{
          'type': 'divider',
          'items': <Map<String, Object>>[
            <String, Object>{
              'thickness': 1,
              'vertical_margin': 8,
              'color': '#EFEFF0',
            },
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'إدارة الحوادث والانتهاكات',
          'items': <Map<String, String>>[
            <String, String>{
              'style': 'section',
              'icon': 'security_incidents',
              'content':
                  'نقوم بمراقبة الأنظمة واكتشاف أي خرق أمني محتمل، وإذا تم الكشف عن خرق يُعرض بيانات المستخدمين للخطر، سنقوم بإبلاغ المستخدمين والجهات المختصة خلال فترة زمنية معقولة وفقًا للقانون.',
            }
          ],
        },
        <String, dynamic>{
          'type': 'divider',
          'items': <Map<String, Object>>[
            <String, Object>{
              'thickness': 1,
              'vertical_margin': 8,
              'color': '#EFEFF0',
            },
          ],
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'التحديثات على سياسة الخصوصية',
          'items': <Map<String, String>>[
            <String, String>{
              'style': 'section',
              'icon': 'policy_updates',
              'content':
                  'قد نقوم بتحديث هذه السياسة من وقت لآخر. سيتم إشعار المستخدمين عبر التطبيق أو البريد الإلكتروني بأي تغييرات جوهرية.',
            }
          ],
        },
        <String, dynamic>{
          'type': 'divider',
          'items': <Map<String, Object>>[
            <String, Object>{
              'thickness': 1,
              'vertical_margin': 8,
              'color': '#EFEFF0',
            },
          ],
        },
        <String, dynamic>{
          'type': 'space',
          'height': 16,
        },
        <String, dynamic>{
          'type': 'paragraph',
          'title': 'التواصل معنا',
          'items': <Map<String, String>>[
            <String, String>{
              'style': 'section',
              'icon': 'email_contact',
              'content':
                  'إذا كان لديك أي استفسار أو طلب يتعلق بسياسة الخصوصية، يمكنك التواصل معنا عبر البريد الإلكتروني:',
            }
          ],
        },
        <String, dynamic>{
          'type': 'button',
          'title': 'للاستفسارات',
          'items': <Map<String, Object>>[
            <String, Object>{
              'style': 'text',
              'text': 'support@sharikapp.com',
              'text_color': '#59A096',
              'full_width': true,
              'size': 'large',
              'action': 'external',
              'path': 'mailto:support@sharikapp.com',
            }
          ],
        },
        <String, dynamic>{
          'type': 'space',
          'height': 16,
        },
        <String, dynamic>{
          'type': 'button',
          'title': 'موافق',
          'items': <Map<String, Object>>[
            <String, Object>{
              'style': 'elevated',
              'text': 'موافق',
              'full_width': true,
              'size': 'large',
              'background_color': '#59A096',
              'text_color': '#FFFFFF',
              'action': 'close',
            }
          ],
        },
        <String, dynamic>{
          'type': 'space',
          'height': 32,
        },
      ];
}
