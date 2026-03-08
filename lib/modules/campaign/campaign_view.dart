import 'dart:io';
import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cross_file/cross_file.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:nested/nested.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart'
    hide State;
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:salon_template/data/models/reports/campaign_stats.dart';
import 'package:salon_template/data/repositories/campaign_repository.dart';
import 'package:salon_template/data/repositories/report_repository.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/campaign/cubit/campaign_cubit.dart';
import 'package:salon_template/modules/campaign/widgets/campaign_type_card.dart';
import 'package:salon_template/modules/campaign/widgets/gradient_linear_progress.dart';
import 'package:salon_template/modules/campaign/widgets/set_address_flag.dart';
import 'package:salon_template/modules/new_reservation/widgets/service_list_tile.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/feature_control.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/location_selection_sheet.dart';
import 'package:salon_template/widgets/pattern_grid.dart';
import 'package:salon_template/widgets/summary_stats_card.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:url_launcher/url_launcher.dart';

class _PromoHighlightsSelection {
  const _PromoHighlightsSelection({required this.services});

  final List<Service> services;
}

@RoutePage()
class CampaignView extends StatefulWidget {
  const CampaignView({super.key});

  @override
  State<CampaignView> createState() => _CampaignViewState();
}

class _CampaignViewState extends State<CampaignView> {
  final GlobalKey _typeSelectionKey = GlobalKey();
  final EasyRefreshController _easyRefreshController = EasyRefreshController();
  final AppServices appServices = GetIt.I<AppServices>();
  final String currency =
      GetIt.I<UserSettingsCubit>().state.salonSettings?.currency.code ?? '';
  final FeatureControl featureControl = FeatureControl.instance;
  late final bool isManagingCampaignsEnabled = featureControl.isCampaignEnabled;

  @override
  void dispose() {
    _easyRefreshController.dispose();
    super.dispose();
  }

