import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding_platform_interface/src/models/placemark.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/core/services/image_compression_service.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/dialog_helper.dart';
import 'package:salon_template/models/place_result.dart';
import 'package:salon_template/modules/lists/sub_modules/account_information/cubit/account_information_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/location_selection_sheet.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/widgets/custom_rect_tween.dart';

/// Standalone card that manages salon identity data (name, logo, location,
/// commercial register). Uses its own `AccountInformationCubit` instance so
/// it doesn't interfere with the personal-account form.
class SalonDataCard extends StatefulWidget {
  const SalonDataCard({super.key, this.highlightLocation = false});

  /// When `true`, the city and neighborhood fields are visually highlighted
  /// to draw the user's attention (e.g., after a 409 campaign-subscription error).
  final bool highlightLocation;

  @override
  State<SalonDataCard> createState() => SalonDataCardState();
}

class SalonDataCardState extends State<SalonDataCard> {
  late final TextEditingController _nameController = TextEditingController();
  final TextEditingController _crNameController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _initialized = false;

  /// Validates the embedded salon-data form.
  /// Returns `true` when there are no validation errors.
  bool validateForm() => _formKey.currentState?.validate() ?? false;

  @override
  void dispose() {
    _nameController.dispose();
    _crNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);

    // AccountInformationCubit is provided by the parent (SalonSettingsView)
    // via MultiBlocProvider — no local cubit creation needed here.
    return Container(
      decoration: containerDecoration(context),
      margin: const EdgeInsets.symmetric(horizontal: 12.0),
      padding: const EdgeInsets.all(14),
      // BlocConsumer keeps init logic (populate name controller) and rebuild
      // logic co-located while listening to a single cubit from the tree.
      child: BlocConsumer<AccountInformationCubit, AccountInformationState>(
        listenWhen:
            (AccountInformationState prev, AccountInformationState curr) =>
                !curr.requestStatus.isLoading &&
                curr.salon != null &&
                !_initialized,
        listener: (BuildContext ctx, AccountInformationState state) {
          _nameController.text = state.salon?.name ?? '';
          _initialized = true;
        },
        // Only rebuild when data used directly in this builder changes;
        // each extracted section widget manages its own granular rebuilds.
        buildWhen:
            (AccountInformationState prev, AccountInformationState curr) =>
                prev.salon != curr.salon ||
                prev.requestStatus != curr.requestStatus,
        builder: (BuildContext ctx, AccountInformationState state) {
          // Show skeleton bones on first load (salon not yet fetched).
          final bool isFirstLoad =
              state.requestStatus.isLoading && state.salon == null;

          return Skeletonizer(
            enabled: isFirstLoad,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // ── Section header ─────────────────────────────────────
                  Text(
                    LocaleKeys.account_data.tr(),
                    style: textTheme.titleMedium,
                  ),
                  kGap10,

                  // ── 1. Salon logo ───────────────────────────────────────
                  const _SalonLogoSection(),

                  // ── 2. Salon name display ───────────────────────────────
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 14),
                      child: Text(
                        state.salon?.name ?? BoneMock.chars(16),
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ),

                  // ── 3. Salon name field ─────────────────────────────────
                  Padding(
                    padding: itemPadding,
                    child: BorderlessTextField(
                      controller: _nameController,
                      textInputAction: TextInputAction.done,
                      enabled: !state.requestStatus.isLoading,
                      labelWidget: RichText(
                        text: TextSpan(
                          text: LocaleKeys.salon_name.tr(),
                          style: textTheme.bodyMedium?.copyWith(
                            color: context.appColors.onSurfaceSecondary,
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: ' *',
                              style: textTheme.bodyMedium?.copyWith(
                                color: context.appColors.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                      onChanged: (String value) =>
                          ctx.read<AccountInformationCubit>().setName(value),
                      validator: (String? value) =>
                          FormValidator.required(
                            value,
                            LocaleKeys.enter_your_salon_name.tr(),
                          ) ??
                          ((value?.length ?? 0) < 3
                              ? LocaleKeys
                                    .the_name_must_be_at_least_3_characters
                                    .tr()
                              : null),
                    ),
                  ),

                  // ── 4. Location picker ───────────────────────────────────
                  const Padding(
                    padding: itemPadding,
                    child: _SalonLocationPicker(),
                  ),

                  // // ── 4b. City / Neighborhood pickers ────────────────────
                  // if (!kIsWeb)
                  //   Padding(
                  //     padding: itemPadding,
                  //     child: _SalonCityNeighborhoodSection(
                  //       highlightLocation: widget.highlightLocation,
                  //     ),
                  //   ),

                  // ── 5. Commercial register ──────────────────────────────
                  Padding(
                    padding: itemPadding,
                    child: _SalonCommercialRegisterPicker(
                      crNameController: _crNameController,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Private section widgets ────────────────────────────────────────────────
// Each widget has its own targeted BlocBuilder / buildWhen so only the
// affected part of the tree rebuilds when its specific slice of state changes.

/// Displays the salon logo with an edit overlay. Rebuilds only when the
/// picked image or the persisted salon image changes.
class _SalonLogoSection extends StatelessWidget {
  const _SalonLogoSection();

  @override
  Widget build(BuildContext context) => Center(
    child: BlocBuilder<AccountInformationCubit, AccountInformationState>(
      buildWhen: (AccountInformationState prev, AccountInformationState curr) =>
          prev.image != curr.image || prev.salon != curr.salon,
      builder: (BuildContext context, AccountInformationState state) {
        final String? salonImage = state.salon?.imagePath;

        final ImageProvider backgroundImage;
        if (state.image == null) {
          backgroundImage = (salonImage?.trim().isNotEmpty ?? false)
              ? CachedNetworkImageProvider(salonImage!)
              : kPersonPlaceholder.image;
        } else {
          backgroundImage = kIsWeb
              ? MemoryImage(state.image!.bytes!)
              : Image.file(File(state.image!.path!)).image;
        }

        return GestureDetector(
          onTap: () async {
            if (state.requestStatus.isLoading) return;
            DeviceHelper.pickImage().then(
              (Either<String, FilePickerResult?> value) => value.fold(
                (String error) => CustomSnackBar.error(context, message: error),
                (FilePickerResult? result) async {
                  PlatformFile? pickedFile = result?.files.first;
                  if (pickedFile != null) {
                    final PlatformFile? compressed =
                        await GetIt.I<ImageCompressionService>().compressImage(
                          platformFile: pickedFile,
                          quality: 60,
                        );
                    pickedFile = compressed ?? pickedFile;
                    if (context.mounted) {
                      context.read<AccountInformationCubit>().imageChanged(
                        pickedFile,
                      );
                    }
                  }
                },
              ),
            );
          },
          child: Stack(
            children: <Widget>[
              CircleAvatar(
                radius: 36,
                backgroundColor: context.appColors.outline,
                backgroundImage: backgroundImage,
              ),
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
                    color: Colors.black,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

/// Tappable map-background widget that opens the place picker.
/// Rebuilds only when location-related state changes.
class _SalonLocationPicker extends StatelessWidget {
  const _SalonLocationPicker();

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<AccountInformationCubit, AccountInformationState>(
    buildWhen: (AccountInformationState prev, AccountInformationState curr) =>
        prev.placeGeometry != curr.placeGeometry ||
        prev.placemark != curr.placemark ||
        prev.salon != curr.salon ||
        prev.requestStatus != curr.requestStatus,
    builder: (BuildContext context, AccountInformationState state) =>
        GestureDetector(
          onTap: () async {
            if (state.requestStatus.isLoading) return;
            final PlaceGeometry placeGeometry =
                state.placeGeometry ??
                state.salon?.placeGeometry ??
                PlaceGeometry(
                  geohash: '',
                  latitude: 24.774265,
                  longitude: 46.738586,
                );
            final PlaceResult? result = await context.appRouter
                .push<PlaceResult>(
                  PlacePickerRoute(initialPosition: placeGeometry.getLatLng),
                );

            if (result == null || !context.mounted) {
              return;
            }

            final Placemark placemark = await result.resolvePlacemark();
            if (!context.mounted) {
              return;
            }

            context.read<AccountInformationCubit>().addressChanged(
              placemark: placemark,
              placeGeometry: result.toPlaceGeometry(placemark: placemark),
            );
          },
          child: _LocationPickerDisplay(state: state),
        ),
  );
}

/// Pure display widget for the location picker tile.
/// Extracts the deeply-nested ternary address logic into readable if/else.
class _LocationPickerDisplay extends StatelessWidget {
  const _LocationPickerDisplay({required this.state});

  final AccountInformationState state;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Size size = MediaQuery.sizeOf(context);

    // Resolve which address to show: newly-picked > persisted salon > empty.
    final String? line1 =
        state.placemark?.locality ?? state.salon?.placeGeometry?.cityCode;
    final String? line2 =
        state.placemark?.street ?? state.salon?.placeGeometry?.address;

    return SizedBox(
      height: 80,
      width: double.maxFinite,
      child: ClipRRect(
        borderRadius: kDefaultRadius,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.asset(
              AppStrings.googleMapBGImage,
              width: size.width,
              fit: BoxFit.cover,
            ),
            ColoredBox(
              color: context.appColors.mapOverlayScrim,
              child: Align(
                alignment: Alignment.center,
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: 36,
                    maxHeight: 56,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: context.appColors.surface,
                    borderRadius: BorderRadius.circular(300),
                  ),
                  child: line1 == null && line2 == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              LocaleKeys.salon_location_on_map.tr(),
                              textAlign: TextAlign.center,
                              style: textTheme.bodyLarge?.copyWith(
                                color: context.appColors.onSurfaceHint,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Text(
                                line1 ?? '',
                                style: textTheme.bodyLarge,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                line2 ?? '',
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: context.appColors.onSurfaceHint,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tappable field that lets the user pick the commercial register document.
/// Rebuilds only when the register file or loading state changes.
class _SalonCommercialRegisterPicker extends StatelessWidget {
  const _SalonCommercialRegisterPicker({required this.crNameController});

  final TextEditingController crNameController;

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<AccountInformationCubit, AccountInformationState>(
    buildWhen: (AccountInformationState prev, AccountInformationState curr) =>
        prev.commercialRegister != curr.commercialRegister ||
        prev.requestStatus != curr.requestStatus,
    builder: (BuildContext context, AccountInformationState state) {
      final TextTheme textTheme = Theme.of(context).textTheme;
      final dynamic cr = state.commercialRegister;
      final String? crUrl = state.salon?.commercialRegisterUrl;
      final String? crNameResolved =
          state.commercialRegister?.path?.getFileNameFromUrl ??
          crUrl?.getFileNameFromUrl;
      final bool isPhoto = crNameResolved?.isImage ?? false;

      WidgetsBinding.instance.addPostFrameCallback(
        (_) => crNameController.text = crNameResolved ?? '',
      );

      return GestureDetector(
        onTap: () async {
          if (state.requestStatus.isLoading) return;
          DeviceHelper.pickFile(
            type: FileType.custom,
            allowedExtensions: <String>['pdf', 'jpg', 'png'],
          ).then(
            (Either<String, FilePickerResult?> value) => value.fold(
              (String error) => CustomSnackBar.error(context, message: error),
              (FilePickerResult? result) async {
                PlatformFile? pickedFile = result?.files.first;
                // PDF files are not compressed; images are.
                final bool picked = pickedFile?.extension != 'pdf';
                if (picked && pickedFile != null && !kIsWeb) {
                  final PlatformFile? compressed =
                      await GetIt.I<ImageCompressionService>().compressImage(
                        platformFile: pickedFile,
                        quality: 60,
                      );
                  if (compressed != null) pickedFile = compressed;
                }
                if (pickedFile != null && context.mounted) {
                  context
                      .read<AccountInformationCubit>()
                      .commercialRegisterChanged(pickedFile, picked);
                }
              },
            ),
          );
        },
        child: Hero(
          tag: 'cr_salon_data_card',
          flightShuttleBuilder: kFlightShuttleBuilder,
          createRectTween: (Rect? begin, Rect? end) =>
              CustomRectTween(begin: begin, end: end),
          child: BorderlessTextField(
            enabled: false,
            controller: crNameController,
            labelWidget: Text(
              LocaleKeys.commercial_register.tr(),
              style: textTheme.bodyLarge?.copyWith(
                color: context.appColors.onSurfaceSecondary,
              ),
            ),
            suffixWidget: InkWell(
              onTap: () => DialogHelper.showHeroDialog(
                context,
                tag: 'cr_salon_data_card',
                child: _CommercialRegisterDialog(
                  cr: cr,
                  crUrl: crUrl,
                  isPhoto: isPhoto,
                  requestStatus: state.requestStatus,
                  crNameController: crNameController,
                ),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 5, 12),
                child: Icon(
                  Icons.visibility_outlined,
                  color: context.appColors.onSurface,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Full-screen hero dialog that previews the commercial register (image or PDF)
/// and provides a delete action when a new file has been picked locally.
class _CommercialRegisterDialog extends StatelessWidget {
  const _CommercialRegisterDialog({
    required this.cr,
    required this.crUrl,
    required this.isPhoto,
    required this.requestStatus,
    required this.crNameController,
  });

  final dynamic cr;
  final String? crUrl;
  final bool isPhoto;
  final dynamic requestStatus;
  final TextEditingController crNameController;

  Widget _buildPreview() {
    if (cr != null) {
      if (isPhoto) {
        return ClipRRect(
          borderRadius: kDefaultRadius,
          child: cr.path == null
              ? Image.memory(cr.bytes!)
              : Image.file(File(cr.path!)),
        );
      }
      return SizedBox(
        height: 400,
        child: cr.path == null
            ? SfPdfViewer.memory(cr.bytes!)
            : SfPdfViewer.file(File(cr.path!)),
      );
    }
    if (crUrl.isNotBlank) {
      if (isPhoto) {
        return ClipRRect(
          borderRadius: kDefaultRadius,
          child: CachedNetworkImage(
            imageUrl: crUrl ?? '',
            placeholder: (_, _) =>
                const Center(child: CircularProgressIndicator()),
            errorWidget: (_, _, _) => const Icon(Icons.error),
          ),
        );
      }
      return SizedBox(height: 400, child: SfPdfViewer.network(crUrl ?? ''));
    }
    return kEmptyWidget;
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: <Widget>[
      Padding(
        padding: EdgeInsets.only(bottom: cr != null ? 80.0 : 0),
        child: _buildPreview(),
      ),

      // ── Delete button ───────────────────────────────────────────────
      if (cr != null)
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Center(
            child: ElevatedButton(
              style: kRedElevatedOutlinedButtonTheme,
              onPressed: () {
                if (requestStatus.isLoading) return;
                Navigator.of(context).pop();
                Future<void>.delayed(kThemeAnimationDuration, () {
                  crNameController.clear();
                  if (context.mounted) {
                    context
                        .read<AccountInformationCubit>()
                        .commercialRegisterChanged(null, false);
                  }
                });
              },
              child: Row(
                spacing: 8,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.delete),
                  Text(LocaleKeys.remove_file.tr()),
                ],
              ),
            ),
          ),
        ),

      // ── Close button ────────────────────────────────────────────────
      Align(
        alignment: AlignmentDirectional.topEnd,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            padding: const EdgeInsets.all(2),
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.appColors.surface,
              border: Border.fromBorderSide(
                BorderSide(color: context.appColors.error, width: 2),
              ),
            ),
            child: Icon(Icons.close, color: context.appColors.error),
          ),
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// City / Neighbourhood pickers
// ─────────────────────────────────────────────────────────────────────────────

/// Displays city and neighbourhood info tiles. When [highlightLocation] is
/// `true` the section pulses with an orange border and background to draw the
/// user's attention (e.g. after a 409 campaign-subscription error).
class _SalonCityNeighborhoodSection extends StatefulWidget {
  const _SalonCityNeighborhoodSection({required this.highlightLocation});

  final bool highlightLocation;

  @override
  State<_SalonCityNeighborhoodSection> createState() =>
      _SalonCityNeighborhoodSectionState();
}

class _SalonCityNeighborhoodSectionState
    extends State<_SalonCityNeighborhoodSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final Animation<double> _pulseOpacity = Tween<double>(
    begin: 0.35,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

  @override
  void initState() {
    super.initState();
    if (widget.highlightLocation) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(_SalonCityNeighborhoodSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.highlightLocation && !oldWidget.highlightLocation) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.highlightLocation) {
      _pulseController
        ..stop()
        ..reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _openSheet(BuildContext context) async {
    final bool? updated = await LocationSelectionSheet.show(context);
    if (updated == true && context.mounted) {
      await context.read<AccountInformationCubit>().init();
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AccountInformationCubit, AccountInformationState>(
        buildWhen: (AccountInformationState p, AccountInformationState c) =>
            p.salon?.placeGeometry != c.salon?.placeGeometry,
        builder: (BuildContext context, AccountInformationState state) {
          final String languageCode = Localizations.localeOf(
            context,
          ).languageCode;
          final PlaceGeometry? pg = state.salon?.placeGeometry;
          final String? cityCode = pg?.cityCode;
          final String? neighborhood = languageCode == 'ar'
              ? pg?.addressAr
              : pg?.address;

          final Widget content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (widget.highlightLocation)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    LocaleKeys.campaign_location_required_message.tr(),
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: kOrangeColor),
                  ),
                ),
              InkWell(
                borderRadius: kDefaultRadius,
                onTap: () => _openSheet(context),
                child: _LocationInfoTile(
                  icon: Icons.location_city_outlined,
                  label: LocaleKeys.campaign_select_city.tr(),
                  value: cityCode,
                ),
              ),
              const Divider(height: 1),
              InkWell(
                borderRadius: kDefaultRadius,
                onTap: () => _openSheet(context),
                child: _LocationInfoTile(
                  icon: Icons.home_outlined,
                  label: LocaleKeys.campaign_select_neighborhood.tr(),
                  value: neighborhood,
                ),
              ),
            ],
          );

          if (!widget.highlightLocation) return content;

          return AnimatedBuilder(
            animation: _pulseOpacity,
            child: content,
            builder: (BuildContext ctx, Widget? child) => Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: kOrangeColor.withOpacity(_pulseOpacity.value),
                  width: 2,
                ),
                borderRadius: kDefaultRadius,
                color: kOrangeColor100,
              ),
              padding: const EdgeInsets.all(10),
              child: child,
            ),
          );
        },
      );
}

class _LocationInfoTile extends StatelessWidget {
  const _LocationInfoTile({
    required this.icon,
    required this.label,
    this.value,
  });

  final IconData icon;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool hasValue = value?.isNotEmpty == true;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: kDarkWhiteColor500),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              hasValue ? value! : label,
              style: textTheme.bodyLarge?.copyWith(
                color: hasValue ? null : kDarkWhiteColor400,
              ),
            ),
          ),
          const Icon(Icons.chevron_right, size: 18, color: kDarkWhiteColor400),
        ],
      ),
    );
  }
}
