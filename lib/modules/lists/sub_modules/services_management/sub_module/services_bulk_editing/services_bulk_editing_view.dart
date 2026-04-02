import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/core/services/image_compression_service.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/cubit/services_management_cubit.dart';
import 'package:salon_template/modules/new_reservation/cubit/new_reservation_cubit.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/price_input_formatter.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_bulk_editing/cubit/services_bulk_editing_cubit.dart';
import 'package:salon_template/modules/new_reservation/widgets/service_list_tile.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/empty_state.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/premium_overlay.dart';
import 'package:salon_template/widgets/underline_tab.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/file_picker_x.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

enum ImportMode { services, packages }

@RoutePage()
class ServicesBulkEditingView extends StatefulWidget {
  final String currency;
  final VoidCallback? onSubmitted;

  /// initial lists, if unavailable will fetch from repository
  final List<Service>? initialServices;
  final List<ServicesPackage>? initialPackages;

  /// When true the view operates in "import mode":
  /// - only the provided [initialServices] are shown (no remote fetch)
  /// - the packages tab is hidden
  /// - all services are treated as new and will be created on submit
  final bool isImportMode;

  final ImportMode? importMode;

  const ServicesBulkEditingView({
    required this.currency,
    this.onSubmitted,
    this.initialServices,
    this.initialPackages,
    this.importMode,
    super.key,
  }) : isImportMode = importMode != null;

  @override
  State<ServicesBulkEditingView> createState() =>
      _ServicesBulkEditingViewState();
}

