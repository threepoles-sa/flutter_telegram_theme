import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:dashed_line/dashed_line.dart';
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
import 'package:salon_template/core/services/image_compression_service.dart';
import 'package:salon_template/data/extensions/abstract_service_x.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_package_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/numerical_range_formatter.dart';
import 'package:salon_template/helper/price_input_formatter.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_package_editing/cubit/services_package_editing_cubit.dart';
import 'package:salon_template/modules/new_reservation/widgets/service_list_tile.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';

@RoutePage()
class ServicesPackageEditingView extends StatefulWidget {
  final ServicesPackage? servicesPackage;
  final List<Service> availableServices;

  /// Old package's services' ids.
  final List<String>? oldServices;

  final Function(ServicesPackage)? onPackageCreated;
  final Function(ServicesPackage)? onPackageUpdated;

  ServicesPackageEditingView({
    required this.availableServices,
    super.key,
    this.servicesPackage,
    this.onPackageCreated,
    this.onPackageUpdated,
  }) : oldServices = servicesPackage?.services.ids;

  @override
  State<ServicesPackageEditingView> createState() =>
      _ServicesPackageEditingViewState();
}

class _ServicesPackageEditingViewState
    extends State<ServicesPackageEditingView> {
  late final AppServices appServices;
  late final User user;
  late final Salon salon;
  bool isNewServicesPackage = false;

  PlatformFile? serviceImage;
  late final TextEditingController priceController;
  late final TextEditingController nameController;
  late final TextEditingController descriptionController;
  late final TextEditingController durationController;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final FocusNode priceFocusNode = FocusNode();
  final FocusNode descriptionFocusNode = FocusNode();
  final FocusNode durationFocusNode = FocusNode();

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
        defaultDuration: isNewServicesPackage
            ? const Duration(minutes: 30)
            : (duration ?? Duration.zero),
      );

  void showSuccessfulSnackBar() => CustomSnackBar.successful(
    context,
    message: isNewServicesPackage
        ? LocaleKeys.services_package_created_successfully.tr()
        : LocaleKeys.the_services_updated_successfully.tr(),
  );

  @override
  void initState() {
    super.initState();
    appServices = GetIt.I<AppServices>();
    user = appServices.user!;
    salon = appServices.salon!;
    isNewServicesPackage = widget.servicesPackage == null;
    priceController = TextEditingController(
      text: widget.servicesPackage?.price.toString(),
    );
    nameController = TextEditingController(text: widget.servicesPackage?.name);
    descriptionController = TextEditingController(
      text: widget.servicesPackage?.description,
    );
    durationController = TextEditingController(
      text: _formatDurationValue(widget.servicesPackage?.duration),
    );
  }

  @override
  void dispose() {
    priceController.dispose();
    nameController.dispose();
    descriptionController.dispose();
    durationController.dispose();
    priceFocusNode.dispose();
    descriptionFocusNode.dispose();
    durationFocusNode.dispose();
    super.dispose();
  }

  Future<void> openServicesPicker({
    required BuildContext context,
    required ServicesPackageEditingState state,
    required String currency,
    Function()? onCompleted,
  }) async {
    final Size size = MediaQuery.of(context).size;

    final List<Service> selectedServices =
        state.services?.toList() ?? <Service>[];
    await CustomBottomSheet.show(
      context,
      title: LocaleKeys.all_services.tr(),
      height: size.height * 0.8,
      confirmText: LocaleKeys.confirm_adding.tr(),
      onConfirm: (BuildContext sheetContext) {
        context.read<ServicesPackageEditingCubit>().setServices(
          selectedServices,
        );
        Navigator.pop(sheetContext);
        onCompleted?.call();
      },
      widget: (BuildContext sheetContext) => SizedBox(
        height: size.height * 0.8,
        child: StatefulBuilder(
          builder: (BuildContext context, setState) => ListView(
            padding: const EdgeInsets.only(top: 20, bottom: 120),
            shrinkWrap: true,
            children: widget.availableServices.map((Service service) {
              final bool isSelected = selectedServices.any(
                (Service s) => s.id == service.id,
              );
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: ServiceListTile(
                  service: service,
                  currency: currency,
                  isSelected: isSelected,
                  onTap: () => setState(
                    () => isSelected
                        ? selectedServices.removeWhere(
                            (Service s) => s.id == service.id,
                          )
                        : selectedServices.add(service),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    final TextStyle? tableBodyTextStyle = textTheme.titleMedium?.copyWith(
      color: context.appColors.onSurfaceVariant,
      fontWeight: FontWeight.w400,
    );
    return Container(
      decoration: linearGradientDecoration(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isNewServicesPackage
                ? LocaleKeys.add_new_services_package.tr()
                : LocaleKeys.edit_services_package.tr(),
          ),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: MultiBlocProvider(
            providers: <BlocProvider>[
              BlocProvider<ServicesPackageEditingCubit>(
                create: (BuildContext context) => ServicesPackageEditingCubit(
                  ServicesRepository(
                    userId: user.id,
                    salonId: salon.id,
                    apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                  ),
                  name: widget.servicesPackage?.name,
                  description: widget.servicesPackage?.description,
                  duration: widget.servicesPackage?.duration,
                  services: widget.servicesPackage?.services,
                  price: widget.servicesPackage?.price,
                  isActive: widget.servicesPackage?.isActive ?? true,
                  originalPackage: widget.servicesPackage,
                ),
              ),
              BlocProvider<UserSettingsCubit>.value(
                value: GetIt.I<UserSettingsCubit>(),
              ),
            ],
            child: BlocSelector<UserSettingsCubit, UserSettingsState, Currency?>(
              selector: (UserSettingsState state) =>
                  state.salonSettings?.currency,
              builder: (BuildContext context, Currency? currencyState) {
                final String currency =
                    currencyState?.code ?? currencyState?.code ?? '';
                return Column(
                  children: <Widget>[
                    Expanded(
                      child: Form(
                        key: formKey,
                        child: ListView(
                          padding: const EdgeInsets.only(bottom: 120),
                          children: <Widget>[
                            // 1- Service image
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  top: 20.0,
                                  bottom: 30,
                                ),
                                child:
                                    BlocBuilder<
                                      ServicesPackageEditingCubit,
                                      ServicesPackageEditingState
                                    >(
                                      buildWhen:
                                          (
                                            ServicesPackageEditingState
                                            previous,
                                            ServicesPackageEditingState current,
                                          ) =>
                                              previous.requestStatus !=
                                                  current.requestStatus ||
                                              previous.image != current.image,
                                      builder:
                                          (
                                            BuildContext context,
                                            ServicesPackageEditingState state,
                                          ) => GestureDetector(
                                            onTap: () async =>
                                                state.requestStatus.isLoading
                                                ? null
                                                : DeviceHelper.pickImage().then(
                                                    (
                                                      Either<
                                                        String,
                                                        FilePickerResult?
                                                      >
                                                      value,
                                                    ) => value.fold(
                                                      (String l) =>
                                                          CustomSnackBar.error(
                                                            context,
                                                            message: l,
                                                          ),
                                                      (
                                                        FilePickerResult?
                                                        result,
                                                      ) async {
                                                        final PlatformFile?
                                                        pickedFile =
                                                            result?.files.first;

                                                        if (pickedFile !=
                                                            null) {
                                                          serviceImage =
                                                              pickedFile;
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
                                                          final MultipartFile
                                                          image =
                                                              await (compressed ??
                                                                      pickedFile)
                                                                  .createMultipartFile();
                                                          if (context.mounted) {
                                                            context
                                                                .read<
                                                                  ServicesPackageEditingCubit
                                                                >()
                                                                .setImage(
                                                                  image,
                                                                );
                                                          }
                                                        }
                                                      },
                                                    ),
                                                  ),
                                            child: Center(
                                              child: Stack(
                                                children: <Widget>[
                                                  CircleAvatar(
                                                    radius: 40,
                                                    backgroundColor: context
                                                        .appColors
                                                        .outline,
                                                    backgroundImage:
                                                        serviceImage == null
                                                        ? widget
                                                                      .servicesPackage
                                                                      ?.imgUrl
                                                                      ?.isNotBlank ??
                                                                  false
                                                              ? CachedNetworkImageProvider(
                                                                  widget
                                                                          .servicesPackage
                                                                          ?.imgUrl ??
                                                                      '',
                                                                )
                                                              : null
                                                        : kIsWeb
                                                        ? MemoryImage(
                                                            serviceImage!
                                                                .bytes!,
                                                          )
                                                        : Image.file(
                                                            File(
                                                              serviceImage!
                                                                  .path!,
                                                            ),
                                                          ).image,
                                                    child:
                                                        (widget
                                                                    .servicesPackage
                                                                    ?.imgUrl
                                                                    .isBlank ??
                                                                true) &&
                                                            serviceImage == null
                                                        ? Icon(
                                                            Icons
                                                                .add_photo_alternate_outlined,
                                                            color: context
                                                                .appColors
                                                                .onSurfaceVariant,
                                                          )
                                                        : null,
                                                  ),

                                                  // Edit image icon
                                                  Positioned(
                                                    bottom: 0,
                                                    right: 0,
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            4,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: context
                                                            .appColors
                                                            .primary,
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: Icon(
                                                        Icons.edit_outlined,
                                                        color: context
                                                            .appColors
                                                            .onPrimary,
                                                        size: 18,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                    ),
                              ),
                            ),

                            // 2- Service name
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8.0,
                              ),
                              child:
                                  BlocBuilder<
                                    ServicesPackageEditingCubit,
                                    ServicesPackageEditingState
                                  >(
                                    buildWhen:
                                        (
                                          ServicesPackageEditingState previous,
                                          ServicesPackageEditingState current,
                                        ) =>
                                            previous.requestStatus !=
                                                current.requestStatus ||
                                            previous.name != current.name,
                                    builder:
                                        (
                                          BuildContext context,
                                          ServicesPackageEditingState state,
                                        ) => BorderlessTextField(
                                          controller: nameController,
                                          enabled:
                                              !state.requestStatus.isLoading,
                                          textInputAction: TextInputAction.next,
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w400,
                                              ),
                                          labelWidget: RichText(
                                            text: TextSpan(
                                              text: LocaleKeys.package_name
                                                  .tr(),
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
                                          onEditingComplete: () =>
                                              FocusScope.of(
                                                context,
                                              ).requestFocus(priceFocusNode),
                                          onChanged: (String value) => context
                                              .read<
                                                ServicesPackageEditingCubit
                                              >()
                                              .setName(value.trim()),
                                          suffixWidget:
                                              nameController.text.isNotEmpty
                                              ? GestureDetector(
                                                  onTap: () {
                                                    nameController.clear();
                                                    context
                                                        .read<
                                                          ServicesPackageEditingCubit
                                                        >()
                                                        .setName('');
                                                  },
                                                  child: Icon(
                                                    Icons.close,
                                                    color: context
                                                        .appColors
                                                        .onSurface,
                                                  ),
                                                )
                                              : null,
                                          validator: (String? value) =>
                                              nameController.text.isEmpty
                                              ? FormValidator.required(
                                                  value,
                                                  LocaleKeys.enter_package_name
                                                      .tr(),
                                                )
                                              : null,
                                        ),
                                  ),
                            ),

                            // Duration
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8.0,
                              ),
                              child:
                                  BlocBuilder<
                                    ServicesPackageEditingCubit,
                                    ServicesPackageEditingState
                                  >(
                                    buildWhen:
                                        (
                                          ServicesPackageEditingState previous,
                                          ServicesPackageEditingState current,
                                        ) =>
                                            previous.requestStatus !=
                                                current.requestStatus ||
                                            previous.duration !=
                                                current.duration,
                                    builder:
                                        (
                                          BuildContext context,
                                          ServicesPackageEditingState state,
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
                                            labelWidget: RichText(
                                              text: TextSpan(
                                                text: LocaleKeys
                                                    .package_duration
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
                                              if (state
                                                  .requestStatus
                                                  .isLoading) {
                                                return;
                                              }

                                              final Duration? pickedDuration =
                                                  await DateTimeHelper.durationDialogPicker(
                                                    context: context,
                                                    title: LocaleKeys
                                                        .package_duration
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
                                                  .read<
                                                    ServicesPackageEditingCubit
                                                  >()
                                                  .setDuration(pickedDuration);
                                            },
                                          );
                                        },
                                  ),
                            ),

                            // Description
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8.0,
                              ),
                              child:
                                  BlocBuilder<
                                    ServicesPackageEditingCubit,
                                    ServicesPackageEditingState
                                  >(
                                    buildWhen:
                                        (
                                          ServicesPackageEditingState previous,
                                          ServicesPackageEditingState current,
                                        ) =>
                                            previous.requestStatus !=
                                                current.requestStatus ||
                                            previous.description !=
                                                current.description,
                                    builder:
                                        (
                                          BuildContext context,
                                          ServicesPackageEditingState state,
                                        ) => BorderlessTextField(
                                          controller: descriptionController,
                                          focusNode: descriptionFocusNode,
                                          enabled:
                                              !state.requestStatus.isLoading,
                                          textInputAction:
                                              TextInputAction.newline,
                                          keyboardType: TextInputType.multiline,
                                          minLines: 3,
                                          maxLines: 6,
                                          maxLength: 255,
                                          inputFormatters: <TextInputFormatter>[
                                            LengthLimitingTextInputFormatter(
                                              255,
                                            ),
                                          ],
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w400,
                                              ),
                                          labelWidget: Text(
                                            LocaleKeys.package_description.tr(),
                                          ),
                                          onChanged: (String value) => context
                                              .read<
                                                ServicesPackageEditingCubit
                                              >()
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

                                                    descriptionController
                                                        .clear();
                                                    context
                                                        .read<
                                                          ServicesPackageEditingCubit
                                                        >()
                                                        .setDescription('');
                                                  },
                                                  child: const Icon(
                                                    Icons.close,
                                                    color: kBlackColor,
                                                  ),
                                                ),
                                        ),
                                  ),
                            ),

                            // 3- Selected service
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 16.0,
                              ),
                              child:
                                  BlocBuilder<
                                    ServicesPackageEditingCubit,
                                    ServicesPackageEditingState
                                  >(
                                    buildWhen:
                                        (
                                          ServicesPackageEditingState previous,
                                          ServicesPackageEditingState current,
                                        ) =>
                                            previous.requestStatus !=
                                                current.requestStatus ||
                                            previous.services !=
                                                current.services,
                                    builder:
                                        (
                                          BuildContext context,
                                          ServicesPackageEditingState state,
                                        ) => Column(
                                          children: <Widget>[
                                            // 4.1- Title and New service button
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: <Widget>[
                                                Text(
                                                  LocaleKeys.services.tr(),
                                                  style: textTheme.titleLarge,
                                                ),

                                                // New service button
                                                GestureDetector(
                                                  onTap: () =>
                                                      state
                                                          .requestStatus
                                                          .isLoading
                                                      ? null
                                                      : openServicesPicker(
                                                          context: context,
                                                          state: state,
                                                          currency: currency,
                                                          onCompleted: () {
                                                            priceController
                                                                .clear();
                                                            context
                                                                .read<
                                                                  ServicesPackageEditingCubit
                                                                >()
                                                                .setPrice(0);
                                                          },
                                                        ),
                                                  child: RichText(
                                                    text: TextSpan(
                                                      style: textTheme
                                                          .titleLarge
                                                          ?.copyWith(
                                                            color: context
                                                                .appColors
                                                                .primaryVariant,
                                                          ),
                                                      children: <InlineSpan>[
                                                        WidgetSpan(
                                                          child: Padding(
                                                            padding:
                                                                const EdgeInsetsDirectional.only(
                                                                  end: 6.0,
                                                                ),
                                                            child: Icon(
                                                              Icons.add,
                                                              color: context
                                                                  .appColors
                                                                  .primaryVariant,
                                                              size: 20,
                                                            ),
                                                          ),
                                                        ),
                                                        TextSpan(
                                                          text: LocaleKeys
                                                              .adding_service
                                                              .tr(),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),

                                            if (state.services.isNotBlank)
                                              SizedBox(
                                                height: 100,
                                                child: ListView(
                                                  scrollDirection:
                                                      Axis.horizontal,
                                                  padding:
                                                      const EdgeInsets.only(
                                                        top: 12,
                                                      ),
                                                  children: state.services!
                                                      .map(
                                                        (
                                                          Service service,
                                                        ) => Container(
                                                          margin:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 6,
                                                              ),
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 8,
                                                                vertical: 4,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: context
                                                                .appColors
                                                                .surfaceContainerHigh,
                                                            borderRadius:
                                                                kDefaultRadius,
                                                          ),
                                                          child: Row(
                                                            spacing: 12,
                                                            children: <Widget>[
                                                              CircleAvatar(
                                                                radius: 20,
                                                                backgroundColor:
                                                                    context
                                                                        .appColors
                                                                        .outline,
                                                                backgroundImage:
                                                                    service.imgUrl ==
                                                                        null
                                                                    ? kServicePlaceholder
                                                                          .image
                                                                    : CachedNetworkImageProvider(
                                                                        service
                                                                            .imgUrl!,
                                                                      ),
                                                              ),
                                                              Column(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: <Widget>[
                                                                  ConstrainedBox(
                                                                    constraints:
                                                                        const BoxConstraints(
                                                                          maxWidth:
                                                                              150,
                                                                        ),
                                                                    child: Text(
                                                                      service
                                                                          .name,
                                                                      style: textTheme
                                                                          .titleMedium,
                                                                      softWrap:
                                                                          true,
                                                                      maxLines:
                                                                          2,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                    ),
                                                                  ),
                                                                  MoneyText(
                                                                    currency:
                                                                        currency,
                                                                    value: service
                                                                        .price,
                                                                    valueStyle: textTheme.titleMedium?.copyWith(
                                                                      color: context
                                                                          .appColors
                                                                          .onSurfaceSecondary,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              kGap8,
                                                              IconButton(
                                                                icon: Icon(
                                                                  Icons
                                                                      .delete_outline_outlined,
                                                                  color: context
                                                                      .appColors
                                                                      .error,
                                                                ),
                                                                onPressed: () {
                                                                  if (state
                                                                      .requestStatus
                                                                      .isLoading) {
                                                                    return;
                                                                  }

                                                                  final ServicesPackageEditingCubit
                                                                  cubit =
                                                                      context
                                                                          .read<
                                                                            ServicesPackageEditingCubit
                                                                          >()
                                                                        ..setServices(
                                                                          state
                                                                              .services!
                                                                              .where(
                                                                                (
                                                                                  Service s,
                                                                                ) =>
                                                                                    s.id !=
                                                                                    service.id,
                                                                              )
                                                                              .toList(),
                                                                        );

                                                                  final double
                                                                  maxPrice =
                                                                      cubit
                                                                          .state
                                                                          .services
                                                                          ?.getTotalPrice ??
                                                                      0;
                                                                  final double
                                                                  currentPrice =
                                                                      double.tryParse(
                                                                        priceController
                                                                            .text,
                                                                      ) ??
                                                                      0;
                                                                  if (currentPrice >
                                                                      maxPrice) {
                                                                    priceController
                                                                            .text =
                                                                        maxPrice
                                                                            .toString();
                                                                    cubit.setPrice(
                                                                      maxPrice,
                                                                    );
                                                                  }
                                                                },
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      )
                                                      .toList(),
                                                ),
                                              ),
                                          ],
                                        ),
                                  ),
                            ),

                            // 4- Financial summary table
                            Container(
                              margin: const EdgeInsets.symmetric(
                                vertical: 14.0,
                              ),
                              padding: const EdgeInsets.all(12.0),
                              decoration: containerDecoration(context),
                              child:
                                  BlocBuilder<
                                    ServicesPackageEditingCubit,
                                    ServicesPackageEditingState
                                  >(
                                    buildWhen:
                                        (
                                          ServicesPackageEditingState previous,
                                          ServicesPackageEditingState current,
                                        ) =>
                                            previous.services !=
                                                current.services ||
                                            previous.price != current.price,
                                    builder:
                                        (
                                          BuildContext context,
                                          ServicesPackageEditingState state,
                                        ) {
                                          final bool hasNegativeDiscount =
                                              ServicesPackageX.hasNegativeDiscountFromValues(
                                                services:
                                                    state.services ??
                                                    <Service>[],
                                                price: state.price ?? 0,
                                              );

                                          return Column(
                                            children: <Widget>[
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: <Widget>[
                                                  Text(
                                                    LocaleKeys
                                                        .basic_service_cost
                                                        .tr(),
                                                    style: tableBodyTextStyle,
                                                  ),
                                                  MoneyText(
                                                    currency: currency,
                                                    value:
                                                        state
                                                            .services
                                                            ?.getTotalPrice ??
                                                        0,
                                                    valueStyle:
                                                        tableBodyTextStyle,
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: <Widget>[
                                                  Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: <Widget>[
                                                      Text(
                                                        LocaleKeys.discount
                                                            .tr(),
                                                        style:
                                                            tableBodyTextStyle?.copyWith(
                                                              color:
                                                                  hasNegativeDiscount
                                                                  ? context
                                                                        .appColors
                                                                        .warning
                                                                  : null,
                                                            ) ??
                                                            tableBodyTextStyle,
                                                      ),
                                                      if (hasNegativeDiscount) ...<
                                                        Widget
                                                      >[
                                                        const SizedBox(
                                                          width: 8,
                                                        ),
                                                        Icon(
                                                          Icons.warning_rounded,
                                                          color: context
                                                              .appColors
                                                              .warning,
                                                          size: 16,
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                  MoneyText(
                                                    currency: currency,
                                                    value:
                                                        ServicesPackageX.getDiscountAmountFromValues(
                                                          services:
                                                              state.services ??
                                                              <Service>[],
                                                          price:
                                                              state.price ?? 0,
                                                        ),
                                                    valueStyle:
                                                        tableBodyTextStyle?.copyWith(
                                                          color:
                                                              hasNegativeDiscount
                                                              ? context
                                                                    .appColors
                                                                    .warning
                                                              : null,
                                                        ) ??
                                                        tableBodyTextStyle,
                                                  ),
                                                ],
                                              ),

                                              // Horizontal divider dashed line
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 8.0,
                                                    ),
                                                child: DashedLine(
                                                  path: Path()..lineTo(500, -1),
                                                  color:
                                                      context.appColors.outline,
                                                ),
                                              ),

                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: <Widget>[
                                                  Text(
                                                    LocaleKeys.total_value.tr(),
                                                    style: textTheme.titleLarge
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                  ),
                                                  MoneyText(
                                                    currency: currency,
                                                    value: state.price ?? 0,
                                                    valueStyle: textTheme
                                                        .titleLarge
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          );
                                        },
                                  ),
                            ),

                            // 5- Price
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8.0,
                              ),
                              child:
                                  BlocBuilder<
                                    ServicesPackageEditingCubit,
                                    ServicesPackageEditingState
                                  >(
                                    buildWhen:
                                        (
                                          ServicesPackageEditingState previous,
                                          ServicesPackageEditingState current,
                                        ) =>
                                            previous.requestStatus !=
                                                current.requestStatus ||
                                            previous.price != current.price ||
                                            previous.services !=
                                                current.services,
                                    builder:
                                        (
                                          BuildContext context,
                                          ServicesPackageEditingState state,
                                        ) => BorderlessTextField(
                                          controller: priceController,
                                          focusNode: priceFocusNode,
                                          enabled:
                                              !state.requestStatus.isLoading,
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w400,
                                              ),
                                          labelWidget: RichText(
                                            text: TextSpan(
                                              text: LocaleKeys
                                                  .price_including_tax
                                                  .tr(),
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
                                          keyboardType: TextInputType.number,
                                          inputFormatters: <TextInputFormatter>[
                                            PriceInputFormatter(),
                                            NumericalRangeFormatter(
                                              min: 0,
                                              max:
                                                  state
                                                      .services
                                                      ?.getTotalPrice ??
                                                  0,
                                            ),
                                          ],
                                          prefixWidget: Padding(
                                            padding:
                                                const EdgeInsetsDirectional.only(
                                                  end: 12.0,
                                                ),
                                            child: MoneyText(
                                              currency: currency,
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
                                                          ServicesPackageEditingCubit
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
                                              .read<
                                                ServicesPackageEditingCubit
                                              >()
                                              .setPrice(
                                                double.tryParse(value) ?? 0,
                                              ),
                                          validator: (String? value) {
                                            final String?
                                            error = FormValidator.required(
                                              value,
                                              LocaleKeys
                                                  .enter_total_group_services_price
                                                  .tr(),
                                            );

                                            if (error != null) {
                                              return error;
                                            }

                                            if (state.services != null &&
                                                state.price != null &&
                                                state.price! >
                                                    state
                                                        .services!
                                                        .getTotalPrice) {
                                              return LocaleKeys
                                                  .total_group_services_price_must_be_less
                                                  .tr();
                                            }

                                            return null;
                                          },
                                        ),
                                  ),
                            ),

                            // 6- Status
                            BlocBuilder<
                              ServicesPackageEditingCubit,
                              ServicesPackageEditingState
                            >(
                              buildWhen:
                                  (
                                    ServicesPackageEditingState previous,
                                    ServicesPackageEditingState current,
                                  ) =>
                                      previous.requestStatus !=
                                          current.requestStatus ||
                                      previous.isActive != current.isActive,
                              builder:
                                  (
                                    BuildContext context,
                                    ServicesPackageEditingState state,
                                  ) => Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: <Widget>[
                                        Text(
                                          LocaleKeys.service_status.tr(),
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w400,
                                              ),
                                        ),

                                        // Switch
                                        Switch(
                                          value: state.isActive,
                                          onChanged: (bool value) =>
                                              state.requestStatus.isLoading
                                              ? null
                                              : context
                                                    .read<
                                                      ServicesPackageEditingCubit
                                                    >()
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

                    // 6- Action buttons (Delete and Save in a row)
                    SafeArea(
                      top: false,
                      child: BlocBuilder<ServicesPackageEditingCubit, ServicesPackageEditingState>(
                        builder: (BuildContext context, ServicesPackageEditingState state) => Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 12,
                          ),
                          child: Row(
                            children: <Widget>[
                              // Delete button (only visible for existing packages)
                              if (!isNewServicesPackage) ...<Widget>[
                                Expanded(
                                  child: IndicatorButton(
                                    alignment: Alignment.bottomCenter,
                                    isLoading: state.requestStatus.isLoading,
                                    onLoadingText: LocaleKeys.deleting.tr(),
                                    text: LocaleKeys.delete.tr(),
                                    outlined: true,
                                    textColor: Theme.of(
                                      context,
                                    ).colorScheme.error,
                                    borderColor: Theme.of(
                                      context,
                                    ).colorScheme.error,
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
                                  text: isNewServicesPackage
                                      ? LocaleKeys.create_new_package.tr()
                                      : LocaleKeys.save_changes.tr(),
                                  onLoadingText: isNewServicesPackage
                                      ? LocaleKeys.creating_package.tr()
                                      : LocaleKeys.saving_changes.tr(),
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
                                            'item_name':
                                                'services_package_form',
                                            'result': 'validation_failed',
                                            'reason': 'function_not_accessible',
                                            'salon_id': salon.id,
                                          },
                                        ),
                                      );
                                      return;
                                    }
                                    if (!isNewServicesPackage &&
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
                                            'item_name':
                                                'services_package_form',
                                            'result': 'validation_failed',
                                            'reason': 'no_changes_to_save',
                                            'salon_id': salon.id,
                                          },
                                        ),
                                      );
                                      return;
                                    }
                                    if (formKey.currentState!.validate()) {
                                      if (state.services?.isEmpty ?? true) {
                                        CustomSnackBar.warning(
                                          context,
                                          message: LocaleKeys
                                              .you_should_select_service
                                              .tr(),
                                        );
                                        // Analytics: form validation failed (no services selected)
                                        _eventSender?.addEvent(
                                          AnalyticsEvent(
                                            _eventTags.formFieldInvalid,
                                            properties: <String, dynamic>{
                                              'item_name':
                                                  'services_package_form',
                                              'result': 'validation_failed',
                                              'reason': 'no_services_selected',
                                              'salon_id': salon.id,
                                            },
                                          ),
                                        );
                                        return;
                                      }
                                      // Success: create or update
                                      if (isNewServicesPackage) {
                                        return context
                                            .read<ServicesPackageEditingCubit>()
                                            .createNewPackage()
                                            .then(
                                              (
                                                Either<String, ServicesPackage>
                                                value,
                                              ) => value.fold(
                                                (String l) {
                                                  CustomSnackBar.error(
                                                    context,
                                                    message: l,
                                                  );
                                                  // Analytics: create failed
                                                  _eventSender?.addEvent(
                                                    AnalyticsEvent(
                                                      _eventTags
                                                          .formSubmissionFailed,
                                                      properties: <String, dynamic>{
                                                        'item_name':
                                                            'services_package_form',
                                                        'result':
                                                            'create_failed',
                                                        'reason': l,
                                                        'salon_id': salon.id,
                                                      },
                                                    ),
                                                  );
                                                },
                                                (ServicesPackage r) {
                                                  showSuccessfulSnackBar();
                                                  isNewServicesPackage = false;
                                                  widget.onPackageCreated?.call(
                                                    r,
                                                  );
                                                  context.appRouter.maybePop();
                                                  // Analytics: create success
                                                  _eventSender?.addEvent(
                                                    AnalyticsEvent(
                                                      _eventTags
                                                          .formSubmissionSuccess,
                                                      properties: <String, dynamic>{
                                                        'item_name':
                                                            'services_package_form',
                                                        'result':
                                                            'create_success',
                                                        'package_id': r.id,
                                                        'salon_id': salon.id,
                                                      },
                                                    ),
                                                  );
                                                },
                                              ),
                                            );
                                      } else {
                                        return context
                                            .read<ServicesPackageEditingCubit>()
                                            .updatePackage(
                                              servicesPackage: widget
                                                  .servicesPackage!
                                                  .copyWith(
                                                    name: state.name,
                                                    description:
                                                        state.description,
                                                    duration: state.duration,
                                                    price: state.price,
                                                    services: state.services,
                                                    isActive: state.isActive,
                                                  ),
                                            )
                                            .then(
                                              (
                                                Either<String, ServicesPackage>
                                                value,
                                              ) => value.fold(
                                                (String l) {
                                                  CustomSnackBar.error(
                                                    context,
                                                    message: l,
                                                  );
                                                  // Analytics: update failed
                                                  _eventSender?.addEvent(
                                                    AnalyticsEvent(
                                                      _eventTags
                                                          .formSubmissionFailed,
                                                      properties: <String, dynamic>{
                                                        'item_name':
                                                            'services_package_form',
                                                        'result':
                                                            'update_failed',
                                                        'reason': l,
                                                        'package_id': widget
                                                            .servicesPackage
                                                            ?.id,
                                                        'salon_id': salon.id,
                                                      },
                                                    ),
                                                  );
                                                },
                                                (ServicesPackage r) {
                                                  showSuccessfulSnackBar();
                                                  widget.onPackageUpdated?.call(
                                                    r,
                                                  );
                                                  context.appRouter.maybePop();
                                                  // Analytics: update success
                                                  _eventSender?.addEvent(
                                                    AnalyticsEvent(
                                                      _eventTags
                                                          .formSubmissionSuccess,
                                                      properties: <String, dynamic>{
                                                        'item_name':
                                                            'services_package_form',
                                                        'result':
                                                            'update_success',
                                                        'package_id': r.id,
                                                        'salon_id': salon.id,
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
                                            'item_name':
                                                'services_package_form',
                                            'result': 'validation_failed',
                                            'reason': 'invalid_fields',
                                            'salon_id': salon.id,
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
                    ),
                  ],
                );
              },
            ),
          ),
        ).webMax(),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    // Get cubit reference BEFORE showing sheet (uses parent context with provider)
    final ServicesPackageEditingCubit cubit = context
        .read<ServicesPackageEditingCubit>();

    CustomBottomSheet.show(
      context,
      height: 400,
      title: LocaleKeys.delete_package_confirmation.tr(),
      widget: (BuildContext sheetContext) =>
          BlocBuilder<ServicesPackageEditingCubit, ServicesPackageEditingState>(
            bloc:
                cubit, // Pass cubit explicitly to avoid provider lookup issues
            builder:
                (
                  BuildContext sheetContext,
                  ServicesPackageEditingState state,
                ) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Warning icon
                    const Spacer(),
                    const Center(
                      child: Icon(
                        Icons.warning_outlined,
                        size: 80,
                        color: Color(0xFFFF6B6B),
                      ),
                    ),
                    const Spacer(),

                    // Confirmation message
                    Text(
                      LocaleKeys.delete_package_warning.tr(),
                      maxLines: 3,
                      style: textTheme.headlineSmall?.copyWith(
                        color: const Color(0xFF1A1A1A),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Package name
                    Text(
                      widget.servicesPackage?.name ?? '',
                      style: textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF6C757D),
                        fontWeight: FontWeight.w400,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
                                  .deletePackage(
                                    servicesPackage: widget.servicesPackage!,
                                  )
                                  .then(
                                    (
                                      Either<String, List<String>> value,
                                    ) => value.fold(
                                      (String errorMessage) {
                                        // Error: show snackbar and stay on screen
                                        if (sheetContext.mounted) {
                                          sheetContext.showErrorSnackBar(
                                            message: errorMessage,
                                          );
                                        }
                                      },
                                      (List<String> affectedItems) {
                                        // Success: close sheet and show success snackbar, then pop
                                        if (sheetContext.mounted) {
                                          sheetContext.appRouter.maybePop();
                                        }

                                        if (context.mounted) {
                                          context.showSuccessSnackBar(
                                            message: LocaleKeys
                                                .package_successfully_deleted
                                                .tr(),
                                          );
                                          Future.delayed(
                                            const Duration(milliseconds: 1500),
                                            () {
                                              if (context.mounted) {
                                                context.appRouter.maybePop();
                                              }
                                            },
                                          );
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
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFDEDEDE)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  kBorderRadius,
                                ),
                              ),
                            ),
                            onPressed: () => sheetContext.appRouter.maybePop(),
                            child: Text(
                              LocaleKeys.cancel.tr(),
                              textAlign: TextAlign.center,
                              style: textTheme.titleMedium?.copyWith(
                                color: const Color(0xFF1A1A1A),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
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