  Future<_PromoHighlightsSelection?> _pickPromoHighlights(
    BuildContext context, {
    required List<Service> initialServices,
  }) async {
    final CampaignCubit cubit = context.read<CampaignCubit>();

    // start loading if we haven't fetched options yet; fire-and-forget so the
    // sheet can open immediately and react to changes via BlocBuilder.
    if (cubit.state.highlightsStatus == RequestStatus.initial) {
      cubit.loadHighlightOptions();
    }

    final TextEditingController searchController = TextEditingController();
    String searchQuery = '';
    final List<Service> selectedServices = List<Service>.from(initialServices);

    final dynamic result = await CustomBottomSheet.show(
      context,
      height: context.mediaQuery.size.height * 0.82,
      title: LocaleKeys.salon_highlight_services.tr(),
      confirmText: LocaleKeys.confirm.tr(),
      onConfirm: (BuildContext sheetContext) {
        sheetContext.appRouter.maybePop(
          _PromoHighlightsSelection(
            services: List<Service>.unmodifiable(selectedServices),
          ),
        );
      },
      widget: (BuildContext sheetContext) => BlocProvider<CampaignCubit>.value(
        value: cubit,
        child: StatefulBuilder(
          builder:
              (
                BuildContext ctx,
                void Function(void Function()) setState,
              ) => BlocBuilder<CampaignCubit, CampaignState>(
                buildWhen: (CampaignState previous, CampaignState current) =>
                    previous.availableServices != current.availableServices ||
                    previous.highlightsStatus != current.highlightsStatus ||
                    previous.highlightsErrorMessage !=
                        current.highlightsErrorMessage,
                builder: (BuildContext _, CampaignState state) {
                  final List<Service> availableServices =
                      state.availableServices ?? const <Service>[];

                  final String normalizedQuery = searchQuery
                      .trim()
                      .toLowerCase();
                  final List<Service> filteredServices = availableServices
                      .where(
                        (Service service) =>
                            normalizedQuery.isEmpty ||
                            service.name.toLowerCase().contains(
                              normalizedQuery,
                            ),
                      )
                      .toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      BorderlessTextField(
                        controller: searchController,
                        labelWidget: Text(
                          LocaleKeys.search_by_service_or_package_name.tr(),
                          style: context.textTheme.bodyLarge?.copyWith(
                            color: kDarkWhiteColor400,
                          ),
                        ),
                        onChanged: (String value) {
                          setState(() {
                            searchQuery = value;
                          });
                        },
                        suffixWidget: searchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  searchController.clear();
                                  setState(() {
                                    searchQuery = '';
                                  });
                                },
                                icon: const Icon(Icons.close),
                              )
                            : const Icon(Icons.search, color: kBlackColor),
                      ),
                      const SizedBox(height: 16),
                      if (state.highlightsStatus.isLoading)
                        const LinearProgressIndicator(),
                      if (state.highlightsErrorMessage != null &&
                          availableServices.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            state.highlightsErrorMessage!,
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: kRedColor,
                            ),
                          ),
                        ),
                      Expanded(
                        child: filteredServices.isEmpty
                            ? Center(
                                child: Text(
                                  LocaleKeys.no_services_found.tr(),
                                  style: context.textTheme.bodyMedium,
                                ),
                              )
                            : ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                itemCount: filteredServices.length,
                                itemBuilder: (BuildContext context, int index) {
                                  final Service service =
                                      filteredServices[index];
                                  final bool isSelected = selectedServices.any(
                                    (Service selected) =>
                                        selected.id == service.id,
                                  );
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: ServiceListTile(
                                      currency: currency,
                                      service: service,
                                      isSelected: isSelected,
                                      shape: isSelected
                                          ? kSelectedCardShapeBorder
                                          : kUnSelectedCardShapeBorder,
                                      onTap: () {
                                        setState(() {
                                          if (isSelected) {
                                            selectedServices.removeWhere(
                                              (Service selected) =>
                                                  selected.id == service.id,
                                            );
                                          } else {
                                            selectedServices.add(service);
                                          }
                                        });
                                      },
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
        ),
      ),
    );

    searchController.dispose();
    return result as _PromoHighlightsSelection?;
  }

  List<CampaignOrganizationBranch> _branchCandidates(
    CampaignState state, {
    required bool showOnlyMissingProfiles,
  }) {
    final String currentSalonId = appServices.salon?.id ?? '';
    return state.organizationBranches.where((CampaignOrganizationBranch entry) {
      if (!showOnlyMissingProfiles) {
        return true;
      }

      return entry.salon.id != currentSalonId && !entry.hasCampaignProfile;
    }).toList();
  }

  Future<void> _handleSubscribeCampaign(
    BuildContext context, {
    required String categoryId,
  }) async {
    final CampaignCubit cubit = context.read<CampaignCubit>();
    final String? err = await cubit.subscribeCampaign(categoryId);

    if (!context.mounted) {
      return;
    }

    if (cubit.state.requiresLocationSetup) {
      // location is required before subscribing; prompt immediately and
      // retry the operation once the user picks a place.
      final LocationSelectionResult? loc = await LocationSelectionSheet.pick(
        context,
        countryCode:
            appServices.salon?.countryCode ??
            appServices.salon?.placeGeometry?.countryCode,
        existingPlaceGeometry: appServices.salon?.placeGeometry,
      );

      if (loc != null && context.mounted) {
        final String? retryErr = await cubit.subscribeCampaign(
          categoryId,
          cityId: loc.city.id,
          districtId: loc.neighborhood.id,
        );
        if (retryErr != null && context.mounted) {
          CustomSnackBar.error(context, message: retryErr);
        }
      }

      cubit.clearRequiresLocationSetup();
      return;
    }

    if (err != null && context.mounted) {
      CustomSnackBar.error(context, message: err);
    }
  }

  Future<void> _subscribeBranchFromSheet(
    BuildContext context, {
    required BuildContext sheetContext,
    required CampaignOrganizationBranch branch,
    required String categoryId,
  }) async {
    if (branch.hasCampaignProfile || branch.salon.id.isBlank) {
      return;
    }

    final CampaignCubit cubit = context.read<CampaignCubit>();
    // first try subscribing without asking for location. if the API indicates
    // that location setup is required (409) we'll show the picker and retry.
    String? err = await cubit.subscribeCampaign(
      categoryId,
      salonID: branch.salon.id,
    );

    if (cubit.state.requiresLocationSetup) {
      // user must pick a place before we can complete the subscription.
      final LocationSelectionResult? location =
          await LocationSelectionSheet.pick(
            context,
            countryCode:
                branch.salon.countryCode ??
                branch.salon.placeGeometry?.countryCode,
            existingPlaceGeometry: branch.salon.placeGeometry,
          );

      if (!context.mounted || location == null) {
        return;
      }

      final String? retryErr = await cubit.subscribeCampaign(
        categoryId,
        salonID: branch.salon.id,
        cityId: location.city.id,
        districtId: location.neighborhood.id,
      );

      // clear flag regardless of success or failure
      cubit.clearRequiresLocationSetup();

      if (!context.mounted) {
        return;
      }

      if (retryErr != null) {
        CustomSnackBar.error(sheetContext, message: retryErr);
      }
      return;
    }

    if (!context.mounted) {
      return;
    }

    if (err != null) {
      // use the sheet context rather than the tile's context, otherwise
      // the snack bar helper may attempt to measure a SliverList and crash
      // (see flutter error about size getter on SliverList).
      CustomSnackBar.error(sheetContext, message: err);
      return;
    }

    // if (sheetContext.mounted) {
    //   sheetContext.appRouter.maybePop();
    // }
  }

  Future<void> _showBranchSubscriptionSheet(
    BuildContext context, {
    required String categoryId,
    required bool showOnlyMissingProfiles,
  }) async {
    final CampaignCubit cubit = context.read<CampaignCubit>();
    if (cubit.state.organizationBranchesStatus == RequestStatus.initial) {
      cubit.loadOrganizationBranchCampaigns();
    }

    // determine height based on how many branches we already have; even if
    // the list will update later this gives a reasonable default that keeps
    // small lists from filling the screen.
    const double baseHeight = 200; // header and padding
    const double itemHeight = 80; // approximate per-branch row
    final int count = cubit.state.organizationBranches.length;
    final double maxHeight = context.mediaQuery.size.height * 0.72;
    final double computedHeight = math.min(
      maxHeight,
      baseHeight + count * itemHeight,
    );

    await CustomBottomSheet.show(
      context,
      height: computedHeight,
      title: LocaleKeys.campaign_campaign_participating_branches.tr(),
      widget: (BuildContext sheetContext) => BlocProvider<CampaignCubit>.value(
        value: cubit,
        child: BlocBuilder<CampaignCubit, CampaignState>(
          buildWhen: (CampaignState previous, CampaignState current) =>
              previous.organizationBranches != current.organizationBranches ||
              previous.organizationBranchesStatus !=
                  current.organizationBranchesStatus ||
              previous.organizationBranchesErrorMessage !=
                  current.organizationBranchesErrorMessage ||
              previous.subscribingSalonId != current.subscribingSalonId ||
              previous.status != current.status,
          builder: (BuildContext context, CampaignState state) {
            final TextTheme textTheme = context.textTheme;
            final List<CampaignOrganizationBranch> branches = _branchCandidates(
              state,
              showOnlyMissingProfiles: false,
            );

            if (state.organizationBranchesStatus.isLoading &&
                branches.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.organizationBranchesStatus.isFailure &&
                branches.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        state.organizationBranchesErrorMessage ??
                            LocaleKeys.error_happened.tr(),
                        style: textTheme.bodyMedium?.copyWith(color: kRedColor),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: cubit.loadOrganizationBranchCampaigns,
                        child: Text(LocaleKeys.retry.tr()),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (branches.isEmpty) {
              return Center(
                child: Text(
                  LocaleKeys.no_other_branches.tr(),
                  style: textTheme.bodyMedium,
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    LocaleKeys.campaign_campaign_unsubscribe_instruction.tr(),
                    style: textTheme.bodyMedium,
                  ),
                ),
                if (state.organizationBranchesErrorMessage.isNotBlank)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      state.organizationBranchesErrorMessage!,
                      style: textTheme.bodyMedium?.copyWith(
                        color: kOrangeColor,
                      ),
                    ),
                  ),
                Expanded(
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    itemCount: branches.length,
                    separatorBuilder: (_, __) => kGap14,
                    itemBuilder: (BuildContext context, int index) {
                      final CampaignOrganizationBranch branch = branches[index];
                      final bool isLoading =
                          state.status.isLoading &&
                          state.subscribingSalonId == branch.salon.id;
                      final bool isDisabled =
                          branch.hasCampaignProfile || isLoading;
                      final String branchAddress =
                          branch.salon.placeGeometry?.addressAr
                                  ?.trim()
                                  .isNotEmpty ==
                              true
                          ? branch.salon.placeGeometry!.addressAr!.trim()
                          : branch.salon.placeGeometry?.address?.trim() ?? '';

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: kDefaultRadius,
                          onTap: isDisabled
                              ? null
                              : () async {
                                  await _subscribeBranchFromSheet(
                                    context,
                                    sheetContext: sheetContext,
                                    branch: branch,
                                    categoryId: categoryId,
                                  );
                                },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: kDefaultRadius,
                              border: Border.all(
                                color: kBlackColor700.withValues(alpha: 0.2),
                              ),
                              color: kWhiteColor,
                            ),
                            child: Row(
                              spacing: 12,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: kLighterGrayColor,
                                  backgroundImage:
                                      branch.salon.imagePath.isNotBlank
                                      ? CachedNetworkImageProvider(
                                          branch.salon.imagePath!,
                                        )
                                      : null,
                                  child: branch.salon.imagePath.isBlank
                                      ? const Icon(
                                          Icons.storefront,
                                          color: kBlackColor,
                                        )
                                      : null,
                                ),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        branch.salon.name,
                                        style: textTheme.titleMedium,
                                      ),
                                      if (branchAddress.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 4,
                                          ),
                                          child: Text(
                                            branchAddress,
                                            style: textTheme.bodyMedium
                                                ?.copyWith(
                                                  color: kDarkWhiteColor500,
                                                ),
                                          ),
                                        ),
                                      const SizedBox(height: 8),

                                      if (branch.fetchStatus.isFailure &&
                                          branch.errorMessage.isNotBlank)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 8,
                                          ),
                                          child: Text(
                                            branch.errorMessage!,
                                            style: textTheme.bodySmall
                                                ?.copyWith(color: kRedColor),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),

                                isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : branch.hasLocationSelection
                                    ? Icon(
                                        branch.hasCampaignProfile
                                            ? Icons.check_circle
                                            : Icons.chevron_right,
                                        color: branch.hasCampaignProfile
                                            ? kPrimaryColor
                                            : kBlackColor,
                                      )
                                    : const SetAddressFlag(),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _onCancel(BuildContext context) async {
    final TextTheme textTheme = context.textTheme;

    CustomBottomSheet.show(
      context,
      height: 400,
      title: LocaleKeys.campaign_cancel.tr(),
      widget: (BuildContext sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          // Warning image.
          const Spacer(),
          const Center(
            child: Icon(Icons.error_outline, size: 80, color: kOrangeColor),
          ),
          const Spacer(),

          // Title
          Text(
            LocaleKeys.campaign_are_you_sure_to_cancel.tr(),
            maxLines: 3,
            style: textTheme.headlineSmall?.copyWith(
              color: kBlackColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),

          // Note
          Text(
            LocaleKeys.campaign_cancel_sub_note.tr(),
            style: textTheme.titleMedium?.copyWith(color: kDarkWhiteColor400),
            textAlign: TextAlign.start,
          ),
          const Spacer(),

          BlocProvider<CampaignCubit>.value(
            value: context.read<CampaignCubit>(),
            child: BlocBuilder<CampaignCubit, CampaignState>(
              builder: (BuildContext context, CampaignState state) => Row(
                children: <Widget>[
                  // Confirm button
                  Expanded(
                    child: IndicatorButton(
                      text: LocaleKeys.confirm.tr(),
                      onLoadingText: LocaleKeys.confirming.tr(),
                      isLoading: state.cancelStatus.isLoading,
                      onPressed: () async {
                        if (state.cancelStatus.isLoading) {
                          return;
                        }
                        final Either<ApiException, CampaignProfile> result =
                            await context
                                .read<CampaignCubit>()
                                .cancelCampaign();
                        result.fold(
                          (ApiException e) {
                            CustomSnackBar.error(
                              context,
                              message: e.toString(),
                            );
                          },
                          (CampaignProfile _) {
                            CustomSnackBar.successful(
                              context,
                              message: LocaleKeys
                                  .campaign_cancelled_successfully
                                  .tr(),
                            );
                            sheetContext.appRouter.maybePop();
                          },
                        );
                      },
                    ),
                  ),
                  kHorizontalSpace,

                  // Cancel button
                  Expanded(
                    child: ElevatedButton(
                      style: kElevatedOutlinedButtonTheme,
                      child: Text(
                        LocaleKeys.cancel.tr(),
                        textAlign: TextAlign.center,
                        style: kElevatedOutlinedButtonTheme.textStyle
                            ?.resolve(WidgetState.values.toSet())
                            ?.copyWith(color: kBlackColor),
                      ),
                      onPressed: () => sheetContext.appRouter.maybePop(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onRequestPromoVideo(BuildContext context) async {
    final CampaignCubit cubit = context.read<CampaignCubit>();
    final TextEditingController controller = TextEditingController();
    List<Service> selectedServices = <Service>[];

    // start loading in background if we haven't fetched options yet; the
    // sheet will react via BlocBuilder so we don't need to await here.
    if (cubit.state.highlightsStatus == RequestStatus.initial) {
      cubit.loadHighlightOptions();
    }

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    await CustomBottomSheet.show(
      context,
      height: 600,
      title: LocaleKeys.campaign_request_promo_video.tr(),
      widget: (BuildContext sheetContext) => BlocProvider<CampaignCubit>.value(
        value: cubit,
        child: StatefulBuilder(
          builder:
              (
                BuildContext ctx,
                void Function(void Function()) setState,
              ) => BlocBuilder<CampaignCubit, CampaignState>(
                buildWhen: (CampaignState previous, CampaignState current) =>
                    previous.submitMediaRequestStatus !=
                        current.submitMediaRequestStatus ||
                    previous.availableServices != current.availableServices ||
                    previous.availableServicesPackages !=
                        current.availableServicesPackages ||
                    previous.highlightsStatus != current.highlightsStatus ||
                    previous.highlightsErrorMessage !=
                        current.highlightsErrorMessage,
                builder: (BuildContext context, CampaignState state) {
                  final List<Service> availableServices =
                      state.availableServices ?? const <Service>[];
                  // packages no longer relevant for highlights
                  final bool canPickHighlights = availableServices.isNotEmpty;

                  return Form(
                    key: formKey,
                    child: Column(
                      children: <Widget>[
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Column(
                              spacing: 16,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: 12,
                                  children: <Widget>[
                                    Text(
                                      LocaleKeys.salon_highlight_services.tr(),
                                      style: context.textTheme.bodyLarge
                                          ?.copyWith(color: kBlackColor900),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed:
                                          state.highlightsStatus.isLoading
                                          ? null
                                          : !canPickHighlights
                                          ? () {
                                              CustomSnackBar.warning(
                                                context,
                                                message: LocaleKeys
                                                    .no_services_found
                                                    .tr(),
                                              );
                                            }
                                          : () async {
                                              final _PromoHighlightsSelection?
                                              selection =
                                                  await _pickPromoHighlights(
                                                    context,
                                                    initialServices:
                                                        selectedServices,
                                                  );
                                              if (selection == null) {
                                                return;
                                              }
                                              setState(() {
                                                selectedServices =
                                                    selection.services;
                                                // packages remain unchanged since sheet no longer returns them
                                              });
                                            },
                                      icon: const Icon(
                                        Icons
                                            .playlist_add_check_circle_outlined,
                                      ),
                                      label: Text(
                                        selectedServices.isEmpty
                                            ? LocaleKeys
                                                  .select_service_and_package
                                                  .tr()
                                            : LocaleKeys.edit.tr(),
                                      ),
                                    ),
                                    if (state.highlightsErrorMessage != null &&
                                        !canPickHighlights)
                                      Text(
                                        state.highlightsErrorMessage!,
                                        style: context.textTheme.bodyMedium
                                            ?.copyWith(color: kRedColor),
                                      ),
                                    if (state.highlightsStatus.isLoading)
                                      const LinearProgressIndicator(),
                                    if (selectedServices.isNotEmpty)
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: <Widget>[
                                          ...selectedServices.map(
                                            (Service service) => Chip(
                                              avatar: const Icon(
                                                Icons.content_cut_rounded,
                                                size: 16,
                                              ),
                                              label: Text(service.name),
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),

                                BorderlessTextField(
                                  controller: controller,
                                  minLines: 3,
                                  maxLines: 5,
                                  textInputAction: TextInputAction.newline,
                                  labelWidget: Text(
                                    LocaleKeys.salon_short_description_hint
                                        .tr(),
                                    style: context.textTheme.bodyLarge
                                        ?.copyWith(color: kDarkWhiteColor400),
                                  ),
                                  validator: (String? value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return LocaleKeys.you_must_enter_a_note
                                          .tr();
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        IndicatorButton(
                          text: LocaleKeys.campaign_request_promo_video.tr(),
                          onLoadingText: LocaleKeys.campaign_request_promo_video
                              .tr(),
                          isLoading: state.submitMediaRequestStatus.isLoading,
                          onPressed: () async {
                            if (state.submitMediaRequestStatus.isLoading) {
                              return;
                            }
                            if (selectedServices.isEmpty) {
                              CustomSnackBar.warning(
                                context,
                                message: LocaleKeys
                                    .campaign_you_must_select_at_least_one_service
                                    .tr(),
                              );
                              return;
                            }
                            if (!(formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            final String note = controller.text.trim();
                            final String? err = await context
                                .read<CampaignCubit>()
                                .submitMediaRequest(
                                  note,
                                  services: selectedServices,
                                );

                            if (!context.mounted) {
                              return;
                            }
                            if (err != null) {
                              CustomSnackBar.error(context, message: err);
                            } else {
                              CustomSnackBar.successful(
                                context,
                                message: LocaleKeys
                                    .campaign_request_submitted_success
                                    .tr(),
                              );
                              sheetContext.appRouter.maybePop();
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
        ),
      ),
    ).then((dynamic value) {
      try {
        Future.delayed(const Duration(seconds: 2), () {
          controller.dispose();
        });
      } catch (e) {}
    });
  }

  Future<void> _onChangeType(BuildContext context) async {
    final CampaignCubit cubit = context.read<CampaignCubit>();
    final CampaignProfile? profile = cubit.state.profile;
    String? currentCatId =
        cubit.state.selectedCategoryId ?? profile?.selectedCategory?.id;

    final List<CampaignCategory> categories =
        cubit.state.availableCampaigns?.first.categories ??
        <CampaignCategory>[];

    final dynamic result = await CustomBottomSheet.show(
      context,
      height: 600,
      title: LocaleKeys.campaign_packages.tr(),
      confirmText: LocaleKeys.campaign_subscribe.tr(),
      onConfirm: (BuildContext context) {
        if (currentCatId == null) {
          CustomSnackBar.warning(
            context,
            message: LocaleKeys.campaign_you_must_select_a_package.tr(),
          );
        } else if (currentCatId == profile?.selectedCategory?.id) {
          CustomSnackBar.warning(
            context,
            message: LocaleKeys
                .campaign_you_have_already_subscribed_to_this_package
                .tr(),
          );
        } else {
          context.appRouter.maybePop(currentCatId);
        }
      },
      widget: (BuildContext sheetContext) => StatefulBuilder(
        builder:
            (BuildContext context, void Function(void Function()) setState) =>
                SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    spacing: 12,
                    mainAxisSize: MainAxisSize.min,
                    children: categories
                        .map(
                          (CampaignCategory cat) => InkWell(
                            onTap: () {
                              setState(() => currentCatId = cat.id);
                            },
                            child: CampaignTypeCard(
                              isSmall: false,
                              // convert percent to type for styling
                              type: cat.type,
                              currency: currency,
                              isSelected: cat.id == currentCatId,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
      ),
    );
    final String? choiceCat = result as String?;

    if (choiceCat != null && choiceCat != profile?.selectedCategory?.id) {
      final String? err = await cubit.changeCampaignCategory(choiceCat);
      if (err == null) {
        CustomSnackBar.successful(
          context,
          message: LocaleKeys.campaign_change.tr(),
        );
      } else {
        CustomSnackBar.error(context, message: err);
      }
    }
  }

  Widget _buildProgressBar(
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) => Column(
    children: <Widget>[
      // Campaign remaining time
      BlocBuilder<CampaignCubit, CampaignState>(
        buildWhen: (CampaignState previous, CampaignState current) =>
            previous.availableCampaigns != current.availableCampaigns ||
            previous.remainingTime != current.remainingTime,
        builder: (BuildContext context, CampaignState state) {
          final AvailableCampaign? avail =
              state.availableCampaigns?.isNotEmpty == true
              ? state.availableCampaigns!.first
              : null;
          if (avail == null) {
            return kEmptyWidget;
          }

          // compute durations preferring availableCampaigns if timestamps exist
          Duration totalDur = Duration.zero;
          Duration remaining = Duration.zero;
          if (avail.startsAt != null && avail.endsAt != null) {
            final DateTime now = DateTime.now();
            totalDur = avail.endsAt!.difference(avail.startsAt!);
            remaining = avail.endsAt!.difference(now);
            if (remaining.isNegative) remaining = Duration.zero;
          }

          String formatDuration(Duration d) {
            final int days = d.inDays;
            final int hours = d.inHours.remainder(24);
            final int minutes = d.inMinutes.remainder(60);

            if (days > 0) {
              final String andWord = LocaleKeys.campaign_and.tr();
              return '$hours ${LocaleKeys.campaign_campaign_hours.tr()} $andWord $days ${LocaleKeys.campaign_campaign_days.tr()}';
            } else if (hours > 0) {
              // include minutes when hours are present
              final String andWord = LocaleKeys.campaign_and.tr();
              return '$minutes ${LocaleKeys.campaign_campaign_minutes.tr()} $andWord $hours ${LocaleKeys.campaign_campaign_hours.tr()}';
            } else {
              return '$minutes ${LocaleKeys.campaign_campaign_minutes.tr()}';
            }
          }

          final double progress = totalDur.inSeconds > 0
              ? 1 - remaining.inSeconds / totalDur.inSeconds
              : 0.0;

          final String formattedDuration = formatDuration(remaining);

          return Column(
            spacing: 6,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                spacing: 16,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    LocaleKeys.campaign_duration.tr(),
                    style: const TextStyle(fontSize: 25),
                  ),

                  Flexible(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: RichText(
                        softWrap: true,
                        text: TextSpan(
                          children: <TextSpan>[
                            TextSpan(
                              text: '${LocaleKeys.campaign_time_left.tr()} ',
                              style: textTheme.bodyLarge?.copyWith(
                                color: kDarkWhiteColor400,
                              ),
                            ),
                            TextSpan(
                              text: formattedDuration,
                              style: textTheme.bodyLarge?.copyWith(
                                color: colorScheme.tertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Progress bar
              GradientLinearProgress(progress: progress),
            ],
          );
        },
      ),
      kGap20,
    ],
  );

  List<Widget> _buildLoadingSkeleton() => <Widget>[
    Skeletonizer(
      enabled: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Banner placeholder
          ClipRRect(
            borderRadius: kDefaultRadius,
            child: Container(
              width: double.infinity,
              height: 140,
              color: Colors.white,
            ),
          ),
          kGap10,

          // Description text placeholders
          Container(width: double.infinity, height: 16, color: Colors.white),
          kGap5,

          Container(width: 200, height: 16, color: Colors.white),
          kGap20,

          // Progress duration title
          Container(width: 120, height: 22, color: Colors.white),
          kGap8,

          // Progress bar
          Container(
            width: double.infinity,
            height: 12,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          kGap20,

          // "Choose discount type" title
          Container(width: 160, height: 22, color: Colors.white),
          kGap10,

          // Campaign card placeholders: 25 and 50 side by side
          CampaignTypeCard(
            isSmall: false,
            type: CampaignType.premium,
            currency: currency,
            isSelected: false,
          ),
          const Gap(12),

          Row(
            spacing: 12,
            children: <Widget>[
              Flexible(
                child: CampaignTypeCard(
                  isSmall: true,
                  type: CampaignType.basic,
                  currency: currency,
                  isSelected: false,
                ),
              ),
              Flexible(
                child: CampaignTypeCard(
                  isSmall: true,
                  type: CampaignType.standard,
                  currency: currency,
                  isSelected: false,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final ColorScheme colorScheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;

    // compute radii for selected card and change button
    final BorderRadius cardRadius = context.isRtl
        ? const BorderRadius.only(
            topLeft: Radius.circular(0),
            bottomLeft: Radius.circular(0),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
          )
        : const BorderRadius.only(
            topLeft: Radius.circular(16),
            bottomLeft: Radius.circular(16),
            topRight: Radius.circular(0),
            bottomRight: Radius.circular(0),
          );
    final BorderRadius buttonRadius = context.isRtl
        ? const BorderRadius.only(
            topLeft: Radius.circular(16),
            bottomLeft: Radius.circular(16),
            topRight: Radius.circular(0),
            bottomRight: Radius.circular(0),
          )
        : const BorderRadius.only(
            topLeft: Radius.circular(0),
            bottomLeft: Radius.circular(0),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
          );

    return MultiBlocProvider(
      providers: <SingleChildWidget>[
        BlocProvider<CampaignCubit>(
          create: (_) {
            final CampaignRepository repo = CampaignRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              salonId: appServices.salon?.id ?? '',
              userId: appServices.user?.id ?? '',
            );
            final ReportRepository statsRepo = ReportRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              salonId: appServices.salon?.id ?? '',
              userId: appServices.user?.id ?? '',
            );
            final ServicesRepository servicesRepo = ServicesRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              salonId: appServices.salon?.id ?? '',
              userId: appServices.user?.id ?? '',
            );
            final SalonRepository salonRepo = SalonRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              salonId: appServices.salon?.id ?? '',
              userId: appServices.user?.id ?? '',
            );
            return CampaignCubit(
              repo,
              statsRepo,
              servicesRepo,
              salonRepo,
              GetIt.I<UserSettingsCubit>(),
            )..reloadModule();
          },
        ),
        BlocProvider<UserSettingsCubit>.value(
          value: GetIt.I<UserSettingsCubit>(),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(LocaleKeys.campaign_eid_title.tr())),
        body: BlocBuilder<CampaignCubit, CampaignState>(
          buildWhen: (CampaignState previous, CampaignState current) =>
              previous.status != current.status ||
              previous.profile != current.profile,
          builder: (BuildContext context, CampaignState state) {
            // profile should be non-null when status is success
            final CampaignProfile? profile = state.profile;
            final bool hasProfile = profile != null && profile.enabled;

            // list of other branches missing campaign profile; reused later
            final List<CampaignOrganizationBranch> otherBranchesWithoutProfile =
                _branchCandidates(state, showOnlyMissingProfiles: true);

            final bool isInitialLoading =
                state.status.isLoading &&
                profile == null &&
                state.availableCampaigns == null;

            return Column(
              children: <Widget>[
                Expanded(
                  child: EasyRefresh.builder(
                    controller: _easyRefreshController,
                    resetAfterRefresh: true,
                    callRefreshOverOffset: 40,
                    onRefresh: () async {
                      final CampaignCubit cubit = context.read<CampaignCubit>();
                      cubit.reloadModule();
                      // final List<String?> errors =
                      //       await Future.wait(<Future<String?>>[
                      //       ]);
                      // for (final String? err in errors) {
                      //   if (err != null) {
                      //     CustomSnackBar.error(context, message: err);
                      //   }
                      // }
                      return IndicatorResult.success;
                    },
                    header: ClassicHeader(
                      position: IndicatorPosition.locator,
                      showMessage: false,
                      safeArea: true,
                      clamping: false,
                      spacing: 0,
                      triggerOffset: 40,
                      textBuilder:
                          (
                            BuildContext context,
                            IndicatorState state,
                            String text,
                          ) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              text,
                              style: textTheme.titleMedium?.copyWith(
                                color: kDarkWhiteColor500,
                              ),
                            ),
                          ),
                      dragText: LocaleKeys.pull_to_refresh.tr(),
                      armedText: LocaleKeys.drop_to_refresh.tr(),
                      readyText: LocaleKeys.refreshing.tr(),
                      processingText: LocaleKeys.refreshing.tr(),
                      processedText: LocaleKeys.refreshed_successfully.tr(),
                      failedText: LocaleKeys.failed_refreshed.tr(),
                    ),
                    childBuilder: (BuildContext context, ScrollPhysics physics) => CustomScrollView(
                      physics: physics,
                      slivers: <Widget>[
                        const SliverGap(10),
                        const HeaderLocator.sliver(),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 32, 16, 30),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: isInitialLoading
                                  ? _buildLoadingSkeleton()
                                  : hasProfile
                                  ? <Widget>[
                                      // Text(
                                      //   '${LocaleKeys.campaign_eid_subtitle.tr()} 🎉',
                                      //   style: context.textTheme.titleMedium,
                                      // ),
                                      // Text(
                                      //   LocaleKeys.campaign_eid_description.tr(),
                                      //   style: context.textTheme.bodyLarge,
                                      // ),
                                      // kGap20,
                                      // Campaign image
                                      ClipRRect(
                                        borderRadius: kDefaultRadius,
                                        child: Image.asset(
                                          AppStrings.eidEnabledCampaignBanner,
                                          width: double.infinity,
                                          height: 140,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      kGap10,

                                      _buildProgressBar(textTheme, colorScheme),

                                      // Campaign salons
                                      PatternGrid(
                                        children: <Widget>[
                                          PatternGridTile(
                                            border: Border.all(
                                              color: colorScheme.tertiary,
                                            ),
                                            iconWidget: Center(
                                              child: SvgPicture.asset(
                                                AppStrings.mapBeautySalonIcon,
                                                width: 18,
                                                height: 18,
                                              ),
                                            ),
                                            title: LocaleKeys
                                                .campaign_eid_page_description
                                                .tr(),
                                            onTap: () {
                                              try {
                                                final String?
                                                salonsEidCampaignUrl =
                                                    featureControl
                                                        .salonsEidCampaignUrl;
                                                if (salonsEidCampaignUrl !=
                                                    null) {
                                                  launchUrl(
                                                    Uri.parse(
                                                      salonsEidCampaignUrl,
                                                    ),
                                                    mode: LaunchMode
                                                        .externalApplication,
                                                  );
                                                }
                                              } catch (e) {
                                                logger.e(
                                                  'Error launching salons Eid campaign URL',
                                                  error: e,
                                                );
                                                Sentry.captureException(
                                                  'Error launching salons Eid campaign URL\n$e',
                                                );
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                      kGap20,

                                      // show selected campaign type and allow changing it
                                      Text(
                                        LocaleKeys
                                            .campaign_discount_type_participating
                                            .tr(),
                                        style: const TextStyle(fontSize: 25),
                                      ),
                                      kGap10,

                                      IntrinsicHeight(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: <Widget>[
                                            Expanded(
                                              child: CampaignTypeCard(
                                                type: profile.type,
                                                currency: currency,
                                                isSmall: false,
                                                borderRadius: cardRadius,
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () =>
                                                  _onChangeType(context),
                                              child: Container(
                                                height: double.infinity,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                    ),
                                                constraints:
                                                    const BoxConstraints(
                                                      minWidth: 100,
                                                    ),
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: colorScheme.tertiary,
                                                    width: 1,
                                                  ),
                                                  borderRadius: buttonRadius,
                                                ),
                                                child: Column(
                                                  spacing: 8,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: <Widget>[
                                                    SvgPicture.asset(
                                                      AppStrings.rearrangeIcon,
                                                      width: 22,
                                                      height: 22,
                                                    ),

                                                    Text(
                                                      LocaleKeys
                                                          .campaign_change_discount_type
                                                          .tr(),
                                                      style:
                                                          textTheme.bodyLarge,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      kGap20,

                                      // branch address selector moved here from bottom actions
                                      if (otherBranchesWithoutProfile
                                          .isNotEmpty)
                                        Stack(
                                          clipBehavior: Clip.none,
                                          children: <Widget>[
                                            OutlinedButton(
                                              style:
                                                  kElevatedOutlinedButtonTheme,
                                              onPressed: () async {
                                                await _showBranchSubscriptionSheet(
                                                  context,
                                                  categoryId:
                                                      state
                                                          .selectedCategoryId ??
                                                      '',
                                                  showOnlyMissingProfiles: true,
                                                );
                                              },
                                              child: Row(
                                                spacing: 6,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: <Widget>[
                                                  const Icon(Icons.storefront),
                                                  Text(
                                                    LocaleKeys
                                                        .campaign_campaign_participating_branches
                                                        .tr(),
                                                    softWrap: true,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Positioned(
                                              // alignment: AlignmentDirectional
                                              //     .centerEnd,
                                              top: -8,
                                              right: -8,
                                              child: SetAddressFlag(),
                                            ),
                                          ],
                                        ),

                                      kGap20,

                                      // Campaign media / promotional URL
                                      BlocBuilder<CampaignCubit, CampaignState>(
                                        buildWhen:
                                            (
                                              CampaignState prev,
                                              CampaignState curr,
                                            ) =>
                                                prev.mediaRequest !=
                                                    curr.mediaRequest ||
                                                prev.mediaRequestStatus !=
                                                    curr.mediaRequestStatus ||
                                                prev.thumbnail !=
                                                    curr.thumbnail ||
                                                prev.thumbnailStatus !=
                                                    curr.thumbnailStatus,
                                        builder: (BuildContext context, CampaignState state) {
                                          final CampaignMediaRequest?
                                          mediaRequest = state.mediaRequest;
                                          final String? mediaUrl =
                                              mediaRequest?.mediaUrl;
                                          final bool isAbleToRequest =
                                              mediaRequest == null ||
                                              mediaRequest.status == null ||
                                              mediaRequest.status ==
                                                  CampaignMediaRequestStatus
                                                      .unknown;

                                          logger.i(
                                            'Media request status: ${mediaRequest}, media URL: $mediaUrl',
                                          );

                                          return mediaUrl.isBlank
                                              ? InkWell(
                                                  onTap: isAbleToRequest
                                                      ? () => PremiumHelper.wrapMethodWithPremium(
                                                          context: context,
                                                          () =>
                                                              _onRequestPromoVideo(
                                                                context,
                                                              ),
                                                        )
                                                      : null,
                                                  child: Card(
                                                    margin: EdgeInsets.zero,
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            16,
                                                          ),
                                                      child: Row(
                                                        spacing: 16,
                                                        children: <Widget>[
                                                          SvgPicture.asset(
                                                            AppStrings
                                                                .tiktokLogoIcon,
                                                            width: 34,
                                                            height: 34,
                                                          ),

                                                          // Title
                                                          Expanded(
                                                            child: Text(
                                                              LocaleKeys
                                                                  .campaign_your_promo_clip
                                                                  .tr(),
                                                              style: textTheme
                                                                  .bodyLarge,
                                                              softWrap: true,
                                                            ),
                                                          ),

                                                          Text(
                                                            isAbleToRequest
                                                                ? LocaleKeys
                                                                      .campaign_create_request
                                                                      .tr()
                                                                : LocaleKeys
                                                                      .campaign_request_pending
                                                                      .tr(),
                                                            style: textTheme
                                                                .bodyLarge
                                                                ?.copyWith(
                                                                  color: colorScheme
                                                                      .tertiary,
                                                                ),
                                                            softWrap: true,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              : InkWell(
                                                  onTap: () async {
                                                    try {
                                                      await launchUrl(
                                                        Uri.parse(
                                                          mediaUrl ?? '',
                                                        ),
                                                        mode: LaunchMode
                                                            .externalApplication,
                                                      );
                                                    } catch (_) {}
                                                  },
                                                  child: Card(
                                                    margin: EdgeInsets.zero,
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            16,
                                                          ),
                                                      child: Row(
                                                        spacing: 16,
                                                        children: <Widget>[
                                                          BlocSelector<
                                                            CampaignCubit,
                                                            CampaignState,
                                                            XFile?
                                                          >(
                                                            selector:
                                                                (
                                                                  CampaignState
                                                                  s,
                                                                ) =>
                                                                    s.thumbnail,
                                                            builder:
                                                                (
                                                                  BuildContext
                                                                  ctx,
                                                                  XFile?
                                                                  thumbFile,
                                                                ) {
                                                                  if (thumbFile !=
                                                                      null) {
                                                                    final String
                                                                    p = thumbFile
                                                                        .path;
                                                                    Widget
                                                                    imageWidget;
                                                                    if (p.startsWith(
                                                                      'http',
                                                                    )) {
                                                                      imageWidget = CachedNetworkImage(
                                                                        imageUrl:
                                                                            p,
                                                                        width:
                                                                            64,
                                                                        height:
                                                                            64,
                                                                        fit: BoxFit
                                                                            .cover,
                                                                        placeholder:
                                                                            (
                                                                              BuildContext
                                                                              context,
                                                                              String
                                                                              url,
                                                                            ) => const SizedBox(
                                                                              width: 64,
                                                                              height: 64,
                                                                              child: Center(
                                                                                child: CircularProgressIndicator(
                                                                                  strokeWidth: 2,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                        errorWidget:
                                                                            (
                                                                              BuildContext
                                                                              context,
                                                                              String
                                                                              url,
                                                                              Object
                                                                              error,
                                                                            ) => const Icon(
                                                                              Icons.error,
                                                                              size: 64,
                                                                            ),
                                                                      );
                                                                    } else {
                                                                      imageWidget = Image.file(
                                                                        File(p),
                                                                        width:
                                                                            64,
                                                                        height:
                                                                            64,
                                                                        fit: BoxFit
                                                                            .cover,
                                                                      );
                                                                    }
                                                                    return Stack(
                                                                      children: <Widget>[
                                                                        Opacity(
                                                                          opacity:
                                                                              0.8,
                                                                          child: ClipRRect(
                                                                            borderRadius:
                                                                                kDefaultRadius,
                                                                            child:
                                                                                imageWidget,
                                                                          ),
                                                                        ),
                                                                        Positioned.fill(
                                                                          child: Align(
                                                                            alignment:
                                                                                Alignment.center,
                                                                            child: SvgPicture.asset(
                                                                              AppStrings.tiktokLogoIcon,
                                                                              width: 24,
                                                                              height: 24,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    );
                                                                  }
                                                                  // show skeleton while loading or on failure
                                                                  return const Skeletonizer(
                                                                    enabled:
                                                                        true,
                                                                    child: Skeleton.shade(
                                                                      child: SizedBox(
                                                                        width:
                                                                            64,
                                                                        height:
                                                                            64,
                                                                      ),
                                                                    ),
                                                                  );
                                                                },
                                                          ),

                                                          // Title
                                                          Expanded(
                                                            child: Column(
                                                              spacing: 2,
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: <Widget>[
                                                                Text(
                                                                  '${LocaleKeys.campaign_promo_video.tr()} 🎉',
                                                                  style: textTheme
                                                                      .bodyLarge
                                                                      ?.copyWith(
                                                                        fontWeight:
                                                                            FontWeight.bold,
                                                                      ),
                                                                  softWrap:
                                                                      true,
                                                                ),
                                                                Text(
                                                                  LocaleKeys
                                                                      .campaign_watch_on_tiktok
                                                                      .tr(),
                                                                  style: textTheme
                                                                      .bodyMedium,
                                                                  softWrap:
                                                                      true,
                                                                ),
                                                              ],
                                                            ),
                                                          ),

                                                          // Icon
                                                          Container(
                                                            padding:
                                                                const EdgeInsets.all(
                                                                  2,
                                                                ),
                                                            transform:
                                                                Matrix4.rotationZ(
                                                                  (context.isRtl
                                                                          ? 1
                                                                          : -1) *
                                                                      math.pi /
                                                                      4,
                                                                ),
                                                            transformAlignment:
                                                                Alignment
                                                                    .center,
                                                            decoration: BoxDecoration(
                                                              border: Border.all(
                                                                color: colorScheme
                                                                    .tertiary,
                                                                width: 2,
                                                              ),
                                                              shape: BoxShape
                                                                  .circle,
                                                            ),
                                                            child: Icon(
                                                              Icons
                                                                  .arrow_forward,
                                                              size: 18,
                                                              color: colorScheme
                                                                  .tertiary,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                );
                                        },
                                      ),
                                      kGap20,

                                      // Campaign statistics
                                      BlocBuilder<CampaignCubit, CampaignState>(
                                        buildWhen:
                                            (
                                              CampaignState previous,
                                              CampaignState current,
                                            ) =>
                                                previous.statsStatus !=
                                                    current.statsStatus ||
                                                previous.stats != current.stats,
                                        builder: (BuildContext context, CampaignState state) {
                                          final CampaignStats? stats =
                                              state.stats;

                                          if (state.statsStatus.isLoading &&
                                              stats == null) {
                                            return Skeletonizer(
                                              enabled: true,
                                              child: Column(
                                                spacing: 10,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  Container(
                                                    width: 120,
                                                    height: 22,
                                                    color: Colors.white,
                                                  ),
                                                  const SummaryStatsCard(
                                                    children: <SummaryStatTile>[
                                                      SummaryStatTile(
                                                        iconWidget: SizedBox(
                                                          width: 18,
                                                          height: 18,
                                                        ),
                                                        value: '00000',
                                                        label: '...',
                                                      ),
                                                      SummaryStatTile(
                                                        iconWidget: SizedBox(
                                                          width: 18,
                                                          height: 18,
                                                        ),
                                                        value: '00000',
                                                        label: '...',
                                                      ),
                                                      SummaryStatTile(
                                                        iconWidget: SizedBox(
                                                          width: 18,
                                                          height: 18,
                                                        ),
                                                        value: '00000',
                                                        label: '...',
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            );
                                          }

                                          return stats == null
                                              ? kEmptyWidget
                                              : Column(
                                                  spacing: 10,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: <Widget>[
                                                    Text(
                                                      LocaleKeys.statistics
                                                          .tr(),
                                                      style: const TextStyle(
                                                        fontSize: 25,
                                                      ),
                                                    ),
                                                    SummaryStatsCard(
                                                      moreButton: TextButton(
                                                        onPressed: () => context
                                                            .appRouter
                                                            .navigate(
                                                              const ReportsRoute(),
                                                            ),
                                                        style: TextButton.styleFrom(
                                                          padding:
                                                              EdgeInsets.zero,
                                                          minimumSize:
                                                              const Size(0, 60),
                                                          tapTargetSize:
                                                              MaterialTapTargetSize
                                                                  .shrinkWrap,
                                                          foregroundColor:
                                                              colorScheme
                                                                  .onSurface,
                                                        ),
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: <Widget>[
                                                            Text(
                                                              LocaleKeys
                                                                  .more_reports
                                                                  .tr(),
                                                              style: theme
                                                                  .textTheme
                                                                  .bodyMedium,
                                                            ),

                                                            const Icon(
                                                              Icons
                                                                  .chevron_right,
                                                              size: 20,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      children: <SummaryStatTile>[
                                                        SummaryStatTile(
                                                          iconWidget:
                                                              SvgPicture.asset(
                                                                AppStrings
                                                                    .peopleIcon,
                                                                width: 18,
                                                                height: 18,
                                                                colorFilter:
                                                                    const ColorFilter.mode(
                                                                      Colors
                                                                          .black,
                                                                      BlendMode
                                                                          .srcIn,
                                                                    ),
                                                              ),
                                                          value: stats
                                                              .visitsCount
                                                              .toString(),
                                                          label: LocaleKeys
                                                              .campaign_visits_count
                                                              .tr(),
                                                        ),
                                                        SummaryStatTile(
                                                          iconWidget: SvgPicture.asset(
                                                            AppStrings
                                                                .calendarIcon,
                                                            width: 18,
                                                            height: 18,
                                                            colorFilter:
                                                                const ColorFilter.mode(
                                                                  Colors.black,
                                                                  BlendMode
                                                                      .srcIn,
                                                                ),
                                                          ),
                                                          value: stats
                                                              .bookingsCount
                                                              .toString(),
                                                          label: LocaleKeys
                                                              .campaign_bookings_count
                                                              .tr(),
                                                        ),
                                                        SummaryStatTile(
                                                          iconWidget:
                                                              SvgPicture.asset(
                                                                AppStrings
                                                                    .sarIcon,
                                                                width: 18,
                                                                height: 18,
                                                                colorFilter:
                                                                    const ColorFilter.mode(
                                                                      Colors
                                                                          .black,
                                                                      BlendMode
                                                                          .srcIn,
                                                                    ),
                                                              ),
                                                          value: stats
                                                              .revenueTotal
                                                              .toString(),
                                                          label: LocaleKeys
                                                              .campaign_revenue_total
                                                              .tr(),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                );
                                        },
                                      ),

                                      // Cancel campaign
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 40,
                                        ),
                                        child: Center(
                                          child: TextButton(
                                            onPressed: () async {
                                              if (state
                                                      .cancelStatus
                                                      .isLoading ||
                                                  state
                                                      .changeTypeStatus
                                                      .isLoading) {
                                                return;
                                              }
                                              _onCancel(context);
                                            },
                                            child: Row(
                                              spacing: 6,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: <Widget>[
                                                const Icon(
                                                  Icons.logout,
                                                  size: 20,
                                                  color: kRedColor,
                                                ),
                                                Text(
                                                  LocaleKeys.campaign_withdraw
                                                      .tr(),
                                                  style: textTheme.bodyLarge
                                                      ?.copyWith(
                                                        color: kRedColor,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ]
                                  : <Widget>[
                                      // Campaign image
                                      ClipRRect(
                                        borderRadius: kDefaultRadius,
                                        child: Image.asset(
                                          AppStrings.eidCampaignBanner,
                                          width: double.infinity,
                                          height: 140,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      kGap5,

                                      // Description
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0,
                                        ),
                                        child: Text(
                                          LocaleKeys
                                              .campaign_eid_initiative_description
                                              .tr(),
                                          style: context.textTheme.bodyMedium,
                                        ),
                                      ),
                                      kGap10,

                                      // Progress bar with remaining time
                                      _buildProgressBar(textTheme, colorScheme),
                                      kGap10,

                                      // Campaign salons
                                      PatternGrid(
                                        children: <Widget>[
                                          PatternGridTile(
                                            border: Border.all(
                                              color: colorScheme.tertiary,
                                            ),
                                            iconWidget: Center(
                                              child: SvgPicture.asset(
                                                AppStrings.mapBeautySalonIcon,
                                                width: 18,
                                                height: 18,
                                              ),
                                            ),
                                            title: LocaleKeys
                                                .campaign_eid_page_description
                                                .tr(),
                                            onTap: () {
                                              try {
                                                final String?
                                                salonsEidCampaignUrl =
                                                    featureControl
                                                        .salonsEidCampaignUrl;
                                                if (salonsEidCampaignUrl !=
                                                    null) {
                                                  launchUrl(
                                                    Uri.parse(
                                                      salonsEidCampaignUrl,
                                                    ),
                                                    mode: LaunchMode
                                                        .externalApplication,
                                                  );
                                                }
                                              } catch (e) {
                                                logger.e(
                                                  'Error launching salons Eid campaign URL',
                                                  error: e,
                                                );
                                                Sentry.captureException(
                                                  'Error launching salons Eid campaign URL\n$e',
                                                );
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                      kGap20,

                                      // Select campaign type
                                      Text(
                                        LocaleKeys.campaign_choose_discount_type
                                            .tr(),
                                        key: _typeSelectionKey,
                                        style: const TextStyle(fontSize: 25),
                                      ),
                                      kGap10,

                                      // Campaign category options driven by available campaigns
                                      BlocBuilder<CampaignCubit, CampaignState>(
                                        buildWhen:
                                            (
                                              CampaignState p,
                                              CampaignState c,
                                            ) =>
                                                p.availableStatus !=
                                                    c.availableStatus ||
                                                p.availableCampaigns !=
                                                    c.availableCampaigns ||
                                                p.selectedCategoryId !=
                                                    c.selectedCategoryId,
                                        builder: (BuildContext context, CampaignState state) {
                                          if (state.availableStatus.isLoading) {
                                            // skeleton: 25% & 50% in row, premium below
                                            return Skeletonizer(
                                              enabled: true,
                                              child: Column(
                                                spacing: 12,
                                                children: <Widget>[
                                                  Row(
                                                    spacing: 12,
                                                    children: <Widget>[
                                                      Expanded(
                                                        child: CampaignTypeCard(
                                                          isSmall: true,
                                                          type: CampaignType
                                                              .basic,
                                                          currency: currency,
                                                          isSelected: false,
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: CampaignTypeCard(
                                                          isSmall: true,
                                                          type: CampaignType
                                                              .standard,
                                                          currency: currency,
                                                          isSelected: false,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  kGap10,
                                                  CampaignTypeCard(
                                                    isSmall: false,
                                                    type: CampaignType.premium,
                                                    currency: currency,
                                                    isSelected: false,
                                                  ),
                                                ],
                                              ),
                                            );
                                          }

                                          final List<CampaignCategory>
                                          categories =
                                              state
                                                  .availableCampaigns
                                                  ?.firstOrNull
                                                  ?.categories
                                                  ?.toList() ??
                                              <CampaignCategory>[];
                                          if (categories.isEmpty) {
                                            return Text(
                                              LocaleKeys
                                                  .campaign_no_packages_available
                                                  .tr(),
                                            );
                                          }

                                          // separate small (25%,50%) cards into a row
                                          final List<CampaignCategory>
                                          smallCats = categories.where((
                                            CampaignCategory c,
                                          ) {
                                            // category type is already available
                                            final CampaignType t = c.type;
                                            return t == CampaignType.basic ||
                                                t == CampaignType.standard;
                                          }).toList();
                                          final List<CampaignCategory>
                                          largeCats = categories.where((
                                            CampaignCategory c,
                                          ) {
                                            final CampaignType t = c.type;
                                            return t == CampaignType.premium;
                                          }).toList();

                                          final List<Widget> catWidgets =
                                              <Widget>[];

                                          for (final CampaignCategory cat
                                              in largeCats) {
                                            final bool selected =
                                                state.selectedCategoryId ==
                                                cat.id;
                                            catWidgets.add(
                                              GestureDetector(
                                                onTap: () {
                                                  HapticFeedback.lightImpact();
                                                  context
                                                      .read<CampaignCubit>()
                                                      .selectCategory(cat.id);
                                                },
                                                child: CampaignTypeCard(
                                                  isSmall: false,
                                                  type: CampaignType.premium,
                                                  currency: currency,
                                                  isSelected: selected,
                                                ),
                                              ),
                                            );
                                          }
                                          if (smallCats.isNotEmpty) {
                                            catWidgets.add(
                                              Row(
                                                spacing: 12,
                                                children: smallCats.map((
                                                  CampaignCategory cat,
                                                ) {
                                                  final CampaignType type =
                                                      cat.type;
                                                  final bool selected =
                                                      state
                                                          .selectedCategoryId ==
                                                      cat.id;
                                                  return Flexible(
                                                    child: GestureDetector(
                                                      onTap: () {
                                                        HapticFeedback.lightImpact();
                                                        context
                                                            .read<
                                                              CampaignCubit
                                                            >()
                                                            .selectCategory(
                                                              cat.id,
                                                            );
                                                      },
                                                      child: CampaignTypeCard(
                                                        isSmall: true,
                                                        type: type,
                                                        currency: currency,
                                                        isSelected: selected,
                                                      ),
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                            );
                                            catWidgets.add(kGap10);
                                          }

                                          return Column(
                                            spacing: 12,
                                            children: catWidgets,
                                          );
                                        },
                                      ),
                                    ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                BlocBuilder<CampaignCubit, CampaignState>(
                  buildWhen: (CampaignState previous, CampaignState current) =>
                      previous.status != current.status ||
                      previous.profile != current.profile ||
                      previous.selectedCategoryId !=
                          current.selectedCategoryId ||
                      previous.cancelStatus != current.cancelStatus ||
                      previous.changeTypeStatus != current.changeTypeStatus ||
                      previous.organizationBranches !=
                          current.organizationBranches ||
                      previous.organizationBranchesStatus !=
                          current.organizationBranchesStatus,
                  builder: (BuildContext context, CampaignState state) {
                    final CampaignProfile? profile = state.profile;
                    final bool hasProfile = profile != null && profile.enabled;

                    if (hasProfile) {
                      return kEmptyWidget;
                    }

                    return SafeArea(
                      minimum: const EdgeInsets.symmetric(horizontal: 16),
                      child: !hasProfile
                          ? IndicatorButton(
                              isEnabled: profile?.type != CampaignType.premium,
                              onPressed: () async {
                                if (state.selectedCategoryId.isBlank) {
                                  CustomSnackBar.warning(
                                    context,
                                    message: LocaleKeys
                                        .campaign_you_must_select_a_package
                                        .tr(),
                                  );
                                  return;
                                }
                                if (state.changeTypeStatus.isLoading ||
                                    state.cancelStatus.isLoading) {
                                  return;
                                }
                                logger.i(
                                  'Subscribing to campaign with category id: ${state.selectedCategoryId}',
                                );
                                await _handleSubscribeCampaign(
                                  context,
                                  categoryId: state.selectedCategoryId ?? '',
                                );
                              },
                              isLoading:
                                  state.changeTypeStatus.isLoading ||
                                  state.status.isLoading,
                              text: LocaleKeys.campaign_subscribe.tr(),
                            )
                          : kEmptyWidget,
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
