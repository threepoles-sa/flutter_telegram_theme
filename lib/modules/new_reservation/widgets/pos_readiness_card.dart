part of '../new_reservation_view.dart';

class PosReadinessCard extends StatelessWidget {
  final NewReservationState state;

  const PosReadinessCard({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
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

    return InfoCard(
      isShimmering: isLoading && state.posProfile == null,
      title: Row(
        spacing: 16,
        children: <Widget>[
          Skeleton.ignore(
            child: Image.asset(
              context.isRtl
                  ? AppStrings.shareekPayArDarkImage
                  : AppStrings.shareekPayEnDarkImage,
              width: 46,
            ),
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
                    color: isReady ? kGreenColor : kOrangeColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Retrying
          AnimatedSlidingSwitcher(
            child: isReady
                ? const SizedBox.shrink(key: Key('ready_state'))
                : isLoading
                ? LoadingAnimationWidget.fourRotatingDots(
                    key: const Key('loading_animation'),
                    size: 40,
                    color: context.appTheme.primaryColor,
                  )
                : IconButton(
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
                    icon: const Icon(
                      Icons.refresh,
                      color: kPrimaryColor,
                      size: 20,
                    ),
                    tooltip: LocaleKeys.check_again.tr(),
                  ),
          ),
        ],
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
                            : LocaleKeys.smart_pay_inactive_for_your_salon.tr(),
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
                                await AppSettings.openAppSettings(type: AppSettingsType.developer);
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
          : null,
    );
  }

  Widget _buildIssueChip(
    BuildContext context, {
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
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
                ? kRedColor.withValues(alpha: 0.1)
                : kGrayColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isClickable
                  ? kRedColor.withValues(alpha: 0.3)
                  : kGrayColor.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Row(
            spacing: 8,
            children: <Widget>[
              Icon(
                icon,
                size: 16,
                color: isClickable ? kRedColor : kGrayColor500,
              ),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.bodyMedium?.copyWith(
                    color: isClickable ? kRedColor : kGrayColor500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (isClickable)
                const Icon(Icons.arrow_forward_ios, size: 12, color: kRedColor),
            ],
          ),
        ),
      ),
    );
  }
}