class _ServicesBulkEditingViewState extends State<ServicesBulkEditingView>
    with TickerProviderStateMixin {
  late final ImportMode? importMode = widget.importMode;
  late final bool isImportMode = widget.isImportMode;
  late final TabController _tabController;
  late final int? actionItemCount = isImportMode
      ? (importMode == ImportMode.packages
            ? widget.initialPackages?.length
            : widget.initialServices?.length)
      : null;
  // remember which tabs user has viewed so we only validate those
  late bool _servicesTabViewed = importMode != ImportMode.packages;
  late bool _packagesTabViewed = importMode == ImportMode.packages;

  // drafts are held in cubit state; do not replicate locally
  late final ServicesBulkEditingCubit _cubit;
  final GlobalKey<FormState> _servicesFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _packagesFormKey = GlobalKey<FormState>();
  final ScrollController _servicesScrollController = ScrollController();
  final ScrollController _packagesScrollController = ScrollController();
  final Map<String, GlobalKey> _serviceItemKeys = <String, GlobalKey>{};
  final Map<String, GlobalKey> _packageItemKeys = <String, GlobalKey>{};
  final Map<String, PlatformFile> _pickedServiceImages =
      <String, PlatformFile>{};
  final Map<String, PlatformFile> _pickedPackageImages =
      <String, PlatformFile>{};

  // prevent user from triggering multiple pick operations by rapidly tapping
  bool _isPickingServiceImage = false;
  bool _isPickingPackageImage = false;
  // controllers to keep focus when content updates
  final Map<String, TextEditingController> _serviceNameControllers =
      <String, TextEditingController>{};
  final Map<String, TextEditingController> _serviceDescriptionControllers =
      <String, TextEditingController>{};
  final Map<String, TextEditingController> _serviceDurationControllers =
      <String, TextEditingController>{};
  final Map<String, TextEditingController> _servicePriceControllers =
      <String, TextEditingController>{};
  final Map<String, TextEditingController> _packageNameControllers =
      <String, TextEditingController>{};
  final Map<String, TextEditingController> _packageDescriptionControllers =
      <String, TextEditingController>{};
  final Map<String, TextEditingController> _packageDurationControllers =
      <String, TextEditingController>{};
  final Map<String, TextEditingController> _packagePriceControllers =
      <String, TextEditingController>{};

  String _formatDurationValue(Duration duration) =>
      DateTimeHelper.formatDuration(duration: duration);

  TextEditingController _serviceNameController(String id, String text) =>
      _serviceNameControllers.putIfAbsent(
        id,
        () => TextEditingController(text: text),
      );

  TextEditingController _servicePriceController(String id, double value) =>
      _servicePriceControllers.putIfAbsent(
        id,
        () => TextEditingController(
          text: widget.isImportMode && value == 0.0 ? '' : value.toString(),
        ),
      );

  TextEditingController _serviceDescriptionController(String id, String text) =>
      _serviceDescriptionControllers.putIfAbsent(
        id,
        () => TextEditingController(text: text),
      );

  TextEditingController _serviceDurationController(String id, Duration value) {
    final TextEditingController controller = _serviceDurationControllers
        .putIfAbsent(
          id,
          () => TextEditingController(text: _formatDurationValue(value)),
        );
    final String formattedValue = _formatDurationValue(value);
    if (controller.text != formattedValue) {
      controller.text = formattedValue;
    }
    return controller;
  }

  TextEditingController _packageNameController(String id, String text) =>
      _packageNameControllers.putIfAbsent(
        id,
        () => TextEditingController(text: text),
      );

  TextEditingController _packagePriceController(String id, double value) =>
      _packagePriceControllers.putIfAbsent(
        id,
        () => TextEditingController(text: value.toString()),
      );

  TextEditingController _packageDescriptionController(String id, String text) =>
      _packageDescriptionControllers.putIfAbsent(
        id,
        () => TextEditingController(text: text),
      );

  TextEditingController _packageDurationController(String id, Duration value) {
    final TextEditingController controller = _packageDurationControllers
        .putIfAbsent(
          id,
          () => TextEditingController(text: _formatDurationValue(value)),
        );
    final String formattedValue = _formatDurationValue(value);
    if (controller.text != formattedValue) {
      controller.text = formattedValue;
    }
    return controller;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      // mark visited when user swipes or taps
      if (_tabController.index == 0) {
        _servicesTabViewed = true;
      } else if (_tabController.index == 1) {
        _packagesTabViewed = true;
      }
    });

    _cubit = ServicesBulkEditingCubit(
      servicesRepository: ServicesRepository(
        apiBaseHelper: GetIt.I<ApiBaseHelper>(),
        salonId: GetIt.I<AppServices>().salon!.id,
        userId: GetIt.I<AppServices>().user!.id,
      ),
    );
    _cubit.load(
      initialServices: widget.initialServices,
      initialPackages: widget.initialPackages,
      skipFetch: widget.importMode == ImportMode.services,
      importPackagesMode: widget.importMode == ImportMode.packages,
    );
    // no local drafts
  }

  Future<void> _pickServiceImage(int index) async {
    if (_isPickingServiceImage) {
      return; // already in progress
    }
    _isPickingServiceImage = true;
    try {
      final Either<String, FilePickerResult?> value =
          await DeviceHelper.pickImage();

      await value.fold(
        (String error) async {
          if (mounted) {
            CustomSnackBar.error(context, message: error);
          }
        },
        (FilePickerResult? result) async {
          final PlatformFile? pickedFile = result?.files.first;
          if (pickedFile == null) {
            return;
          }

          // compress before creating multipart so API gets smaller payload
          PlatformFile fileToUpload = pickedFile;
          final PlatformFile? compressed =
              await GetIt.I<ImageCompressionService>().compressImage(
                platformFile: pickedFile,
                quality: 70,
              );
          if (compressed != null) {
            fileToUpload = compressed;
          }

          final MultipartFile image = await fileToUpload.createMultipartFile();
          if (!mounted) {
            return;
          }

          final List<BulkEditableService> drafts =
              _cubit.state.serviceDrafts ?? <BulkEditableService>[];
          if (index < 0 || index >= drafts.length) {
            return;
          }

          setState(() {
            _pickedServiceImages[drafts[index].id] = fileToUpload;
          });
          _cubit.updateServiceDraft(index, image: image);
        },
      );
    } finally {
      _isPickingServiceImage = false;
    }
  }

  Future<void> _pickPackageImage(int index) async {
    if (_isPickingPackageImage) {
      return; // prevent duplicate calls
    }
    _isPickingPackageImage = true;
    try {
      final Either<String, FilePickerResult?> value =
          await DeviceHelper.pickImage();

      await value.fold(
        (String error) async {
          if (mounted) {
            CustomSnackBar.error(context, message: error);
          }
        },
        (FilePickerResult? result) async {
          final PlatformFile? pickedFile = result?.files.first;
          if (pickedFile == null) {
            return;
          }

          // compress image before upload
          PlatformFile fileToUpload = pickedFile;
          final PlatformFile? compressed =
              await GetIt.I<ImageCompressionService>().compressImage(
                platformFile: pickedFile,
                quality: 70,
              );
          if (compressed != null) {
            fileToUpload = compressed;
          }

          final MultipartFile image = await fileToUpload.createMultipartFile();
          if (!mounted) {
            return;
          }

          final List<BulkEditablePackage> drafts =
              _cubit.state.packageDrafts ?? <BulkEditablePackage>[];
          if (index < 0 || index >= drafts.length) {
            return;
          }

          setState(() {
            _pickedPackageImages[drafts[index].id] = fileToUpload;
          });
          _cubit.updatePackageDraft(index, image: image);
        },
      );
    } finally {
      _isPickingPackageImage = false;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _servicesScrollController.dispose();
    _packagesScrollController.dispose();
    for (final TextEditingController c in _serviceNameControllers.values) {
      c.dispose();
    }
    for (final TextEditingController c in _servicePriceControllers.values) {
      c.dispose();
    }
    for (final TextEditingController c
        in _serviceDescriptionControllers.values) {
      c.dispose();
    }
    for (final TextEditingController c in _serviceDurationControllers.values) {
      c.dispose();
    }
    for (final TextEditingController c in _packageNameControllers.values) {
      c.dispose();
    }
    for (final TextEditingController c
        in _packageDescriptionControllers.values) {
      c.dispose();
    }
    for (final TextEditingController c in _packageDurationControllers.values) {
      c.dispose();
    }
    for (final TextEditingController c in _packagePriceControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  GlobalKey _serviceItemKey(String id) =>
      _serviceItemKeys.putIfAbsent(id, () => GlobalKey());

  void _removeServiceAt(String serviceId, int index) {
    _serviceNameControllers.remove(serviceId)?.dispose();
    _serviceDescriptionControllers.remove(serviceId)?.dispose();
    _serviceDurationControllers.remove(serviceId)?.dispose();
    _servicePriceControllers.remove(serviceId)?.dispose();
    _serviceItemKeys.remove(serviceId);
    _pickedServiceImages.remove(serviceId);
    _cubit.removeServiceDraft(index);
  }

  GlobalKey _packageItemKey(String id) =>
      _packageItemKeys.putIfAbsent(id, () => GlobalKey());

  int? _firstInvalidServiceIndex(ServicesBulkEditingState state) {
    final List<BulkEditableService>? drafts = state.serviceDrafts;
    if (drafts == null) {
      return null;
    }
    for (int index = 0; index < drafts.length; index++) {
      final BulkEditableService service = drafts[index];
      // only consider services the user has modified; otherwise we
      // shouldn't block save just because existing data is invalid
      if (!service.isChanged) continue;
      // empty name or empty price field should be error; negative price remains error
      final String priceText =
          _servicePriceControllers[service.id]?.text.trim() ?? '';
      if (service.name.trim().isEmpty ||
          priceText.isEmpty ||
          service.price < 0) {
        return index;
      }
    }
    return null;
  }

  int? _firstInvalidPackageIndex(ServicesBulkEditingState state) {
    final List<BulkEditablePackage>? drafts = state.packageDrafts;
    if (drafts == null) {
      return null;
    }
    // When operating in packages import mode we must validate every package
    // (they are treated as new items). Otherwise only validate packages
    // that have actually changed to avoid blocking when user hasn't touched
    // existing items.
    final bool requireServicesForAll = importMode == ImportMode.packages;
    for (int index = 0; index < drafts.length; index++) {
      final BulkEditablePackage servicesPackage = drafts[index];
      if (!requireServicesForAll && !servicesPackage.isChanged) {
        continue;
      }
      final String priceText =
          _packagePriceControllers[servicesPackage.id]?.text.trim() ?? '';
      if (servicesPackage.name.trim().isEmpty ||
          priceText.isEmpty ||
          servicesPackage.price < 0) {
        return index;
      }
      // In packages-import mode, ensure every package contains at least one service.
      if (requireServicesForAll && servicesPackage.services.isEmpty) {
        return index;
      }
    }
    return null;
  }

  bool _hasValidationErrors(ServicesBulkEditingState state) {
    final bool hasServiceErrors =
        _servicesTabViewed && _firstInvalidServiceIndex(state) != null;
    final bool hasPackageErrors =
        _packagesTabViewed && _firstInvalidPackageIndex(state) != null;
    return hasServiceErrors || hasPackageErrors;
  }

  Future<void> _focusFirstValidationError(
    ServicesBulkEditingState state,
  ) async {
    // only search tabs the user has actually viewed
    final int? serviceErrorIndex = _servicesTabViewed
        ? _firstInvalidServiceIndex(state)
        : null;
    if (serviceErrorIndex != null) {
      _tabController.animateTo(0);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted) {
        return;
      }
      final List<BulkEditableService> drafts =
          state.serviceDrafts ?? <BulkEditableService>[];
      if (serviceErrorIndex >= drafts.length) {
        return;
      }
      final String id = drafts[serviceErrorIndex].id;
      final BuildContext? itemContext = _serviceItemKey(id).currentContext;
      if (itemContext != null) {
        await Scrollable.ensureVisible(
          itemContext,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
          alignment: 0.1,
        );
      }
      return;
    }

    final int? packageErrorIndex = _packagesTabViewed
        ? _firstInvalidPackageIndex(state)
        : null;
    if (packageErrorIndex != null) {
      _tabController.animateTo(1);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted) {
        return;
      }
      final List<BulkEditablePackage> drafts =
          state.packageDrafts ?? <BulkEditablePackage>[];
      if (packageErrorIndex >= drafts.length) {
        return;
      }
      final String id = drafts[packageErrorIndex].id;
      final BuildContext? itemContext = _packageItemKey(id).currentContext;
      if (itemContext != null) {
        await Scrollable.ensureVisible(
          itemContext,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
          alignment: 0.1,
        );
      }
    }
  }

  bool get _hasChanges {
    final ServicesBulkEditingState state = _cubit.state;
    return (state.serviceDrafts ?? const <BulkEditableService>[]).any(
          (BulkEditableService item) => item.isChanged,
        ) ||
        (state.packageDrafts ?? const <BulkEditablePackage>[]).any(
          (BulkEditablePackage item) => item.isChanged,
        );
  }

  List<Service> _allServicesForPicker() =>
      (_cubit.state.serviceDrafts ?? const <BulkEditableService>[])
          .map(
            (BulkEditableService draft) => draft.original.copyWith(
              name: draft.name,
              description: draft.description,
              price: draft.price,
            ),
          )
          .toList();

  Future<void> openServicesPicker(int packageIndex) async {
    final Size size = MediaQuery.of(context).size;

    final List<BulkEditablePackage> packageDrafts =
        _cubit.state.packageDrafts ?? <BulkEditablePackage>[];
    if (packageIndex < 0 || packageIndex >= packageDrafts.length) {
      return;
    }

    final List<Service> selectedServices = packageDrafts[packageIndex].services
        .toList();
    final List<Service> allServices = _allServicesForPicker();

    await CustomBottomSheet.show(
      context,
      title: LocaleKeys.all_services.tr(),
      height: size.height * 0.8,
      confirmText: LocaleKeys.confirm_adding.tr(),
      onConfirm: (BuildContext sheetContext) {
        _cubit.updatePackageDraft(packageIndex, services: selectedServices);
        Navigator.pop(sheetContext);
      },
      widget: (BuildContext sheetContext) => SizedBox(
        height: size.height * 0.8,
        child: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => ListView(
            padding: const EdgeInsets.only(top: 20, bottom: 120),
            shrinkWrap: true,
            children: allServices.map((Service service) {
              final bool isSelected = selectedServices.any(
                (Service s) => s.id == service.id,
              );
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: ServiceListTile(
                  service: service,
                  currency: widget.currency,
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

  Future<void> _submitBulk() async {
    final Either<String, void> result = await _cubit.submitBulkChanges();

    if (!mounted) {
      return;
    }

    result.fold(
      (String error) => CustomSnackBar.error(context, message: error),
      (_) {
        CustomSnackBar.successful(
          context,
          message: LocaleKeys.the_services_updated_successfully.tr(),
        );
        widget.onSubmitted?.call();
        context.router.maybePop(true);
      },
    );
  }

  Future<void> _showPreviewAndSubmit() async {
    final ServicesBulkEditingState state = _cubit.state;
    if (_hasValidationErrors(state)) {
      await _focusFirstValidationError(state);
      if (!mounted) {
        return;
      }
      if (_tabController.index == 0) {
        _servicesFormKey.currentState?.validate();
      } else {
        _packagesFormKey.currentState?.validate();
      }

      // If any package is missing services, show a specific message.
      final List<BulkEditablePackage> packageDrafts =
          state.packageDrafts ?? <BulkEditablePackage>[];
      final bool hasPackageMissingServices = packageDrafts.any(
        (BulkEditablePackage p) =>
            p.services.isEmpty &&
            (importMode == ImportMode.packages || p.isChanged),
      );
      if (hasPackageMissingServices) {
        CustomSnackBar.error(
          context,
          message: LocaleKeys.you_have_to_add_at_least_service_to_package.tr(),
        );
        return;
      }

      CustomSnackBar.error(
        context,
        message: LocaleKeys.please_fill_out_the_form.tr(),
      );
      return;
    }

    if (!_hasChanges) {
      CustomSnackBar.warning(
        context,
        message: LocaleKeys.there_are_no_changes_to_save.tr(),
      );
      return;
    }

    final List<BulkEditableService> changedServices =
        (state.serviceDrafts ?? const <BulkEditableService>[])
            .where((BulkEditableService item) => item.isChanged)
            .toList();
    final List<BulkEditablePackage> changedPackages =
        (state.packageDrafts ?? const <BulkEditablePackage>[])
            .where((BulkEditablePackage item) => item.isChanged)
            .toList();

    await CustomBottomSheet.show(
      context,
      title: LocaleKeys.preview_changes.tr(),
      confirmText: LocaleKeys.save_changes.tr(),
      height: 700,
      onConfirm: (BuildContext sheetContext) {
        Navigator.of(sheetContext).maybePop();
        _submitBulk();
      },
      widget: (BuildContext context) {
        final ThemeData theme = Theme.of(context);
        final TextTheme textTheme = theme.textTheme;
        return BlocProvider<ServicesBulkEditingCubit>.value(
          value: _cubit,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(top: 12, bottom: 20),
            children: <Widget>[
              if (changedServices.isNotEmpty) ...<Widget>[
                Text(LocaleKeys.services.tr(), style: textTheme.titleMedium),
                const Gap(8),
                ...changedServices.map(
                  (BulkEditableService service) => Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Builder(
                          builder: (BuildContext context) {
                            ImageProvider? override;
                            final PlatformFile? pf =
                                _pickedServiceImages[service.id];
                            if (pf != null) {
                              override = kIsWeb
                                  ? MemoryImage(pf.bytes!)
                                  : FileImage(File(pf.path!));
                            }
                            return ServiceListTile(
                              service: service.original.copyWith(
                                name: service.name,
                                description: service.description,
                                duration: service.duration,
                                price: service.price,
                              ),
                              currency: widget.currency,
                              removeBorder: true,
                              imageOverride: override,
                            );
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Text(
                            '${LocaleKeys.service_duration.tr()}: ${_formatDurationValue(service.duration)}',
                            style: textTheme.bodySmall,
                          ),
                        ),
                        if (service.description.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: Text(
                              service.description,
                              style: textTheme.bodySmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const Gap(12),
              ],
              if (changedPackages.isNotEmpty) ...<Widget>[
                Text(
                  LocaleKeys.services_packages.tr(),
                  style: textTheme.titleMedium,
                ),
                const Gap(8),
                ...changedPackages.map(
                  (BulkEditablePackage servicesPackage) => Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Builder(
                            builder: (BuildContext context) {
                              ImageProvider? override;
                              final PlatformFile? pf =
                                  _pickedPackageImages[servicesPackage.id];
                              if (pf != null) {
                                override = kIsWeb
                                    ? MemoryImage(pf.bytes!)
                                    : FileImage(File(pf.path!));
                              }
                              return ServiceListTile(
                                service: servicesPackage.original.copyWith(
                                  name: servicesPackage.name,
                                  description: servicesPackage.description,
                                  duration: servicesPackage.duration,
                                  price: servicesPackage.price,
                                ),
                                currency: widget.currency,
                                removeBorder: true,
                                imageOverride: override,
                              );
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                            child: Text(
                              '${LocaleKeys.package_duration.tr()}: ${_formatDurationValue(servicesPackage.duration)}',
                              style: textTheme.bodySmall,
                            ),
                          ),
                          if (servicesPackage.description.trim().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                              child: Text(
                                servicesPackage.description,
                                style: textTheme.bodySmall?.copyWith(
                                  color: kDarkWhiteColor500,
                                ),
                              ),
                            ),
                          if (servicesPackage.services.isNotEmpty) ...<Widget>[
                            const Gap(8),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.start,
                                alignment: WrapAlignment.start,
                                runAlignment: WrapAlignment.start,
                                children: servicesPackage.services
                                    .map(
                                      (Service service) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: context
                                              .appColors
                                              .surfaceContainerHigh,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          service.name,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color:
                                                    context.appColors.onSurface,
                                              ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildServiceTile(
    BulkEditableService service,
    int index,
    bool disabled,
  ) {
    final String imageUrl = service.original.imgUrl?.trim() ?? '';
    final bool hasImage = imageUrl.isNotEmpty;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final PlatformFile? pickedImage = _pickedServiceImages[service.id];

    return KeyedSubtree(
      key: _serviceItemKey(service.id),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              GestureDetector(
                onTap: disabled ? null : () => _pickServiceImage(index),
                child: Stack(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: kWhiteColor200,
                      backgroundImage: pickedImage != null
                          ? (kIsWeb
                                ? MemoryImage(pickedImage.bytes!)
                                : Image.file(File(pickedImage.path!)).image)
                          : (hasImage
                                ? CachedNetworkImageProvider(imageUrl)
                                : null),
                      child: pickedImage != null || hasImage
                          ? null
                          : const Icon(
                              Icons.add_photo_alternate_outlined,
                              color: kDarkWhiteColor500,
                            ),
                    ),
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
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    BorderlessTextField(
                      controller: _serviceNameController(
                        service.id,
                        service.name,
                      ),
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
                              style: textTheme.titleMedium?.copyWith(
                                color: kRedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      enabled: !disabled,
                      onChanged: (String value) {
                        if (!disabled) {
                          _cubit.updateServiceDraft(index, name: value);
                        }
                      },
                      validator: (String? value) => FormValidator.required(
                        value,
                        LocaleKeys.enter_service_name.tr(),
                      ),
                    ),
                    const Gap(8),
                    Row(
                      spacing: 8,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: BorderlessTextField(
                            controller: _serviceDurationController(
                              service.id,
                              service.duration,
                            ),
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w400,
                            ),
                            labelWidget: RichText(
                              text: TextSpan(
                                text: LocaleKeys.service_duration.tr(),
                                style: textTheme.bodyLarge?.copyWith(
                                  color: kBlackColor900,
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
                            enabled: !disabled,
                            readOnly: true,
                            suffixWidget: const Icon(
                              Icons.access_time_outlined,
                            ),
                            onTap: () async {
                              if (disabled) {
                                return;
                              }

                              final Duration? pickedDuration =
                                  await DateTimeHelper.durationDialogPicker(
                                    context: context,
                                    title: LocaleKeys.service_duration.tr(),
                                    initialDuration: service.duration,
                                  );

                              if (pickedDuration == null || !mounted) {
                                return;
                              }

                              _serviceDurationController(
                                service.id,
                                pickedDuration,
                              ).text = _formatDurationValue(
                                pickedDuration,
                              );
                              _cubit.updateServiceDraft(
                                index,
                                duration: pickedDuration,
                              );
                            },
                          ),
                        ),
                        Expanded(
                          child: BorderlessTextField(
                            controller: _servicePriceController(
                              service.id,
                              service.price,
                            ),
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w400,
                            ),
                            labelWidget: RichText(
                              text: TextSpan(
                                text: LocaleKeys.price.tr(),
                                style: textTheme.bodyLarge?.copyWith(
                                  color: kBlackColor900,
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
                              padding: const EdgeInsetsDirectional.only(
                                end: 12.0,
                              ),
                              child: MoneyText(
                                currency: widget.currency,
                                value: null,
                                currencyStyle: context.appTextStyles.button,
                              ),
                            ),
                            enabled: !disabled,
                            onChanged: (String value) {
                              if (!disabled) {
                                final double parsed =
                                    double.tryParse(value) ?? 0;
                                _cubit.updateServiceDraft(index, price: parsed);
                              }
                            },
                            validator: (String? value) =>
                                FormValidator.minValue(
                                  value,
                                  0,
                                  LocaleKeys.please_enter_the_service_price
                                      .tr(),
                                ) ??
                                FormValidator.required(
                                  value,
                                  LocaleKeys.please_enter_the_service_price
                                      .tr(),
                                ),
                          ),
                        ),
                      ],
                    ),
                    const Gap(8),
                    BorderlessTextField(
                      controller: _serviceDescriptionController(
                        service.id,
                        service.description,
                      ),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                      labelWidget: Text(
                        LocaleKeys.service_description.tr(),
                        style: textTheme.bodyLarge?.copyWith(
                          color: kBlackColor900,
                        ),
                      ),
                      enabled: !disabled,
                      textInputAction: TextInputAction.newline,
                      keyboardType: TextInputType.multiline,
                      minLines: 3,
                      maxLines: 6,
                      maxLength: 255,
                      inputFormatters: <TextInputFormatter>[
                        LengthLimitingTextInputFormatter(255),
                      ],
                      onChanged: (String value) {
                        if (!disabled) {
                          _cubit.updateServiceDraft(index, description: value);
                        }
                      },
                      validator: (String? value) {
                        if (value != null && value.trim().length > 255) {
                          return LocaleKeys.description_max_length.tr();
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              if (widget.isImportMode)
                IconButton(
                  onPressed: disabled
                      ? null
                      : () => _removeServiceAt(service.id, index),
                  icon: const Icon(Icons.delete_outline),
                  color: kRedColor,
                  tooltip: LocaleKeys.remove.tr(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPackageTile(
    BulkEditablePackage servicesPackage,
    int index,
    bool disabled,
  ) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String imageUrl = servicesPackage.original.imgUrl?.trim() ?? '';
    final bool hasImage = imageUrl.isNotEmpty;
    final PlatformFile? pickedImage = _pickedPackageImages[servicesPackage.id];

    return KeyedSubtree(
      key: _packageItemKey(servicesPackage.id),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              GestureDetector(
                onTap: (disabled || _isPickingPackageImage)
                    ? null
                    : () => _pickPackageImage(index),
                child: Stack(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: kWhiteColor200,
                      backgroundImage: pickedImage != null
                          ? (kIsWeb
                                ? MemoryImage(pickedImage.bytes!)
                                : Image.file(File(pickedImage.path!)).image)
                          : (hasImage
                                ? CachedNetworkImageProvider(imageUrl)
                                : null),
                      child: pickedImage != null || hasImage
                          ? null
                          : const Icon(
                              Icons.add_photo_alternate_outlined,
                              color: kDarkWhiteColor500,
                            ),
                    ),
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
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    BorderlessTextField(
                      controller: _packageNameController(
                        servicesPackage.id,
                        servicesPackage.name,
                      ),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                      labelWidget: RichText(
                        text: TextSpan(
                          text: LocaleKeys.package_name.tr(),
                          style: textTheme.bodyLarge?.copyWith(
                            color: kBlackColor900,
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
                      enabled: !disabled,
                      onChanged: (String value) {
                        if (!disabled) {
                          _cubit.updatePackageDraft(index, name: value);
                        }
                      },
                      validator: (String? value) => FormValidator.required(
                        value,
                        LocaleKeys.enter_package_name.tr(),
                      ),
                    ),
                    const Gap(8),
                    Row(
                      spacing: 8,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: BorderlessTextField(
                            controller: _packageDurationController(
                              servicesPackage.id,
                              servicesPackage.duration,
                            ),
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w400,
                            ),
                            labelWidget: RichText(
                              text: TextSpan(
                                text: LocaleKeys.package_duration.tr(),
                                style: textTheme.bodyLarge?.copyWith(
                                  color: kBlackColor900,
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
                            enabled: !disabled,
                            readOnly: true,
                            suffixWidget: const Icon(
                              Icons.access_time_outlined,
                            ),
                            onTap: () async {
                              if (disabled) {
                                return;
                              }

                              final Duration? pickedDuration =
                                  await DateTimeHelper.durationDialogPicker(
                                    context: context,
                                    title: LocaleKeys.package_duration.tr(),
                                    initialDuration: servicesPackage.duration,
                                  );

                              if (pickedDuration == null || !mounted) {
                                return;
                              }

                              _packageDurationController(
                                servicesPackage.id,
                                pickedDuration,
                              ).text = _formatDurationValue(
                                pickedDuration,
                              );
                              _cubit.updatePackageDraft(
                                index,
                                duration: pickedDuration,
                              );
                            },
                          ),
                        ),
                        Expanded(
                          child: BorderlessTextField(
                            controller: _packagePriceController(
                              servicesPackage.id,
                              servicesPackage.price,
                            ),
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w400,
                            ),
                            labelWidget: RichText(
                              text: TextSpan(
                                text: LocaleKeys.price.tr(),
                                style: textTheme.bodyLarge?.copyWith(
                                  color: kBlackColor900,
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
                              padding: const EdgeInsetsDirectional.only(
                                end: 12.0,
                              ),
                              child: MoneyText(
                                currency: widget.currency,
                                value: null,
                                currencyStyle: context.appTextStyles.button,
                              ),
                            ),
                            enabled: !disabled,
                            onChanged: (String value) {
                              if (!disabled) {
                                final double parsed =
                                    double.tryParse(value) ?? 0;
                                _cubit.updatePackageDraft(index, price: parsed);
                              }
                            },
                            validator: (String? value) =>
                                FormValidator.minValue(
                                  value,
                                  0,
                                  LocaleKeys.please_enter_the_service_price
                                      .tr(),
                                ) ??
                                FormValidator.required(
                                  value,
                                  LocaleKeys.please_enter_the_service_price
                                      .tr(),
                                ),
                          ),
                        ),
                      ],
                    ),
                    const Gap(8),
                    BorderlessTextField(
                      controller: _packageDescriptionController(
                        servicesPackage.id,
                        servicesPackage.description,
                      ),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                      labelWidget: Text(
                        LocaleKeys.package_description.tr(),
                        style: textTheme.bodyLarge?.copyWith(
                          color: kBlackColor900,
                        ),
                      ),
                      enabled: !disabled,
                      textInputAction: TextInputAction.newline,
                      keyboardType: TextInputType.multiline,
                      minLines: 3,
                      maxLines: 6,
                      maxLength: 255,
                      inputFormatters: <TextInputFormatter>[
                        LengthLimitingTextInputFormatter(255),
                      ],
                      onChanged: (String value) {
                        if (!disabled) {
                          _cubit.updatePackageDraft(index, description: value);
                        }
                      },
                      validator: (String? value) {
                        if (value != null && value.trim().length > 255) {
                          return LocaleKeys.description_max_length.tr();
                        }
                        return null;
                      },
                    ),
                    kGap14,

                    // divider and services count
                    const Divider(height: 1),
                    kGap10,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          LocaleKeys.services.tr(),
                          style: textTheme.titleMedium,
                        ),
                        Text(
                          '(${servicesPackage.services.length})',
                          style: textTheme.titleSmall?.copyWith(
                            color: kDarkWhiteColor500,
                          ),
                        ),
                      ],
                    ),
                    kGap8,

                    // services list
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.start,
                        alignment: WrapAlignment.start,
                        runAlignment: WrapAlignment.start,
                        children: servicesPackage.services
                            .map(
                              (Service service) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: context.appColors.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  service.name,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: context.appColors.onSurface,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    kGap20,

                    // edit services button
                    servicesPackage.services.isEmpty
                        ? ElevatedButton(
                            onPressed: disabled
                                ? null
                                : () => openServicesPicker(index),
                            child: Text(LocaleKeys.add_services.tr()),
                          )
                        : OutlinedButton(
                            onPressed: disabled
                                ? null
                                : () => openServicesPicker(index),
                            child: Text(LocaleKeys.edit_services.tr()),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // during loading we'll show the real tile greyed out via Skeletonizer
  // manually build a placeholder card matching the shape of a real service tile
  Widget _buildServiceSkeletonTile(BuildContext context) => Skeletonizer(
    enabled: true,
    child: Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Skeleton.leaf(child: CircleAvatar(radius: 24)),
            const Gap(12),
            Expanded(
              child: Row(
                spacing: 8,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          height: 14,
                          width: 90,
                          color: context.appColors.surfaceContainerLowest,
                        ),
                        const Gap(8),
                        Container(
                          height: 42,
                          color: context.appColors.surfaceContainerLowest,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          height: 14,
                          width: 48,
                          color: context.appColors.surfaceContainerLowest,
                        ),
                        const Gap(8),
                        Container(
                          height: 42,
                          color: context.appColors.surfaceContainerLowest,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildPackageSkeletonTile(BuildContext context) => Skeletonizer(
    enabled: true,
    child: Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Skeleton.leaf(child: CircleAvatar(radius: 24)),
            const Gap(12),
            Expanded(
              child: Column(
                children: <Widget>[
                  Row(
                    spacing: 8,
                    children: <Widget>[
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              height: 14,
                              width: 100,
                              color: context.appColors.surfaceContainerLowest,
                            ),
                            const Gap(8),
                            Container(
                              height: 42,
                              color: context.appColors.surfaceContainerLowest,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              height: 14,
                              width: 48,
                              color: context.appColors.surfaceContainerLowest,
                            ),
                            const Gap(8),
                            Container(
                              height: 42,
                              color: context.appColors.surfaceContainerLowest,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  kGap14,
                  const Divider(height: 1),
                  kGap10,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        height: 14,
                        width: 70,
                        color: context.appColors.surfaceContainerLowest,
                      ),
                      Container(
                        height: 14,
                        width: 28,
                        color: context.appColors.surfaceContainerLowest,
                      ),
                    ],
                  ),
                  kGap8,
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List<Widget>.generate(
                        3,
                        (_) => Container(
                          width: 80,
                          height: 28,
                          decoration: BoxDecoration(
                            color: context.appColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                  ),
                  kGap20,
                  Container(
                    height: 40,
                    color: context.appColors.surfaceContainerLowest,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildServicesSkeletonList() => ListView.builder(
    controller: _servicesScrollController,
    padding: const EdgeInsets.only(top: 12, bottom: 120),
    itemCount: 4,
    itemBuilder: (BuildContext context, int index) =>
        _buildServiceSkeletonTile(context),
  );

  Widget _buildPackagesSkeletonList() => ListView.builder(
    controller: _packagesScrollController,
    padding: const EdgeInsets.only(top: 12, bottom: 120),
    itemCount: 3,
    itemBuilder: (BuildContext context, int index) =>
        _buildPackageSkeletonTile(context),
  );

  @override
  Widget build(BuildContext context) => Container(
    decoration: kLinearGradientDecoration,
    child: BlocProvider<ServicesBulkEditingCubit>.value(
      value: _cubit,
      child: BlocBuilder<ServicesBulkEditingCubit, ServicesBulkEditingState>(
        builder: (BuildContext context, ServicesBulkEditingState state) {
          final TextTheme textTheme = Theme.of(context).textTheme;
          final bool isDraftsLoading = state.serviceDrafts == null;
          final List<BulkEditableService> serviceDrafts =
              state.serviceDrafts ?? <BulkEditableService>[];
          final List<BulkEditablePackage> packageDrafts =
              state.packageDrafts ?? <BulkEditablePackage>[];
          final bool hasPackages = widget.importMode == ImportMode.packages
              ? (isDraftsLoading || packageDrafts.isNotEmpty)
              : !widget.isImportMode &&
                    (isDraftsLoading || packageDrafts.isNotEmpty);
          // Show tabs only in normal mode (not in either import mode).
          final bool showBothTabs = hasPackages && !widget.isImportMode;
          logger.i(
            'Building ServicesBulkEditingView ${isDraftsLoading ? "(loading)" : ""} - '
            '${serviceDrafts.length} service drafts, '
            '${packageDrafts.length} package drafts',
          );

          Widget servicesBody() {
            if (isDraftsLoading) {
              return _buildServicesSkeletonList();
            }
            if (serviceDrafts.isEmpty) {
              return Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  EmptyState(title: LocaleKeys.empty_service_message.tr()),
                ],
              );
            }
            return Form(
              key: _servicesFormKey,
              child: ListView.builder(
                controller: _servicesScrollController,
                padding: const EdgeInsets.only(top: 12, bottom: 120),
                itemCount: serviceDrafts.length,
                itemBuilder: (BuildContext context, int index) =>
                    _buildServiceTile(
                      serviceDrafts[index],
                      index,
                      state.requestStatus.isLoading,
                    ),
              ),
            );
          }

          Widget packagesBody() {
            if (isDraftsLoading) {
              return _buildPackagesSkeletonList();
            }
            if (packageDrafts.isEmpty) {
              return Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  EmptyState(title: LocaleKeys.no_services_packages_found.tr()),
                ],
              );
            }
            return Form(
              key: _packagesFormKey,
              child: ListView.builder(
                controller: _packagesScrollController,
                padding: const EdgeInsets.only(top: 12, bottom: 120),
                itemCount: packageDrafts.length,
                itemBuilder: (BuildContext context, int index) =>
                    _buildPackageTile(
                      packageDrafts[index],
                      index,
                      state.requestStatus.isLoading,
                    ),
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: Text(
                isImportMode
                    ? importMode == ImportMode.services
                          ? LocaleKeys.confirm_imported_services.tr()
                          : LocaleKeys.confirm_imported_packages.tr()
                    : LocaleKeys.edit_services_and_packages.tr(),
              ),
              leading: NavigationHelper.buildBackButton(context),
              actions: <Widget>[
                // Draft count (services or packages in import mode)
                if (actionItemCount != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Center(
                      child: Text(
                        '$actionItemCount',
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ),
              ],
              bottom: showBothTabs
                  ? UnderlineTabs(
                      controller: _tabController,
                      fillWidth: true,
                      backgroundColor: kTransparent,
                      slim: true,
                      tabs: <String>[
                        LocaleKeys.services.tr(),
                        LocaleKeys.services_packages.tr(),
                      ],
                    )
                  : null,
            ),
            body: Column(
              children: <Widget>[
                Expanded(
                  child: showBothTabs
                      ? TabBarView(
                          controller: _tabController,
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            servicesBody(),
                            packagesBody().withPremiumOverlay(),
                          ],
                        )
                      : widget.importMode == ImportMode.packages
                      ? packagesBody().withPremiumOverlay()
                      : servicesBody(),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: IndicatorButton(
                      text: isImportMode
                          ? importMode == ImportMode.services
                                ? LocaleKeys.confirm_imported_services.tr()
                                : LocaleKeys.confirm_imported_packages.tr()
                          : LocaleKeys.save_changes.tr(),
                      onLoadingText: LocaleKeys.saving_changes.tr(),
                      isLoading: state.requestStatus.isLoading,
                      onPressed: () {
                        if (state.requestStatus.isLoading) {
                          return;
                        }
                        _showPreviewAndSubmit();
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
