part of 'campaign_view.dart';

/// Mixin containing all business-logic helpers and sheet builders for
/// [CampaignView]. Requires access to [appServices] and [currency] from the
/// concrete state class.
mixin _CampaignViewHelpers on State<CampaignView> {
  AppServices get appServices;
  String get currency;

  // ---------------------------------------------------------------------------
  // Data helpers
  // ---------------------------------------------------------------------------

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

  // ---------------------------------------------------------------------------
  // Subscription & location helpers
  // ---------------------------------------------------------------------------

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
    // First try subscribing without asking for location. If the API indicates
    // that location setup is required (409) we'll show the picker and retry.
    final String? err = await cubit.subscribeCampaign(
      categoryId,
      salonID: branch.salon.id,
    );

    if (cubit.state.requiresLocationSetup) {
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
      // Use the sheet context rather than the tile's context — otherwise the
      // snack bar helper may attempt to measure a SliverList and crash.
      CustomSnackBar.error(sheetContext, message: err);
    }
  }

  // ---------------------------------------------------------------------------
  // Sheet builders
  // ---------------------------------------------------------------------------

  Future<void> _showBranchSubscriptionSheet(
    BuildContext context, {
    required String categoryId,
    required bool showOnlyMissingProfiles,
  }) async {
    final CampaignCubit cubit = context.read<CampaignCubit>();
    if (cubit.state.organizationBranchesStatus == RequestStatus.initial) {
      cubit.loadOrganizationBranchCampaigns();
    }

    const double baseHeight = 200;
    const double itemHeight = 80;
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
            final AppColors appColors = Theme.of(
              context,
            ).extension<AppColors>()!;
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
                        style: textTheme.bodyMedium?.copyWith(
                          color: appColors.error,
                        ),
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
                        color: appColors.warning,
                      ),
                    ),
                  ),
                Expanded(
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    itemCount: branches.length,
                    separatorBuilder: (_, _) => kGap14,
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
                                color: appColors.disabledBackground.withValues(
                                  alpha: 0.2,
                                ),
                              ),
                              color: appColors.surface,
                            ),
                            child: Row(
                              spacing: 12,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: appColors.pinCellBackground,
                                  backgroundImage:
                                      branch.salon.imagePath.isNotBlank
                                      ? CachedNetworkImageProvider(
                                          branch.salon.imagePath!,
                                        )
                                      : null,
                                  child: branch.salon.imagePath.isBlank
                                      ? Icon(
                                          Icons.storefront,
                                          color: appColors.onSurface,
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
                                                  color:
                                                      appColors.onSurfaceHint,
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
                                                ?.copyWith(
                                                  color: appColors.error,
                                                ),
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
                                            ? appColors.primary
                                            : appColors.onSurface,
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
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;

    CustomBottomSheet.show(
      context,
      height: 400,
      title: LocaleKeys.campaign_cancel.tr(),
      widget: (BuildContext sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          const Spacer(),
          Center(
            child: Icon(
              Icons.error_outline,
              size: 80,
              color: appColors.warning,
            ),
          ),
          const Spacer(),
          Text(
            LocaleKeys.campaign_are_you_sure_to_cancel.tr(),
            maxLines: 3,
            style: textTheme.headlineSmall?.copyWith(
              color: appColors.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            LocaleKeys.campaign_cancel_sub_note.tr(),
            style: textTheme.titleMedium?.copyWith(color: appColors.secondary),
            textAlign: TextAlign.start,
          ),
          const Spacer(),
          BlocProvider<CampaignCubit>.value(
            value: context.read<CampaignCubit>(),
            child: BlocBuilder<CampaignCubit, CampaignState>(
              builder: (BuildContext context, CampaignState state) => Row(
                children: <Widget>[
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
                  Expanded(
                    child: IndicatorButton(
                      isLoading: false,
                      outlined: true,
                      text: LocaleKeys.cancel.tr(),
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

  Future<_PromoHighlightsSelection?> _pickPromoHighlights(
    BuildContext context, {
    required List<Service> initialServices,
  }) async {
    final CampaignCubit cubit = context.read<CampaignCubit>();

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
        if (selectedServices.isEmpty) {
          CustomSnackBar.warning(
            sheetContext,
            message: LocaleKeys.campaign_you_must_select_at_least_one_service
                .tr(),
          );
          return;
        }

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
                  final AppColors appColors = Theme.of(
                    context,
                  ).extension<AppColors>()!;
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
                            color: appColors.secondary,
                          ),
                        ),
                        onChanged: (String value) {
                          setState(() => searchQuery = value);
                        },
                        suffixWidget: searchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  searchController.clear();
                                  setState(() => searchQuery = '');
                                },
                                icon: const Icon(Icons.close),
                              )
                            : Icon(Icons.search, color: appColors.onSurface),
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
                              color: appColors.error,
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
                                    (Service s) => s.id == service.id,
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
                                              (Service s) => s.id == service.id,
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

    // Delay disposal so the sheet's dismiss animation can finish before the
    // controller is torn down — prevents "used after dispose" errors.
    try {
      Future.delayed(const Duration(seconds: 2), searchController.dispose);
    } catch (e) {}

    return result as _PromoHighlightsSelection?;
  }

  Future<void> _onRequestPromoVideo(BuildContext context) async {
    final CampaignCubit cubit = context.read<CampaignCubit>();
    final TextEditingController controller = TextEditingController();
    List<Service> selectedServices = <Service>[];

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
                  final AppColors appColors = Theme.of(
                    context,
                  ).extension<AppColors>()!;
                  final List<Service> availableServices =
                      state.availableServices ?? const <Service>[];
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
                                          ?.copyWith(
                                            color: appColors.onSurfaceSecondary,
                                          ),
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
                                              if (selection == null) return;
                                              setState(() {
                                                selectedServices =
                                                    selection.services;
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
                                            ?.copyWith(color: appColors.error),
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
                                        ?.copyWith(color: appColors.secondary),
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

                            if (!context.mounted) return;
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
    ).then((value) {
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
}
