part of '../new_reservation_view.dart';

class PosReadinessCard extends StatelessWidget {
  final NewReservationState state;

  const PosReadinessCard({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;
    final TextTheme textTheme = context.textTheme;
    final bool canViewPosDevices = PermissionHelper.hasPermission(
      PermissionKey.viewPosDevices,
    );
    final bool isCountrySupported = state.posProfile?.nearPayCountry != null;
    final bool isReady =
        state.posProfile?.status.isActive == true &&
        state.hasNfc &&
        state.hasNecessaryPermissions &&
        state.isDeviceActivated &&
        !state.isDeveloperModeEnabled &&
        isCountrySupported;

    final bool isLoading = state.posReadinessStatus.isLoading;
    final AppServices? appServices = GetIt.I.getSafe<AppServices>();
    final String userPhoneNumber = appServices?.user?.fullPhoneNumber ?? '';
    final String shareekPaymentEnableUrl = AppStrings.shareekPaymentEnableUrl(
      context.languageCode.toLowerCase(),
      userPhoneNumber,
      appServices?.salon?.name ?? '',
    );

    return Skeletonizer(
      enabled: isLoading && state.posProfile == null,
      child: InfoCard(
        titleBackgroundColor: appColors.infoCardHeader,
        backgroundColor: appColors.surface,
        title: Skeleton.keep(
          child: Row(
            spacing: 16,
            children: <Widget>[
              Image.asset(
              context.isDarkMode?  context.isRtl
                    ? AppStrings.shareekPayArImage
                    : AppStrings.shareekPayEnImage:context.isRtl
                    ? AppStrings.shareekPayArDarkImage
                    : AppStrings.shareekPayEnDarkImage,
                width: 46,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      LocaleKeys.pos_device_status.tr(),
                      style: textTheme.titleMedium,
                    ),
                    Text(
                      isReady
                          ? LocaleKeys.device_ready_for_pos.tr()
                          : LocaleKeys.device_not_ready_for_pos.tr(),
                      softWrap: true,
                      style: textTheme.bodySmall?.copyWith(
                        color: isReady ? appColors.success : appColors.warning,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Retrying
              SizedBox.square(
                dimension: 40,
                child: SuperAnimatedListSwitcher(
                  animations: <SuperAnimationStep>[
                    const SuperAnimationStep.scale(
                      begin: 0.80,
                      end: 1.0,
                      curve: Curves.easeOut,
                    ),
                    const SuperAnimationStep.fade(
                      begin: 0,
                      end: 1,
                      curve: Curves.easeOut,
                    ),
                  ],
                  items: <Widget>[
                    const SizedBox.shrink(key: Key('ready_state')),
                    Center(
                      child: LoadingAnimationWidget.fourRotatingDots(
                        key: const Key('loading_animation'),
                        size: 40,
                        color: context.appTheme.primaryColor,
                      ),
                    ),
                    IconButton(
                      key: const Key('retry_button'),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(40, 40),
                      ),
                      onPressed: () async {
                        final String? error = await context
                            .read<NewReservationCubit>()
                            .checkPosReadiness(
                              onPermissionDenied: () => CustomSnackBar.warning(
                                context,
                                clearOldSnack: true,
                                message: LocaleKeys
                                    .you_need_to_grant_permissions_to_enable_smart_pay
                                    .tr(),
                                duration: const Duration(seconds: 30),
                                actionText: LocaleKeys.open_settings.tr(),
                                onPressed: () => openAppSettings(),
                              ),
                            );

                        if (error != null && context.mounted) {
                          context.showErrorSnackBar(message: error);
                        }
                      },
                      icon: Icon(
                        Icons.refresh,
                        color: appColors.primary,
                        size: 20,
                      ),
                      tooltip: LocaleKeys.check_again.tr(),
                    ),
                  ],
                  currentIndex: isReady ? 0 : (isLoading ? 1 : 2),
                ),
              ),
            ],
          ),
        ),
        body: !isReady
            ? Column(
                spacing: 16,
                children:
                    (state.posProfile != null &&
                        state.posProfile?.status.isActive != true)
                    ? <Widget>[
                        _buildIssueChip(
                          context,
                          icon: Icons.account_circle,
                          title: canViewPosDevices
                              ? '${LocaleKeys.smart_pay_inactive_for_your_salon.tr()} ${LocaleKeys.click_here_to_activate.tr()}'
                              : LocaleKeys.smart_pay_inactive_for_your_salon
                                    .tr(),
                          onTap: canViewPosDevices
                              ? () => context.router.push(
                                  PosManagementRoute(
                                    deviceSelectionCallback:
                                        (DeviceModel device) async => context
                                            .read<NewReservationCubit>()
                                            .isCurrentPosActivated(),
                                  ),
                                )
                              : null,
                        ),
                      ]
                    : !isCountrySupported
                    ? <Widget>[
                        _buildIssueChip(
                          context,
                          icon: Icons.public_off,
                          title: LocaleKeys
                              .sorry_the_current_version_doesnt_support_smart_pay_in_your_country
                              .tr(),
                          onTap: null, // Not actionable by user
                        ),
                      ]
                    : <Widget>[
                        if (state.isDeveloperModeEnabled)
                          _buildIssueChip(
                            context,
                            icon: FontAwesomeIcons.bug,
                            title: LocaleKeys.developer_mode_enabled_description
                                .tr(),
                            onTap: () => CustomSnackBar.warning(
                              context,
                              clearOldSnack: true,
                              message: LocaleKeys
                                  .disable_developer_mode_instruction
                                  .tr(),
                              duration: const Duration(seconds: 30),
                              actionText: LocaleKeys.open_settings.tr(),
                              callbacks: ToastificationCallbacks(
                                onTap: (ToastificationItem item) async {
                                  toastification.dismiss(item);
                                  await AppSettings.openAppSettings(
                                    type: AppSettingsType.developer,
                                  );
                                },
                              ),
                            ),
                          ),
                        if (!state.hasNfc)
                          _buildIssueChip(
                            context,
                            icon: Icons.nfc,
                            title: LocaleKeys.nfc_not_available_title.tr(),
                            onTap: () => CustomSnackBar.warning(
                              context,
                              clearOldSnack: true,
                              message: LocaleKeys.enable_nfc_instruction.tr(),
                              actionText: LocaleKeys.open_settings.tr(),
                              callbacks: ToastificationCallbacks(
                                onTap: (ToastificationItem item) async {
                                  toastification.dismiss(item);
                                  await SystemSettings.nfc();
                                },
                              ),
                            ),
                          ),
                        if (!state.hasNecessaryPermissions)
                          _buildIssueChip(
                            context,
                            icon: Icons.security,
                            title: LocaleKeys.necessary_permissions.tr(),
                            onTap: () => context
                                .read<NewReservationCubit>()
                                .hasPosPermissions(
                                  onPermissionDenied: () => CustomSnackBar.warning(
                                    context,
                                    clearOldSnack: true,
                                    message: LocaleKeys
                                        .you_need_to_grant_permissions_to_enable_smart_pay
                                        .tr(),
                                    duration: const Duration(seconds: 30),
                                    actionText: LocaleKeys.open_settings.tr(),
                                    onPressed: () => openAppSettings(),
                                  ),
                                ),
                          ),
                        if (!state.isDeviceActivated)
                          _buildIssueChip(
                            context,
                            icon: Icons.devices,
                            title: LocaleKeys.this_device_not_activated.tr(),
                            onTap: canViewPosDevices
                                ? () => context.router.push(
                                    PosManagementRoute(
                                      deviceSelectionCallback:
                                          (DeviceModel device) async => context
                                              .read<NewReservationCubit>()
                                              .isCurrentPosActivated(),
                                    ),
                                  )
                                : null,
                          ),
                      ],
              )
            : !isLoading && state.posProfile == null
            ? // No profile configured
              Column(
                spacing: 8,
                children: <Widget>[
                  Text(
                    LocaleKeys.no_activated_profile.tr(),
                    style: textTheme.titleMedium?.copyWith(
                      color: kGrayColor500,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    LocaleKeys.contact_us_for_enable_pos.tr(),
                    style: textTheme.bodyMedium?.copyWith(color: kGrayColor500),
                    textAlign: TextAlign.center,
                  ),
                  kGap10,
                  ElevatedButton(
                    onPressed: () async {
                      final Uri uri = Uri.parse(shareekPaymentEnableUrl);
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    },
                    child: Row(
                      spacing: 8,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(Icons.send, size: 16, color: kWhiteColor),
                        Text(LocaleKeys.submit_request.tr()),
                      ],
                    ),
                  ),
                ],
              )
            : null,
      ),
    );
  }

  Widget _buildIssueChip(
    BuildContext context, {
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;
    final TextTheme textTheme = context.textTheme;
    final bool isClickable = onTap != null;

    return Skeleton.leaf(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isClickable
                ? appColors.errorContainer
                : appColors.disabledBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isClickable
                  ? appColors.error.withValues(alpha: 0.3)
                  : appColors.outline.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Row(
            spacing: 8,
            children: <Widget>[
              Icon(
                icon,
                size: 16,
                color: isClickable
                    ? appColors.error
                    : appColors.onSurfaceDisabled,
              ),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.bodyMedium?.copyWith(
                    color: isClickable
                        ? appColors.error
                        : appColors.onSurfaceDisabled,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (isClickable)
                Icon(Icons.arrow_forward_ios, size: 12, color: appColors.error),
            ],
          ),
        ),
      ),
    );
  }
}
