import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/services/text_formatter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/form_validator.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/service_type.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/price_input_formatter.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/service_editing/cubit/service_editing_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/outline_radio_button.dart';

@RoutePage()
class ServiceEditingView extends StatelessWidget {
  final Service? service;
  final bool isNewService;
  final List<ServiceType> availableServiceTypes;

  const ServiceEditingView({
    required this.availableServiceTypes,
    super.key,
    this.service,
  }) : isNewService = service == null;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final String languageCode = context.languageCode;
    PlatformFile? serviceImage;
    final Size size = MediaQuery.of(context).size;
    final TextEditingController priceController = TextEditingController(
      text: service?.price.toString(),
    );
    final AppServices appServices = GetIt.I<AppServices>();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isNewService
                ? LocaleKeys.adding_new_service.tr()
                : LocaleKeys.edit_service.tr(),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: BlocProvider<ServiceEditingCubit>(
            create: (BuildContext context) => ServiceEditingCubit(
              ServicesRepository(
                salonId: appServices.salon?.id ?? '',
                userId: appServices.user?.id ?? '',
                isUserSpecialist: appServices.user?.isSpecialist ?? false,
                apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              ),
              image: service?.imgUrl,
              serviceType: service == null
                  ? null
                  : availableServiceTypes.firstWhereOrNull(
                      (ServiceType element) =>
                          element.id == service?.serviceTypeId,
                    ),
              price: service?.price,
              isActive: service?.enabled ?? true,
            ),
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
                          child: BlocBuilder<ServiceEditingCubit,
                              ServiceEditingState>(
                            buildWhen: (
                              ServiceEditingState previous,
                              ServiceEditingState current,
                            ) =>
                                previous.image != current.image,
                            builder: (
                              BuildContext context,
                              ServiceEditingState state,
                            ) =>
                                GestureDetector(
                              onTap: () async {
                                // final ImagePicker picker = ImagePicker();
                                //
                                // final XFile? pickedFile = await picker.pickImage(
                                //   source: ImageSource.gallery,
                                // );

                                // Pick a single file
                                FilePickerResult? result = await FilePicker
                                    .platform
                                    .pickFiles(type: FileType.image);

                                final PlatformFile? pickedFile =
                                    result?.files.first;

                                if (pickedFile != null) {
                                  serviceImage = pickedFile;
                                  context
                                      .read<ServiceEditingCubit>()
                                      .setImage(pickedFile.name);
                                }
                              },
                              child: Stack(
                                children: <Widget>[
                                  CircleAvatar(
                                    radius: 40,
                                    backgroundColor: kWhiteColor200,
                                    backgroundImage: service?.imgUrl == null
                                        ? serviceImage == null
                                            ? null
                                            : kIsWeb
                                                ? MemoryImage(
                                                    serviceImage!.bytes!,
                                                  )
                                                : Image.file(
                                                    File(serviceImage!.path!),
                                                  ).image
                                        : CachedNetworkImageProvider(
                                            service!.imgUrl!,
                                          ),
                                    child: service?.imgUrl == null &&
                                            serviceImage == null
                                        ? const Icon(
                                            Icons.add_photo_alternate_outlined,
                                            color: kDarkWhiteColor500,
                                          )
                                        : null,
                                  ),

                                  // Edit image icon
                                  if (service?.imgUrl != null ||
                                      serviceImage != null)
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
                          child: isNewService
                              ? BlocBuilder<ServiceEditingCubit,
                                  ServiceEditingState>(
                                  buildWhen: (
                                    ServiceEditingState previous,
                                    ServiceEditingState current,
                                  ) =>
                                      previous.serviceType !=
                                      current.serviceType,
                                  builder: (
                                    BuildContext context,
                                    ServiceEditingState state,
                                  ) =>
                                      GestureDetector(
                                    onTap: () {
                                      final TextEditingController
                                          arNameController =
                                          TextEditingController();
                                      final TextEditingController
                                          enNameController =
                                          TextEditingController();
                                      final FocusNode enNameFocusNode =
                                          FocusNode();
                                      ServiceType? selectedServiceType =
                                          state.serviceType;
                                      final GlobalKey<FormState> formKey =
                                          GlobalKey<FormState>();
                                      CustomBottomSheet.show(
                                        context,
                                        title: LocaleKeys.all_services.tr(),
                                        height: size.height * 0.8,
                                        onConfirm: () {
                                          if (selectedServiceType == null &&
                                              arNameController.text.isBlank &&
                                              enNameController.text.isBlank) {
                                            return context.showWarningSnackBar(
                                              message: LocaleKeys
                                                  .you_should_specify_the_service
                                                  .tr(),
                                            );
                                          }

                                          if (selectedServiceType != null) {
                                            context
                                                .read<ServiceEditingCubit>()
                                                .setServiceType(
                                                  selectedServiceType!,
                                                );
                                            Navigator.pop(
                                              context,
                                            );
                                          } else {
                                            if (formKey.currentState!
                                                .validate()) {
                                              context
                                                  .read<ServiceEditingCubit>()
                                                  .setServiceType(
                                                    ServiceType(
                                                      arName:
                                                          arNameController.text,
                                                      enName:
                                                          enNameController.text,
                                                    ),
                                                  );
                                              Navigator.pop(
                                                context,
                                              );
                                            }
                                          }
                                        },
                                        widget: Padding(
                                          padding:
                                              const EdgeInsets.only(top: 20.0),
                                          child: Form(
                                            key: formKey,
                                            child: StatefulBuilder(
                                              builder: (
                                                BuildContext context,
                                                setState,
                                              ) =>
                                                  Column(
                                                children: <Widget>[
                                                  Expanded(
                                                    child:
                                                        SingleChildScrollView(
                                                      child: Column(
                                                        children:
                                                            availableServiceTypes
                                                                .map(
                                                          (
                                                            ServiceType
                                                                serviceType,
                                                          ) {
                                                            final bool
                                                                isSelected =
                                                                selectedServiceType ==
                                                                    serviceType;
                                                            return GestureDetector(
                                                              behavior:
                                                                  HitTestBehavior
                                                                      .opaque,
                                                              onTap: () {
                                                                enNameController
                                                                    .clear();
                                                                arNameController
                                                                    .clear();
                                                                setState(() {
                                                                  selectedServiceType =
                                                                      serviceType;
                                                                });
                                                              },
                                                              child: Container(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .symmetric(
                                                                  vertical:
                                                                      12.0,
                                                                ),
                                                                margin:
                                                                    const EdgeInsets
                                                                        .only(
                                                                  bottom: 12.0,
                                                                ),
                                                                decoration:
                                                                    kContainerDecoration
                                                                        .copyWith(
                                                                  color: isSelected
                                                                      ? kPrimaryColor100
                                                                      : kWhiteColor,
                                                                  border: Border
                                                                      .all(
                                                                    color: isSelected
                                                                        ? kPrimaryColor
                                                                        : kWhiteColor200,
                                                                  ),
                                                                ),
                                                                child: Row(
                                                                  children: <Widget>[
                                                                    // CheckBox widget
                                                                    OutlineRadioButton<
                                                                        ServiceType>(
                                                                      value:
                                                                          serviceType,
                                                                      groupValue:
                                                                          selectedServiceType,
                                                                      onChanged: (
                                                                        ServiceType?
                                                                            value,
                                                                      ) =>
                                                                          setState(() {
                                                                        selectedServiceType =
                                                                            serviceType;
                                                                      }),
                                                                    ),

                                                                    Padding(
                                                                      padding:
                                                                          const EdgeInsetsDirectional
                                                                              .only(
                                                                        end:
                                                                            8.0,
                                                                      ),
                                                                      child:
                                                                          Text(
                                                                        serviceType.getName(
                                                                              languageCode,
                                                                            ) ??
                                                                            '',
                                                                        style: textTheme
                                                                            .titleMedium
                                                                            ?.copyWith(
                                                                          color:
                                                                              kDarkWhiteColor500,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        ).toList(),
                                                      ),
                                                    ),
                                                  ),

                                                  // If the service type is not in the list
                                                  // Add it
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      vertical: 12.0,
                                                    ),
                                                    child: Row(
                                                      children: <Widget>[
                                                        // Horizontal line
                                                        Expanded(
                                                          child: Container(
                                                            height: 1,
                                                            color:
                                                                kWhiteColor200,
                                                          ),
                                                        ),

                                                        // Add new service type
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 12.0,
                                                          ),
                                                          child: Text(
                                                            LocaleKeys
                                                                .add_service_manually
                                                                .tr(),
                                                            style: textTheme
                                                                .titleMedium
                                                                ?.copyWith(
                                                              color:
                                                                  kDarkWhiteColor400,
                                                            ),
                                                          ),
                                                        ),
                                                        // Horizontal line
                                                        Expanded(
                                                          child: Container(
                                                            height: 1,
                                                            color:
                                                                kWhiteColor200,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),

                                                  // Arabic name
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      vertical: 8,
                                                    ),
                                                    child: BorderlessTextField(
                                                      controller:
                                                          arNameController,
                                                      textInputAction:
                                                          TextInputAction.next,
                                                      onEditingComplete: () =>
                                                          enNameFocusNode
                                                              .requestFocus(),
                                                      style: textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      labelWidget: RichText(
                                                        text: TextSpan(
                                                          text: LocaleKeys
                                                              .enter_ar_package_name
                                                              .tr(),
                                                          style: textTheme
                                                              .bodyLarge
                                                              ?.copyWith(
                                                            color:
                                                                kDarkWhiteColor400,
                                                          ),
                                                          children: <TextSpan>[
                                                            TextSpan(
                                                              text: ' *',
                                                              style: textTheme
                                                                  .titleMedium
                                                                  ?.copyWith(
                                                                color:
                                                                    kRedColor,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      onChanged:
                                                          (String value) {
                                                        selectedServiceType =
                                                            null;
                                                        setState(() {});
                                                      },
                                                      suffixWidget:
                                                          arNameController.text
                                                                  .isNotEmpty
                                                              ? GestureDetector(
                                                                  onTap: () {
                                                                    arNameController
                                                                        .clear();
                                                                    // context
                                                                    //     .read<
                                                                    //         ServicesPackageEditingCubit>()
                                                                    //     .setArName('');
                                                                  },
                                                                  child:
                                                                      const Icon(
                                                                    Icons.close,
                                                                    color:
                                                                        kBlackColor,
                                                                  ),
                                                                )
                                                              : null,
                                                      validator: (
                                                        String? value,
                                                      ) =>
                                                          selectedServiceType ==
                                                                      null &&
                                                                  enNameController
                                                                      .text
                                                                      .isEmpty
                                                              ? FormValidator
                                                                  .required(
                                                                  value,
                                                                  LocaleKeys
                                                                      .enter_service_name_in_ar
                                                                      .tr(),
                                                                )
                                                              : null,
                                                    ),
                                                  ),

                                                  // English name
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      vertical: 8,
                                                    ),
                                                    child: BorderlessTextField(
                                                      controller:
                                                          enNameController,
                                                      focusNode:
                                                          enNameFocusNode,
                                                      style: textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      labelWidget: RichText(
                                                        text: TextSpan(
                                                          text: LocaleKeys
                                                              .enter_en_package_name
                                                              .tr(),
                                                          style: textTheme
                                                              .bodyLarge
                                                              ?.copyWith(
                                                            color:
                                                                kDarkWhiteColor400,
                                                          ),
                                                          children: <TextSpan>[
                                                            TextSpan(
                                                              text: ' *',
                                                              style: textTheme
                                                                  .titleMedium
                                                                  ?.copyWith(
                                                                color:
                                                                    kRedColor,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      onChanged:
                                                          (String value) {
                                                        selectedServiceType =
                                                            null;

                                                        setState(() {});
                                                      },
                                                      suffixWidget:
                                                          enNameController.text
                                                                  .isNotEmpty
                                                              ? GestureDetector(
                                                                  onTap: () {
                                                                    enNameController
                                                                        .clear();
                                                                    // context
                                                                    //     .read<
                                                                    //         ServicesPackageEditingCubit>()
                                                                    //     .setEnName('');
                                                                  },
                                                                  child:
                                                                      const Icon(
                                                                    Icons.close,
                                                                    color:
                                                                        kBlackColor,
                                                                  ),
                                                                )
                                                              : null,
                                                      validator: (
                                                        String? value,
                                                      ) =>
                                                          selectedServiceType ==
                                                                      null &&
                                                                  arNameController
                                                                      .text
                                                                      .isEmpty
                                                              ? FormValidator
                                                                  .required(
                                                                  value,
                                                                  LocaleKeys
                                                                      .enter_service_name_in_en
                                                                      .tr(),
                                                                )
                                                              : null,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                    child: BorderlessTextField(
                                      enabled: false,
                                      initialValue: state.serviceType
                                          ?.getName(languageCode),
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w400,
                                      ),
                                      labelWidget: RichText(
                                        text: TextSpan(
                                          text: LocaleKeys.determine_the_service
                                              .tr(),
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: kDarkWhiteColor400,
                                          ),
                                          children: <TextSpan>[
                                            TextSpan(
                                              text: ' *',
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                color: kRedColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      suffixWidget: const Icon(
                                        Icons.expand_more_outlined,
                                        color: kBlackColor,
                                      ),
                                      validator: (String? value) =>
                                          FormValidator.required(
                                        value,
                                        LocaleKeys
                                            .you_should_specify_the_service
                                            .tr(),
                                      ),
                                    ),
                                  ),
                                )
                              : BorderlessTextField(
                                  initialValue:
                                      service?.getName(languageCode) ?? 'null',
                                  style: textTheme.titleMedium?.copyWith(
                                    color: kDarkWhiteColor500,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  labelWidget: RichText(
                                    text: TextSpan(
                                      text: LocaleKeys.the_service.tr(),
                                      style: textTheme.titleMedium?.copyWith(
                                        color: kWhiteColor300,
                                      ),
                                      children: <InlineSpan>[
                                        TextSpan(
                                          text: ' *',
                                          style:
                                              textTheme.titleMedium?.copyWith(
                                            color: kRedColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  enabled: false,
                                ),
                        ),

                        // Price
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: BlocBuilder<ServiceEditingCubit,
                              ServiceEditingState>(
                            buildWhen: (
                              ServiceEditingState previous,
                              ServiceEditingState current,
                            ) =>
                                previous.price != current.price,
                            builder: (
                              BuildContext context,
                              ServiceEditingState state,
                            ) =>
                                BorderlessTextField(
                              controller: priceController,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w400,
                              ),
                              labelWidget: RichText(
                                text: TextSpan(
                                  text: LocaleKeys.price_including_tax.tr(),
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: kDarkWhiteColor400,
                                  ),
                                  children: <TextSpan>[
                                    TextSpan(
                                      text: ' *',
                                      style: textTheme.titleMedium?.copyWith(
                                        color: kRedColor,
                                      ),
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
                                    const EdgeInsetsDirectional.only(end: 12.0),
                                child: Text(
                                  LocaleKeys.sar.tr(),
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                              suffixWidget: priceController.text.isNotEmpty
                                  ? GestureDetector(
                                      onTap: () {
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
                                  .setPrice(double.tryParse(value) ?? 0),
                              validator: (String? value) =>
                                  FormValidator.required(
                                value,
                                LocaleKeys.please_enter_the_service_price.tr(),
                              ),
                            ),
                          ),
                        ),

                        // Status
                        BlocBuilder<ServiceEditingCubit, ServiceEditingState>(
                          buildWhen: (
                            ServiceEditingState previous,
                            ServiceEditingState current,
                          ) =>
                              previous.isActive != current.isActive,
                          builder: (
                            BuildContext context,
                            ServiceEditingState state,
                          ) =>
                              Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                BlocBuilder<ServiceEditingCubit, ServiceEditingState>(
                  builder: (BuildContext context, ServiceEditingState state) =>
                      Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: IndicatorButton(
                      onPressed: () async => formKey.currentState!.validate()
                          ? context
                              .read<ServiceEditingCubit>()
                              .submit(context: context)
                          : null,
                      alignment: Alignment.bottomCenter,
                      isLoading: state.requestStatus.isLoading,
                      onLoadingText: LocaleKeys.saving_changes.tr(),
                      text: state.requestStatus.isLoading
                          ? LocaleKeys.saving_changes.tr()
                          : LocaleKeys.save_changes.tr(),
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
