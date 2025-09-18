import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/price_input_formatter.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/service_editing/cubit/service_editing_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';

@RoutePage()
class ServiceEditingView extends StatefulWidget {
  final Service? service;
  final bool isNewService;
  final Function(Service)? onServiceCreated;
  final Function(Service)? onServiceUpdated;
  final bool isSetupFlow;

  const ServiceEditingView({
    super.key,
    this.service,
    this.onServiceCreated,
    this.onServiceUpdated,
    this.isSetupFlow = false,
  }) : isNewService = service == null;

  @override
  State<ServiceEditingView> createState() => _ServiceEditingViewState();
}

class _ServiceEditingViewState extends State<ServiceEditingView> {
  late final bool isNewService = widget.isNewService;
  late final bool isSetupFlow = widget.isSetupFlow;
  PlatformFile? serviceImage;
  late final TextEditingController nameController;
  late final TextEditingController priceController;
  final AppServices appServices = GetIt.I<AppServices>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final FocusNode priceFocusNode = FocusNode();
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;

  bool isFunctionActionAccessible() => appServices.isFunctionAccessible(
    action: FunctionAction.other,
    showSheet: true,
    context: context,
  );

  void _resetFormAndState(BuildContext context) {
    formKey.currentState?.reset();
    nameController.clear();
    priceController.clear();
    priceFocusNode.unfocus();
    setState(() {
      serviceImage = null;
    });

    // Reset cubit state if needed
    if (context.mounted) {
      context.read<ServiceEditingCubit>().resetState();
    }
  }

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.service?.name);
    priceController = TextEditingController(
      text: widget.service?.price.toString(),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    priceFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return Container(
      decoration: kLinearGradientDecoration.copyWith(
        color: isSetupFlow ? kTransparent : null,
      ),
      child: Scaffold(
        appBar: isSetupFlow
            ? null
            : AppBar(
                title: Text(
                  widget.isNewService
                      ? LocaleKeys.adding_new_service.tr()
                      : LocaleKeys.edit_service.tr(),
                ),
              ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<ServiceEditingCubit>(
                create: (BuildContext context) => ServiceEditingCubit(
                  ServicesRepository(
                    salonId: appServices.salon?.id ?? '',
                    userId: appServices.user?.id ?? '',
                    apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                  ),
                  serviceType: widget.service?.name,
                  price: widget.service?.price,
                  isActive: widget.service?.isActive ?? true,
                  originalService: widget.service,
                ),
              ),
              BlocProvider<UserSettingsCubit>.value(
                value: GetIt.I<UserSettingsCubit>(),
              ),
            ],
            child: Stack(
              children: <Widget>[
                SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      children: <Widget>[
                        // Service image
                        Padding(
                          padding: const EdgeInsets.only(top: 20.0, bottom: 12),
                          child: BlocBuilder<ServiceEditingCubit, ServiceEditingState>(
                            buildWhen:
                                (
                                  ServiceEditingState previous,
                                  ServiceEditingState current,
                                ) =>
                                    previous.requestStatus !=
                                        current.requestStatus ||
                                    previous.image != current.image,
                            builder:
                                (
                                  BuildContext context,
                                  ServiceEditingState state,
                                ) => GestureDetector(
                                  onTap: () async =>
                                      state.requestStatus.isLoading
                                      ? null
                                      : DeviceHelper.pickImage().then(
                                          (
                                            Either<String, FilePickerResult?>
                                            value,
                                          ) => value.fold(
                                            (String l) => CustomSnackBar.error(
                                              context,
                                              message: l,
                                            ),
                                            (FilePickerResult? result) async {
                                              final PlatformFile? pickedFile =
                                                  result?.files.first;

                                              if (pickedFile != null) {
                                                serviceImage = pickedFile;
                                                final MultipartFile image =
                                                    await pickedFile
                                                        .createMultipartFile();
                                                if (context.mounted) {
                                                  context
                                                      .read<
                                                        ServiceEditingCubit
                                                      >()
                                                      .setImage(image);
                                                }
                                              }
                                            },
                                          ),
                                        ),
                                  child: Stack(
                                    children: <Widget>[
                                      CircleAvatar(
                                        radius: 40,
                                        backgroundColor: kWhiteColor200,
                                        backgroundImage: serviceImage == null
                                            ? widget
                                                          .service
                                                          ?.imgUrl
                                                          .isNotBlank ??
                                                      false
                                                  ? CachedNetworkImageProvider(
                                                      widget.service?.imgUrl ??
                                                          '',
                                                    )
                                                  : null
                                            : kIsWeb
                                            ? MemoryImage(serviceImage!.bytes!)
                                            : Image.file(
                                                File(serviceImage!.path!),
                                              ).image,
                                        child:
                                            (widget.service?.imgUrl.isBlank ??
                                                    true) &&
                                                serviceImage == null
                                            ? const Icon(
                                                Icons
                                                    .add_photo_alternate_outlined,
                                                color: kDarkWhiteColor500,
                                              )
                                            : null,
                                      ),

                                      // Edit image icon
                                      Positioned(
                                        bottom: 0,
                                        right: 0,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: kPrimaryColor,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.edit_outlined,
                                            color: kBlackColor,
                                            size: 18,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                          ),
                        ),

                        // Service type
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child:
                              BlocBuilder<
                                ServiceEditingCubit,
                                ServiceEditingState
                              >(
                                buildWhen:
                                    (
                                      ServiceEditingState previous,
                                      ServiceEditingState current,
                                    ) =>
                                        previous.requestStatus !=
                                            current.requestStatus ||
                                        previous.name != current.name,
                                builder:
                                    (
                                      BuildContext context,
                                      ServiceEditingState state,
                                    ) => BorderlessTextField(
                                      controller: nameController,
                                      textInputAction: TextInputAction.next,
                                      enabled: !state.requestStatus.isLoading,
                                      autofocus: true,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w400,
                                      ),
                                      labelWidget: RichText(
                                        text: TextSpan(
                                          text: LocaleKeys.service_name.tr(),
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: kBlackColor900,
                                          ),
                                          children: <TextSpan>[
                                            TextSpan(
                                              text: ' *',
                                              style: textTheme.titleMedium
                                                  ?.copyWith(color: kRedColor),
                                            ),
                                          ],
                                        ),
                                      ),
                                      onChanged: (String value) => context
                                          .read<ServiceEditingCubit>()
                                          .setServiceName(value.trim()),
                                      onEditingComplete: () => FocusScope.of(
                                        context,
                                      ).requestFocus(priceFocusNode),
                                      suffixWidget: state.name.isBlank
                                          ? null
                                          : GestureDetector(
                                              onTap: () {
                                                if (state
                                                    .requestStatus
                                                    .isLoading) {
                                                  return;
                                                }

                                                nameController.clear();
                                                context
                                                    .read<ServiceEditingCubit>()
                                                    .setServiceName('');
                                              },
                                              child: const Icon(
                                                Icons.close,
                                                color: kBlackColor,
                                              ),
                                            ),
                                      validator: (String? value) =>
                                          FormValidator.required(
                                            value,
                                            LocaleKeys.enter_service_name.tr(),
                                          ),
                                    ),
                              ),
                        ),

                        // Price
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child:
                              BlocBuilder<
                                ServiceEditingCubit,
                                ServiceEditingState
                              >(
                                buildWhen:
                                    (
                                      ServiceEditingState previous,
                                      ServiceEditingState current,
                                    ) =>
                                        previous.requestStatus !=
                                            current.requestStatus ||
                                        previous.price != current.price,
                                builder:
                                    (
                                      BuildContext context,
                                      ServiceEditingState state,
                                    ) => BorderlessTextField(
                                      controller: priceController,
                                      focusNode: priceFocusNode,
                                      enabled: !state.requestStatus.isLoading,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w400,
                                      ),
                                      labelWidget: RichText(
                                        text: TextSpan(
                                          text: LocaleKeys.price_including_tax
                                              .tr(),
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: kBlackColor900,
                                          ),
                                          children: <TextSpan>[
                                            TextSpan(
                                              text: ' *',
                                              style: textTheme.titleMedium
                                                  ?.copyWith(color: kRedColor),
                                            ),
                                          ],
                                        ),
                                      ),
                                      keyboardType: TextInputType.number,
                                      inputFormatters: <TextInputFormatter>[
                                        PriceInputFormatter(),
                                      ],
                                      prefixWidget: Padding(
                                        padding:
                                            const EdgeInsetsDirectional.only(
                                              end: 12.0,
                                            ),
                                        child:
                                            BlocSelector<
                                              UserSettingsCubit,
                                              UserSettingsState,
                                              Currency?
                                            >(
                                              selector:
                                                  (UserSettingsState state) =>
                                                      state
                                                          .salonSettings
                                                          ?.currency,
                                              builder:
                                                  (
                                                    BuildContext context,
                                                    Currency? currency,
                                                  ) => MoneyText(
                                                    currency:
                                                        currency?.code ?? '',
                                                    value: null,
                                                    currencyStyle: textTheme
                                                        .headlineLarge
                                                        ?.copyWith(
                                                          color:
                                                              kDarkWhiteColor500,
                                                        ),
                                                  ),
                                            ),
                                      ),
                                      suffixWidget:
                                          priceController.text.isNotEmpty
                                          ? GestureDetector(
                                              onTap: () {
                                                if (state
                                                    .requestStatus
                                                    .isLoading) {
                                                  return;
                                                }

                                                priceController.clear();
                                                context
                                                    .read<ServiceEditingCubit>()
                                                    .setPrice(0);
                                              },
                                              child: const Icon(
                                                Icons.close,
                                                color: kBlackColor,
                                              ),
                                            )
                                          : null,
                                      onChanged: (String value) => context
                                          .read<ServiceEditingCubit>()
                                          .setPrice(
                                            double.tryParse(value) ?? 0,
                                          ),
                                      validator: (String? value) =>
                                          FormValidator.required(
                                            value,
                                            LocaleKeys
                                                .please_enter_the_service_price
                                                .tr(),
                                          ),
                                    ),
                              ),
                        ),

                        // Status
                        BlocBuilder<ServiceEditingCubit, ServiceEditingState>(
                          buildWhen:
                              (
                                ServiceEditingState previous,
                                ServiceEditingState current,
                              ) => previous.isActive != current.isActive,
                          builder:
                              (
                                BuildContext context,
                                ServiceEditingState state,
                              ) => Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Text(
                                      LocaleKeys.service_status.tr(),
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),

                                    // Switch
                                    Switch(
                                      value: state.isActive,
                                      onChanged: (bool value) => context
                                          .read<ServiceEditingCubit>()
                                          .setServiceStatus(value),
                                    ),
                                  ],
                                ),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Save button
                SafeArea(
                  top: false,
                  child: BlocBuilder<ServiceEditingCubit, ServiceEditingState>(
                    builder: (BuildContext context, ServiceEditingState state) => Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      child: IndicatorButton(
                        alignment: Alignment.bottomCenter,
                        isLoading: state.requestStatus.isLoading,
                        onLoadingText: isNewService
                            ? LocaleKeys.creating_service.tr()
                            : LocaleKeys.saving_changes.tr(),
                        text: isNewService
                            ? LocaleKeys.create_new_service.tr()
                            : LocaleKeys.save_changes.tr(),
                        onPressed: () async {
                          if (state.requestStatus.isLoading) {
                            return;
                          }
                          if (!isFunctionActionAccessible()) {
                            // Analytics: form validation failed (function not accessible)
                            _eventSender?.addEvent(
                              AnalyticsEvent(
                                _eventTags.formFieldInvalid,
                                properties: <String, dynamic>{
                                  'item_name': 'service_form',
                                  'result': 'validation_failed',
                                  'reason': 'function_not_accessible',
                                  'salon_id': appServices.salon?.id,
                                },
                              ),
                            );
                            return;
                          }
                          if (!widget.isNewService &&
                              !state.isThereAnyChanges) {
                            CustomSnackBar.warning(
                              context,
                              message: LocaleKeys.there_are_no_changes_to_save
                                  .tr(),
                            );
                            // Analytics: form validation failed (no changes to save)
                            _eventSender?.addEvent(
                              AnalyticsEvent(
                                _eventTags.formFieldInvalid,
                                properties: <String, dynamic>{
                                  'item_name': 'service_form',
                                  'result': 'validation_failed',
                                  'reason': 'no_changes_to_save',
                                  'salon_id': appServices.salon?.id,
                                },
                              ),
                            );
                            return;
                          }
                          if (formKey.currentState!.validate()) {
                            if (widget.isNewService) {
                              await context
                                  .read<ServiceEditingCubit>()
                                  .createService()
                                  .then((Either<String, Service> value) {
                                    value.fold(
                                      (String l) {
                                        context.showErrorSnackBar(message: l);
                                        // Analytics: create failed
                                        _eventSender?.addEvent(
                                          AnalyticsEvent(
                                            _eventTags.formFieldValidated,
                                            properties: <String, dynamic>{
                                              'item_name': 'service_form',
                                              'result': 'create_failed',
                                              'reason': l,
                                              'salon_id': appServices.salon?.id,
                                            },
                                          ),
                                        );
                                      },
                                      (Service r) async {
                                        if (isSetupFlow) {
                                          // Show success message
                                          context.showSuccessSnackBar(
                                            message: LocaleKeys
                                                .service_created_successfully
                                                .tr(),
                                          );

                                          // Reset form and state for setup flow
                                          _resetFormAndState(context);
                                          widget.onServiceCreated?.call(r);
                                        } else {
                                          widget.onServiceCreated?.call(r);
                                          await context.appRouter.maybePop();
                                          if (context.mounted) {
                                            context.showSuccessSnackBar(
                                              message: LocaleKeys
                                                  .service_created_successfully
                                                  .tr(),
                                            );
                                          }
                                        }
                                        // Analytics: create success
                                        _eventSender?.addEvent(
                                          AnalyticsEvent(
                                            _eventTags.formFieldValidated,
                                            properties: <String, dynamic>{
                                              'item_name': 'service_form',
                                              'result': 'create_success',
                                              'service_id': r.id,
                                              'salon_id': appServices.salon?.id,
                                            },
                                          ),
                                        );
                                      },
                                    );
                                  });
                            } else {
                              await context
                                  .read<ServiceEditingCubit>()
                                  .updateService(service: widget.service!)
                                  .then(
                                    (
                                      Either<String, Service> value,
                                    ) => value.fold(
                                      (String l) {
                                        context.showErrorSnackBar(message: l);
                                        // Analytics: update failed
                                        _eventSender?.addEvent(
                                          AnalyticsEvent(
                                            _eventTags.formFieldValidated,
                                            properties: <String, dynamic>{
                                              'item_name': 'service_form',
                                              'result': 'update_failed',
                                              'reason': l,
                                              'service_id': widget.service?.id,
                                              'salon_id': appServices.salon?.id,
                                            },
                                          ),
                                        );
                                      },
                                      (Service r) async {
                                        if (isSetupFlow) {
                                          // Show success message
                                          context.showSuccessSnackBar(
                                            message: LocaleKeys
                                                .updated_successfully
                                                .tr(),
                                          );

                                          // Reset form and state for setup flow
                                          _resetFormAndState(context);
                                          widget.onServiceUpdated?.call(r);
                                        } else {
                                          widget.onServiceUpdated?.call(r);
                                          await context.appRouter.maybePop();
                                          if (context.mounted) {
                                            context.showSuccessSnackBar(
                                              message: LocaleKeys
                                                  .successfully_confirmed
                                                  .tr(),
                                            );
                                          }
                                        }
                                        // Analytics: update success
                                        _eventSender?.addEvent(
                                          AnalyticsEvent(
                                            _eventTags.formFieldValidated,
                                            properties: <String, dynamic>{
                                              'item_name': 'service_form',
                                              'result': 'update_success',
                                              'service_id': r.id,
                                              'salon_id': appServices.salon?.id,
                                            },
                                          ),
                                        );
                                      },
                                    ),
                                  );
                            }
                          } else {
                            // Analytics: form validation failed (invalid fields)
                            _eventSender?.addEvent(
                              AnalyticsEvent(
                                _eventTags.formFieldInvalid,
                                properties: <String, dynamic>{
                                  'item_name': 'service_form',
                                  'result': 'validation_failed',
                                  'reason': 'invalid_fields',
                                  'salon_id': appServices.salon?.id,
                                },
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
