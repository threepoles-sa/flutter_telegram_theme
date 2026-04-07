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
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/core/services/image_compression_service.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/helper/delete_confirmation_sheet.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/price_input_formatter.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/service_editing/cubit/service_editing_cubit.dart';
import 'package:salon_template/themes/v2/app_palette.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/helper/max_length_formatter.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';

@RoutePage()
class ServiceEditingView extends StatefulWidget {
  final Service? service;
  final bool isNewService;
  final Function(Service)? onServiceCreated;
  final Function(Service)? onServiceUpdated;
  final bool isSetupFlow;
  final List<Service>? existingServices;

  const ServiceEditingView({
    super.key,
    this.service,
    this.onServiceCreated,
    this.onServiceUpdated,
    this.isSetupFlow = false,
    this.existingServices,
  }) : isNewService = service == null;

  @override
  State<ServiceEditingView> createState() => _ServiceEditingViewState();
}

class _ServiceEditingViewState extends State<ServiceEditingView> {
  late final bool isNewService = widget.isNewService;
  late final bool isSetupFlow = widget.isSetupFlow;
  PlatformFile? serviceImage;
  late final TextEditingController nameController;
  late final TextEditingController descriptionController;
  late final TextEditingController durationController;
  late final TextEditingController priceController;
  final AppServices appServices = GetIt.I<AppServices>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final FocusNode descriptionFocusNode = FocusNode();
  final FocusNode durationFocusNode = FocusNode();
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

  String _formatDurationValue(Duration? duration) =>
      DateTimeHelper.formatDuration(
        duration: duration,
        defaultDuration: isNewService
            ? const Duration(minutes: 30)
            : (duration ?? Duration.zero),
      );

  void _resetFormAndState(BuildContext context) {
    formKey.currentState?.reset();
    nameController.clear();
    descriptionController.clear();
    durationController.text = _formatDurationValue(const Duration(minutes: 30));
    priceController.clear();
    descriptionFocusNode.unfocus();
    durationFocusNode.unfocus();
    priceFocusNode.unfocus();
    setState(() {
      serviceImage = null;
    });

    // Reset cubit state if needed
    if (context.mounted) {
      context.read<ServiceEditingCubit>().resetState();
    }
  }

