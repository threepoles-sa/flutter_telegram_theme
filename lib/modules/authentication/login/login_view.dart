import 'dart:convert';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/bloc_build_context_x.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/appointment.dart';
import 'package:salon_template/data/models/invoice_data.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/specialist.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/invoice_helper.dart';
import 'package:salon_template/helper/language_sheet.dart';
import 'package:salon_template/modules/authentication/login/cubit/login_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/utilities/app_functions.dart';
import 'package:salon_template/widgets/indicator_button.dart';

@RoutePage()
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  String phoneNumber = '';
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final String templateJson = '''
{
    "header": {
        "row": {
            "main_axis_alignment": "space_between",
            "children": {
                "text": {
                    "value": "salon_name"
                },
                "column": {
                    "children": [
                        {
                            "text": {
                                "value": "رقم الموعد"
                            }
                        },
                        {
                            "text": {
                                "value": "appointment_id"
                            }
                        }
                    ]
                }
            }
        }
    },
    "content": {
        "text": {
            "value": "salon_name"
        },
        "horizontal_line": {
            "color": "#ff0000",
            "height": 20.0,
            "width": 600.0
        },
        "sized_box": {
            "height": 30.0
        },
        "services_table": {
            "border_color": "#7967db",
            "border_width": 10.0,
            "header_text_size": 20.0,
            "header_font_weight": "bold",
            "header_text_color": "#ff0000",
            "header_titles": {
              "service_price": "السعر",
              "service_name": "الخدمة",
              "service_counter": "#"
             },
            "cell_font_size": 35.0,
            "cell_text_color": "#ff0000",
            "cell_font_weight": "normal",
            "cell_alignment": "center",
            "footer_row": {
              "service_counter": "الخدمة",
              "service_price": "total_price"
            }
        },
        "sized_box1": {
            "height": 50.0,
            "child": {
                "center": {
                    "child": {
                        "text": {
                            "value": "total_price"
                        }
                    }
                }
            }
        },
        "horizontal_line1": {
            "color": "#ff0000",
            "height": 20.0,
            "width": 600.0
        },
        "services_table1": {}
    },
    "footer": {
        "text": {
            "value": "salon_name",
            "font_size": 60.0,
            "color": "#ff0000"
        }
    }
}
''';

  late final Map<String, dynamic> templateData = jsonDecode(templateJson);

  final InvoiceData invoiceData = InvoiceData(
    appointment: Appointment(
      appointmentId: 1,
      actualPrice: 100.0,
      discount: 10.0,
      paymentMethod: 'cash',
      totalPriceCash: 90.0,
      totalPriceCredit: 0.0,
      id: '1',
      salonId: '1',
      active: true,
      createdBy: '1',
      date: DateTime.now(),
      finishTime: DateTime.now(),
      isDeleted: false,
      closingCause: '',
      isAccepted: true,
      salonImage: 'https://via.placeholder.com/150',
      salonName: 'Salon Name',
      services: <Service>[
        Service(
          id: '11',
          price: 100.0,
          stageServiceId: '1',
          nameAr: 'حلاقة شعر',
          nameEn: 'Service Name',
          orderCount: 2,
        ),
      ],
      servicesPackage: const <ServicesPackage>[],
      tax: 3,
      totalPrice: 100.0,
      startTime: DateTime.now(),
      totalTax: 2,
      clientPhoneNumber: '966123456789',
      clientName: 'User Name',
      specialistId: '1',
      timeCreated: DateTime.now(),
      salonPos: PlaceGeometry(
        latitude: 0.0,
        longitude: 0.0,
        address: 'Address',
        geohash: 'geohash',
      ),
    ),
    salonName: 'Saloneee',
    specialist: Specialist(
      id: '1',
      name: 'Specialist Name',
      imageUrl: 'https://via.placeholder.com/150',
      active: true,
      avgWaitTime: 10,
      nationality: 'sa',
      phoneNumber: '966123456789',
      salonId: '1',
    ),
    creatorName: 'Creator Name',
  );

  Future<void> _submitForm(BuildContext context) async {
    // Build the PDF appointment content
    // InvoiceHelper.buildPdfAppointmentContent(
    //   context,
    //   invoiceData: invoiceData,
    // );

    final InvoiceHelper invoiceHelper =
        await InvoiceHelper.init(invoiceData: invoiceData);

    invoiceHelper.createCustomInvoice(
      context: context,
      template: templateData,
      invoiceData: invoiceData,
    );
    logger.i(templateData);
    // if (phoneNumber.length < 9) {
    //   CustomSnackBar.warning(
    //     this.context,
    //     message: LocaleKeys.you_must_enter_the_phone_number_correctly.tr(),
    //   );
    //   return;
    // }
    //
    // if (formKey.currentState?.validate() ?? false) {
    //   context.read<LoginCubit>().startLogin(phoneNumber);
    // } else {
    //   CustomSnackBar.error(this.context);
    // }
  }

  void _changeAccountType(BuildContext context, bool isUserSpecialist) =>
      context.read<LoginCubit>().changeAccountType(isUserSpecialist);

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final StackRouter appRouter = context.appRouter;

    return Scaffold(
      body: Container(
        margin: kScaffoldPadding,
        child: BlocProvider<LoginCubit>(
          create: (BuildContext context) =>
              LoginCubit(UserRepository(apiBaseHelper: context.apiBaseHelper)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Language button
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () =>
                      LanguageSheet.show(context, context.languageCode),
                  icon: const Icon(Icons.language),
                ),
              ),

              // Page title
              const Spacer(),
              Text(LocaleKeys.welcome_back.tr(), style: textTheme.titleLarge),
              const Spacer(),

              // Phone number field
              Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: IntlPhoneField(
                        textInputAction: TextInputAction.next,
                        initialCountryCode: 'SA',
                        decoration: kMainTextFieldDecoration.copyWith(
                          counterText: '',
                          hintText: LocaleKeys.phone_number.tr(),
                        ),
                        invalidNumberMessage:
                            LocaleKeys.invalid_mobile_number.tr(),
                        showDropdownIcon: false,
                        dropdownTextStyle:
                            textTheme.bodyMedium?.copyWith(color: kGrayColor),
                        showCountryFlag: false,
                        inputFormatters: kPhoneNumberFormatter,
                        countries: kCountries,
                        onChanged: (PhoneNumber value) =>
                            phoneNumber = value.completeNumber.substring(1),
                        validator: (PhoneNumber? phoneNumber) =>
                            AppFunctions.intlPhoneFieldValidator(
                          phoneNumber,
                          phoneNumberErrorMessage: LocaleKeys
                              .you_must_enter_the_phone_number_correctly
                              .tr(),
                        ),
                        onCountryChanged: (Country country) => phoneNumber =
                            AppFunctions.onIntlPhoneFieldCountryChanged(
                          country: country,
                          phoneNumber: phoneNumber,
                        ),
                        onSubmitted: (String value) {
                          Focus.of(context).unfocus();
                        },
                      ),
                    ),
                  ],
                ),
              ),
              kVerticalSpace,

              // Account type
              BlocBuilder<LoginCubit, LoginState>(
                buildWhen: (LoginState previous, LoginState current) =>
                    previous.isUserSpecialist != current.isUserSpecialist,
                builder: (BuildContext context, LoginState state) => Center(
                  child: ToggleButtons(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(10),
                    ),
                    constraints: BoxConstraints(
                      minWidth: size.width * 0.40,
                    ),
                    onPressed: (int selected) =>
                        _changeAccountType(context, selected == 1),
                    fillColor: kPrimaryColor,
                    isSelected: <bool>[
                      // Manager
                      !state.isUserSpecialist,

                      // Specialist
                      state.isUserSpecialist,
                    ],
                    children: <Widget>[
                      // Manager
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          LocaleKeys.manager.tr(),
                          style: textTheme.bodyMedium?.copyWith(
                            color: !state.isUserSpecialist
                                ? Colors.white
                                : kPrimaryColor,
                          ),
                        ),
                      ),

                      // Specialist
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          LocaleKeys.specialist.tr(),
                          style: textTheme.bodyMedium?.copyWith(
                            color: state.isUserSpecialist
                                ? Colors.white
                                : kPrimaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              // Login button
              BlocBuilder<LoginCubit, LoginState>(
                buildWhen: (LoginState previous, LoginState current) {
                  if (current.loginStatus == RequestStatus.success) {
                    appRouter.push(OtpRoute(phoneNumber: phoneNumber));
                  }

                  return previous.loginStatus != current.loginStatus;
                },
                builder: (BuildContext context, LoginState state) =>
                    IndicatorButton(
                  onPressed: () => _submitForm(context),
                  isLoading: state.isLoading,
                  text: LocaleKeys.login.tr(),
                ),
              ),
              kVerticalSpace,
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