  /// Get the service name from serviceKey, supporting both translation and fallback formatting
  String _getServiceName(String serviceKey) {
    // Try to get translated name
    final String translatedName = serviceKey.tr();

    // If translation exists (not same as key), return it
    if (translatedName != serviceKey) {
      return translatedName;
    }

    // Fallback: format the key (replace underscores with spaces and capitalize)
    return serviceKey
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (String word) =>
              word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1),
        )
        .join(' ');
  }

  /// Get available placeholder services by filtering out existing services
  List<String> _getAvailablePlaceholderServices(ServiceEditingState state) {
    if (!isSetupFlow || widget.existingServices == null) {
      return <String>[];
    }

    final List<Service> existingServices = widget.existingServices!;
    final List<String> commonServices = AppStrings.servicesTypes;

    return commonServices.where((String serviceKey) {
      // Hide the selected placeholder after successful creation
      if (serviceKey == state.selectedPlaceholderKey) {
        return false;
      }

      final String serviceName = _getServiceName(serviceKey);
      return !existingServices.any(
        (Service s) => s.name.toLowerCase() == serviceName.toLowerCase(),
      );
    }).toList();
  }

  /// Handle placeholder service selection
  void _onPlaceholderServiceTapped(BuildContext context, String serviceKey) {
    final String serviceName = _getServiceName(serviceKey);

    // Set the service name in the form
    nameController.text = serviceName;

    // Update cubit state
    context.read<ServiceEditingCubit>().setServiceName(serviceName);

    // Focus on price field
    FocusScope.of(context).requestFocus(priceFocusNode);

    // Scroll to top to show the form
    setState(() {
      // Rebuild to show the form is populated
    });
  }

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.service?.name);
    descriptionController = TextEditingController(
      text: widget.service?.description,
    );
    durationController = TextEditingController(
      text: _formatDurationValue(widget.service?.duration),
    );
    priceController = TextEditingController(
      text: widget.service?.price.toString(),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    descriptionFocusNode.dispose();
    durationController.dispose();
    durationFocusNode.dispose();
    priceController.dispose();
    priceFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return Container(
      decoration: linearGradientDecoration(
        context,
      ).copyWith(color: isSetupFlow ? kTransparent : null),
      child: Scaffold(
        backgroundColor: isSetupFlow ? kTransparent : null,
        appBar: isSetupFlow
            ? null
            : AppBar(
                leading: NavigationHelper.buildBackButton(context),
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
                  description: widget.service?.description,
                  duration: widget.service?.duration,
                  price: widget.service?.price,
                  isActive: widget.service?.isActive ?? true,
                  originalService: widget.service,
                ),
              ),
              BlocProvider<UserSettingsCubit>.value(
                value: GetIt.I<UserSettingsCubit>(),
              ),
            ],
            child: Column(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                      top: 16,
                      bottom: isSetupFlow ? 120 : 16,
                    ),
                    child: Form(
                      key: formKey,
                      child: Column(
                        children: <Widget>[
                          // Service image
                          Padding(
                            padding: const EdgeInsets.only(
                              top: 20.0,
                              bottom: 12,
                            ),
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
                                              (String l) =>
                                                  CustomSnackBar.error(
                                                    context,
                                                    message: l,
                                                  ),
                                              (FilePickerResult? result) async {
                                                final PlatformFile? pickedFile =
                                                    result?.files.first;

                                                if (pickedFile != null) {
                                                  serviceImage = pickedFile;
                                                  final PlatformFile?
                                                  compressed =
                                                      await GetIt.I<
                                                            ImageCompressionService
                                                          >()
                                                          .compressImage(
                                                            platformFile:
                                                                pickedFile,
                                                            quality: 70,
                                                          );
                                                  final MultipartFile image =
                                                      await (compressed ??
                                                              pickedFile)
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
                                          backgroundColor:
                                              context.appColors.outline,
                                          backgroundImage: serviceImage == null
                                              ? widget
                                                            .service
                                                            ?.imgUrl
                                                            .isNotBlank ??
                                                        false
                                                    ? CachedNetworkImageProvider(
                                                        widget
                                                                .service
                                                                ?.imgUrl ??
                                                            '',
                                                      )
                                                    : null
                                              : kIsWeb
                                              ? MemoryImage(
                                                  serviceImage!.bytes!,
                                                )
                                              : Image.file(
                                                  File(serviceImage!.path!),
                                                ).image,
                                          child:
                                              (widget.service?.imgUrl.isBlank ??
                                                      true) &&
                                                  serviceImage == null
                                              ? Icon(
                                                  Icons
                                                      .add_photo_alternate_outlined,
                                                  color: context
                                                      .appColors
                                                      .onSurfaceHint,
                                                )
                                              : null,
                                        ),

                                        // Edit image icon
                                        Positioned(
                                          bottom: 0,
                                          right: 0,
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: context.appColors.primary,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.edit_outlined,
                                              color: AppPalette.black,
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
                                        labelWidget: Text.rich(
                                          TextSpan(
                                            text: LocaleKeys.service_name.tr(),
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                  color: context
                                                      .appColors
                                                      .onSurfaceSecondary,
                                                ),
                                            children: <TextSpan>[
                                              TextSpan(
                                                text: ' *',
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                      color: context
                                                          .appColors
                                                          .error,
                                                    ),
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
                                                      .read<
                                                        ServiceEditingCubit
                                                      >()
                                                      .setServiceName('');
                                                },
                                                child: Icon(
                                                  Icons.close,
                                                  color: context
                                                      .appColors
                                                      .onSurface,
                                                ),
                                              ),
                                        validator: (String? value) =>
                                            FormValidator.required(
                                              value,
                                              LocaleKeys.enter_service_name
                                                  .tr(),
                                            ),
                                      ),
                                ),
                          ),

                          // Duration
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
                                          previous.duration != current.duration,
                                  builder:
                                      (
                                        BuildContext context,
                                        ServiceEditingState state,
                                      ) {
                                        final String formattedDuration =
                                            _formatDurationValue(
                                              state.duration,
                                            );
                                        if (durationController.text !=
                                            formattedDuration) {
                                          durationController.text =
                                              formattedDuration;
                                        }

                                        return BorderlessTextField(
                                          controller: durationController,
                                          focusNode: durationFocusNode,
                                          enabled:
                                              !state.requestStatus.isLoading,
                                          readOnly: true,
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w400,
                                              ),
                                          labelWidget: Text.rich(
                                            TextSpan(
                                              text: LocaleKeys.service_duration
                                                  .tr(),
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
                                            Icons.access_time_outlined,
                                          ),
                                          onTap: () async {
                                            if (state.requestStatus.isLoading) {
                                              return;
                                            }

                                            final Duration? pickedDuration =
                                                await DateTimeHelper.durationDialogPicker(
                                                  context: context,
                                                  title: LocaleKeys
                                                      .service_duration
                                                      .tr(),
                                                  initialDuration:
                                                      state.duration,
                                                );

                                            if (pickedDuration == null ||
                                                !context.mounted) {
                                              return;
                                            }

                                            durationController.text =
                                                _formatDurationValue(
                                                  pickedDuration,
                                                );
                                            context
                                                .read<ServiceEditingCubit>()
                                                .setDuration(pickedDuration);
                                          },
                                        );
                                      },
                                ),
                          ),

                          // Description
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
                                          previous.description !=
                                              current.description,
                                  builder:
                                      (
                                        BuildContext context,
                                        ServiceEditingState state,
                                      ) => BorderlessTextField(
                                        controller: descriptionController,
                                        focusNode: descriptionFocusNode,
                                        enabled: !state.requestStatus.isLoading,
                                        textInputAction:
                                            TextInputAction.newline,
                                        keyboardType: TextInputType.multiline,
                                        minLines: 3,
                                        maxLines: 6,
                                        maxLength: 255,
                                        inputFormatters: <TextInputFormatter>[
                                          MaxLengthFormatter(255),
                                        ],
                                        style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w400,
                                        ),
                                        labelWidget: Text(
                                          LocaleKeys.service_description.tr(),
                                        ),
                                        onChanged: (String value) => context
                                            .read<ServiceEditingCubit>()
                                            .setDescription(value),
                                        validator: (String? value) {
                                          if (value != null &&
                                              value.trim().length > 255) {
                                            return LocaleKeys
                                                .description_max_length
                                                .tr();
                                          }
                                          return null;
                                        },
                                        suffixWidget:
                                            (state.description ?? '').isEmpty
                                            ? null
                                            : GestureDetector(
                                                onTap: () {
                                                  if (state
                                                      .requestStatus
                                                      .isLoading) {
                                                    return;
                                                  }

                                                  descriptionController.clear();
                                                  context
                                                      .read<
                                                        ServiceEditingCubit
                                                      >()
                                                      .setDescription('');
                                                },
                                                child: const Icon(Icons.close),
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
                                        labelWidget: Text.rich(
                                          TextSpan(
                                            text: LocaleKeys.price_including_tax
                                                .tr(),
                                            children: <TextSpan>[
                                              TextSpan(
                                                text: ' *',
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                      color: context
                                                          .appColors
                                                          .error,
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
                                                      currencyStyle: context
                                                          .appTextStyles
                                                          .button
                                                          .copyWith(
                                                            color: context
                                                                .appColors
                                                                .onSurfaceVariant,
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
                                                      .read<
                                                        ServiceEditingCubit
                                                      >()
                                                      .setPrice(0);
                                                },
                                                child: Icon(
                                                  Icons.close,
                                                  color: context
                                                      .appColors
                                                      .onSurface,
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

                          // Placeholder services section (shown only in setup flow)
                          if (isSetupFlow && widget.existingServices != null)
                            BlocBuilder<
                              ServiceEditingCubit,
                              ServiceEditingState
                            >(
                              buildWhen:
                                  (
                                    ServiceEditingState previous,
                                    ServiceEditingState current,
                                  ) =>
                                      previous.selectedPlaceholderKey !=
                                      current.selectedPlaceholderKey,
                              builder: (BuildContext context, ServiceEditingState state) {
                                final List<String> availablePlaceholders =
                                    _getAvailablePlaceholderServices(state);

                                if (availablePlaceholders.isEmpty) {
                                  return const SizedBox.shrink();
                                }

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    const SizedBox(height: 16),
                                    const Divider(height: 1),
                                    const SizedBox(height: 16),

                                    // Header
                                    Row(
                                      children: <Widget>[
                                        Container(
                                          padding: const EdgeInsets.all(8.0),
                                          decoration: BoxDecoration(
                                            color: context.appColors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Builder(
                                            builder: (BuildContext context) =>
                                                Icon(
                                                  Icons.add_business,
                                                  color: context
                                                      .appColors
                                                      .onPrimary,
                                                  size: 20,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Text(
                                                LocaleKeys.common_services.tr(),
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                              Text(
                                                LocaleKeys.tap_to_set_price
                                                    .tr(),
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: context
                                                          .appColors
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),

                                    // Placeholder services grid
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: availablePlaceholders.map<Widget>((
                                        String serviceKey,
                                      ) {
                                        final String serviceName =
                                            _getServiceName(serviceKey);

                                        // Tap to populate the service name in the form
                                        // Use Builder to get context that includes the provider
                                        return Builder(
                                          builder:
                                              (
                                                BuildContext innerContext,
                                              ) => GestureDetector(
                                                onTap: () =>
                                                    _onPlaceholderServiceTapped(
                                                      innerContext,
                                                      serviceKey,
                                                    ),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 8,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: context
                                                        .appColors
                                                        .outline,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                    border: Border.all(
                                                      color: context
                                                          .appColors
                                                          .primaryOutlineMedium,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: <Widget>[
                                                      Text(
                                                        serviceName,
                                                        style: textTheme
                                                            .bodyMedium
                                                            ?.copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Icon(
                                                        Icons
                                                            .add_circle_outline,
                                                        size: 16,
                                                        color: context
                                                            .appColors
                                                            .primary,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                        );
                                      }).toList(),
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Action buttons (Delete and Save in a row)
                SafeArea(
                  top: false,
                  child: BlocBuilder<ServiceEditingCubit, ServiceEditingState>(
                    builder: (BuildContext context, ServiceEditingState state) => Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      child: Row(
                        children: <Widget>[
                          // Delete button (only visible for existing services)
                          if (!isNewService) ...<Widget>[
                            Expanded(
                              child: IndicatorButton(
                                alignment: Alignment.bottomCenter,
                                isLoading: state.requestStatus.isLoading,
                                onLoadingText: LocaleKeys.deleting.tr(),
                                text: LocaleKeys.delete.tr(),
                                outlined: true,
                                textColor: context.appColors.error,
                                borderColor: context.appColors.error,
                                onPressed: () async {
                                  if (state.requestStatus.isLoading) {
                                    return;
                                  }
                                  if (!isFunctionActionAccessible()) {
                                    return;
                                  }

                                  _showDeleteConfirmation(context);
                                },
                              ),
                            ),
                            kHorizontalSpace,
                          ],

                          // Save button
                          Expanded(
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
                                    message: LocaleKeys
                                        .there_are_no_changes_to_save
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
                                    await context.read<ServiceEditingCubit>().createService().then((
                                      Either<String, Service> value,
                                    ) {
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
                                                'salon_id':
                                                    appServices.salon?.id,
                                              },
                                            ),
                                          );
                                        },
                                        (Service r) async {
                                          if (isSetupFlow) {
                                            // Hide the placeholder if it was from placeholder selection
                                            if (nameController
                                                .text
                                                .isNotEmpty) {
                                              // Find the service key that matches the created service name
                                              try {
                                                final String
                                                matchingKey = AppStrings
                                                    .servicesTypes
                                                    .firstWhere(
                                                      (String key) =>
                                                          _getServiceName(
                                                            key,
                                                          ).toLowerCase() ==
                                                          r.name.toLowerCase(),
                                                    );
                                                context
                                                    .read<ServiceEditingCubit>()
                                                    .setSelectedPlaceholderKey(
                                                      matchingKey,
                                                    );
                                              } catch (e) {
                                                // No matching placeholder key found, which is fine
                                              }
                                            }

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
                                                'salon_id':
                                                    appServices.salon?.id,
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
                                              context.showErrorSnackBar(
                                                message: l,
                                              );
                                              // Analytics: update failed
                                              _eventSender?.addEvent(
                                                AnalyticsEvent(
                                                  _eventTags.formFieldValidated,
                                                  properties: <String, dynamic>{
                                                    'item_name': 'service_form',
                                                    'result': 'update_failed',
                                                    'reason': l,
                                                    'service_id':
                                                        widget.service?.id,
                                                    'salon_id':
                                                        appServices.salon?.id,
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
                                                widget.onServiceUpdated?.call(
                                                  r,
                                                );
                                              } else {
                                                widget.onServiceUpdated?.call(
                                                  r,
                                                );
                                                await context.appRouter
                                                    .maybePop();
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
                                                    'salon_id':
                                                        appServices.salon?.id,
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
                        ],
                      ),
                    ),
                  ),
                ).webMax(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    // Get cubit reference BEFORE showing sheet (uses parent context with provider)
    final ServiceEditingCubit cubit = context.read<ServiceEditingCubit>();

    CustomBottomSheet.show(
      context,
      height: 400,
      title: LocaleKeys.delete_service_confirmation.tr(),
      widget: (BuildContext sheetContext) =>
          BlocBuilder<ServiceEditingCubit, ServiceEditingState>(
            bloc:
                cubit, // Pass cubit explicitly to avoid provider lookup issues
            builder: (BuildContext sheetContext, ServiceEditingState state) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Warning icon
                const Spacer(),
                Center(
                  child: Icon(
                    Icons.warning_outlined,
                    size: 80,
                    color: sheetContext.appColors.error,
                  ),
                ),
                const Spacer(),

                // Confirmation message
                Text(
                  LocaleKeys.delete_service_warning.tr(),
                  maxLines: 3,
                  style: textTheme.headlineSmall,
                ),
                const Spacer(),

                // Action buttons
                Row(
                  children: <Widget>[
                    // Confirm delete button
                    Expanded(
                      child: IndicatorButton(
                        text: LocaleKeys.delete.tr(),
                        onLoadingText: LocaleKeys.deleting.tr(),
                        isLoading: state.requestStatus.isLoading,
                        onPressed: () async {
                          if (state.requestStatus.isLoading) {
                            return;
                          }

                          await cubit
                              .deleteService(service: widget.service!)
                              .then(
                                (
                                  Either<String, DeleteServiceResult> value,
                                ) => value.fold(
                                  (String errorMessage) {
                                    // Error: show snackbar and stay on screen
                                    if (sheetContext.mounted) {
                                      sheetContext.showErrorSnackBar(
                                        message: errorMessage,
                                      );
                                    }
                                  },
                                  (DeleteServiceResult result) {
                                    final List<String> affectedPackages =
                                        result.deletedPackages;
                                    // Success: close sheet and handle result
                                    if (sheetContext.mounted) {
                                      sheetContext.appRouter.maybePop();
                                    }

                                    if (affectedPackages.isNotEmpty) {
                                      // Show affected packages sheet
                                      Future<void>.delayed(
                                        const Duration(milliseconds: 250),
                                        () {
                                          if (!context.mounted) {
                                            return;
                                          }
                                          AffectedPackagesSheet.show(
                                            context: context,
                                            message: result.message,
                                            affectedPackages: affectedPackages,
                                            onDismiss: () async {
                                              // Pop back to previous screen (services list)
                                              if (context.mounted) {
                                                await context.appRouter
                                                    .maybePop();
                                              }
                                            },
                                          );
                                        },
                                      );
                                    } else {
                                      // Show success snackbar and pop
                                      if (context.mounted) {
                                        context.showSuccessSnackBar(
                                          message: LocaleKeys
                                              .service_successfully_deleted
                                              .tr(),
                                        );
                                        Future.delayed(
                                          const Duration(milliseconds: 400),
                                          () {
                                            if (context.mounted) {
                                              context.appRouter.maybePop();
                                            }
                                          },
                                        );
                                      }
                                    }
                                  },
                                ),
                              );
                        },
                      ),
                    ),
                    kHorizontalSpace,

                    // Cancel button
                    Expanded(
                      child: IndicatorButton(
                        onPressed: () => sheetContext.appRouter.maybePop(),
                        isLoading: false,
                        text: LocaleKeys.cancel.tr(),
                        outlined: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
    );
  }
}
