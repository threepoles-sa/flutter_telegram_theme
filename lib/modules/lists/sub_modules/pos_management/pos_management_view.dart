import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/pos_management/cubit/pos_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/pos_management/widgets/device_card.dart';
import 'package:salon_template/modules/lists/sub_modules/pos_management/widgets/pos_profile_header_card.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:sharik_app_core/data/extensions/build_context_x.dart';
import 'package:sharik_app_core/data/models/device_model.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class PosManagementView extends StatefulWidget {
  /// Callback function when a device is selected
  ///
  final Function(DeviceModel)? deviceSelectionCallback;

  const PosManagementView({this.deviceSelectionCallback, super.key});

  @override
  State<PosManagementView> createState() => _PosManagementViewState();
}

class _PosManagementViewState extends State<PosManagementView> {
  final ApiBaseHelper _apiBaseHelper =
      GetIt.I.getSafe<ApiBaseHelper>() ??
      ApiBaseHelper.light(Dio(BaseOptions(baseUrl: Env.apiUrl)));
  final AppServices? _appServices = GetIt.I.getSafe<AppServices>();

  // TODO: Use the NearPay profile owner phone
  final String userPhoneNumber =
      GetIt.I.getSafe<AppServices>()?.user?.fullPhoneNumber ?? '';
  late EasyRefreshController _refreshController;
  late ScrollController _scrollController;
  late String shareekPaymentEnableUrl = AppStrings.shareekPaymentEnableUrl(
    context.languageCode.toLowerCase(),
    userPhoneNumber,
    _appServices?.salon?.name ?? '',
  );
  final EventSender? _eventSender = GetIt.I.getSafe<EventSender>();

  @override
  void initState() {
    super.initState();
    _refreshController = EasyRefreshController();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: NavigationHelper.buildBackButton(context),
        title: Text(
          LocaleKeys.pos_management.tr(),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocProvider<PosManagementCubit>(
        create: (BuildContext context) => PosManagementCubit(
          _appServices,
          PosRepository(apiBaseHelper: _apiBaseHelper),
        )..initModule(),
        child: BlocBuilder<PosManagementCubit, PosManagementState>(
          buildWhen:
              (PosManagementState previous, PosManagementState current) =>
                  previous.profile != current.profile ||
                  previous.moduleStatus != current.moduleStatus ||
                  previous.devices != current.devices ||
                  previous.errorMessage != current.errorMessage,
          builder: (BuildContext context, PosManagementState state) {
            final bool showShimmer =
                state.moduleStatus == RequestStatus.loading &&
                state.profile == null;
            if (state.moduleStatus == RequestStatus.failure &&
                (state.devices?.data.isEmpty ?? true)) {
              return ErrorStateWidget(
                errorMessage:
                    state.errorMessage ?? LocaleKeys.error_happened.tr(),
                onRetry: () => context.read<PosManagementCubit>().initModule(),
              );
            }

            return Column(
              spacing: 18,
              children: <Widget>[
                BlocBuilder<PosManagementCubit, PosManagementState>(
                  buildWhen:
                      (
                        PosManagementState previous,
                        PosManagementState current,
                      ) =>
                          previous.profile != current.profile ||
                          previous.moduleStatus != current.moduleStatus ||
                          previous.hasNFC != current.hasNFC ||
                          previous.hasLocationPermission !=
                              current.hasLocationPermission ||
                          previous.hasPhoneStatePermission !=
                              current.hasPhoneStatePermission ||
                          previous.isDeveloperModeEnabled !=
                              current.isDeveloperModeEnabled,
                  builder: (BuildContext context, PosManagementState state) =>
                      PosProfileHeaderCard(
                        phoneNumber: userPhoneNumber,
                        profile: showShimmer
                            ? DummyData.posProfile
                            : state.profile,
                        isShimmering: showShimmer,
                        salonName: _appServices?.salon?.name ?? '',
                        hasNFC: state.hasNFC,
                        hasLocationPermission: state.hasLocationPermission,
                        hasPhoneStatePermission: state.hasPhoneStatePermission,
                        isDeveloperModeEnabled: state.isDeveloperModeEnabled,
                        isAndroid: !kIsWeb && Platform.isAndroid,
                        onContactPressed: () {
                          _eventSender?.addEvent(
                            AnalyticsEvent(
                              'shareek_pay_pos_contact_support_clicked',
                            ),
                          );
                          launchUrl(
                            Uri.parse(shareekPaymentEnableUrl),
                            mode: LaunchMode.externalApplication,
                          );
                        },
                        // bottomWidget: state.profile != null &&
                        //         (state.profile?.status.isActive != true)
                        //     ? Padding(
                        //         padding:
                        //             const EdgeInsets.symmetric(horizontal: 16.0),
                        //         child: Text(
                        //           LocaleKeys.pos_profile_inactive.tr(),
                        //           style: textTheme.bodyMedium?.copyWith(
                        //             color: kRedColor,
                        //             fontWeight: FontWeight.w500,
                        //           ),
                        //         ),
                        //       )
                        //     : null,
                      ),
                ),

                // Registered Devices Title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: <Widget>[
                      Text(
                        LocaleKeys.registered_devices.tr(),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _showDeviceHelpSheet(context),
                        child: Icon(
                          Icons.help_outline,
                          size: 20,
                          color: theme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),

                // Registered Devices List
                Expanded(
                  child: EasyRefresh.builder(
                    controller: _refreshController,
                    refreshOnStart: false,
                    scrollController: _scrollController,
                    resetAfterRefresh: true,
                    callRefreshOverOffset: 100,
                    scrollBehaviorBuilder: (ScrollPhysics? physics) =>
                        const BouncingScrollBehavior(),
                    onRefresh: () async {
                      final Tuple2<String?, QueryList<DeviceModel>?> result =
                          await context
                              .read<PosManagementCubit>()
                              .retrieveDevices(refresh: true);

                      if (result.value1 != null) {
                        if (context.mounted) {
                          context.showErrorSnackBar(message: result.value1!);
                        }
                        return IndicatorResult.fail;
                      } else {
                        return IndicatorResult.success;
                      }
                    },
                    onLoad: () async {
                      if (state.devices?.isLastPage ?? false) {
                        return IndicatorResult.noMore;
                      }
                      final Tuple2<String?, QueryList<DeviceModel>?> result =
                          await context
                              .read<PosManagementCubit>()
                              .retrieveDevices(refresh: false);

                      if (result.value1 != null) {
                        if (context.mounted) {
                          context.showErrorSnackBar(message: result.value1!);
                        }
                        return IndicatorResult.fail;
                      } else if (result.value2?.isLastPage ?? true) {
                        return IndicatorResult.noMore;
                      } else {
                        return IndicatorResult.success;
                      }
                    },
                    header: ClassicHeader(
                      position: IndicatorPosition.locator,
                      showMessage: false,
                      safeArea: true,
                      clamping: false,
                      spacing: 0,
                      triggerOffset: 24,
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
                      noMoreText: LocaleKeys.no_more_data.tr(),
                      messageText: LocaleKeys.loading.tr(),
                    ),
                    footer: ClassicFooter(
                      position: IndicatorPosition.locator,
                      triggerOffset: 50,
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
                      noMoreText: LocaleKeys.no_more_data.tr(),
                      showMessage: false,
                    ),
                    childBuilder:
                        (BuildContext context, ScrollPhysics physics) =>
                            _buildDeviceList(context, physics),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDeviceList(BuildContext context, ScrollPhysics physics) =>
      BlocBuilder<PosManagementCubit, PosManagementState>(
        buildWhen: (PosManagementState previous, PosManagementState current) =>
            previous.profile != current.profile ||
            previous.connectionStatus != current.connectionStatus ||
            previous.currentDevice != current.currentDevice ||
            previous.deviceInUse != current.deviceInUse ||
            previous.devices != current.devices ||
            previous.moduleStatus != current.moduleStatus,
        builder: (BuildContext context, PosManagementState state) {
          final List<DeviceModel> devices =
              state.devices?.data ?? DummyData.devices;
          final bool showShimmer =
              state.moduleStatus.isLoading && state.devices == null;

          return devices.isNotEmpty || showShimmer
              ? CustomScrollView(
                  physics: physics,
                  controller: _scrollController,
                  slivers: <Widget>[
                    const HeaderLocator.sliver(clearExtent: false),
                    ResponsiveSliverGridList(
                      minItemWidth: kMinItemWidthRGL,
                      maxItemsPerRow: kMaxItemsPerRowRGL,
                      verticalGridSpacing: kVerticalGridSpacingRGL + 10,
                      sliverChildBuilderDelegateOptions:
                          kSliverChildBuilderDelegateOptionsRGL,
                      verticalGridMargin: kVerticalGridMargin,
                      horizontalGridMargin: 5,
                      children: devices.map((DeviceModel device) {
                        final RequestStatus connectionStatus =
                            state.connectionStatus.value2 == device.id
                            ? state.connectionStatus.value1
                            : device.isSelected
                            ? RequestStatus.success
                            : RequestStatus.initial;

                        // Calculate remaining time for in-use device
                        Duration? remaining;
                        if (state.deviceInUse?.id == device.id &&
                            state.lastUsedAt != null) {
                          const Duration total = Duration(minutes: 5);
                          final Duration elapsed = DateTime.now().difference(
                            state.lastUsedAt!,
                          );
                          final Duration computed = total - elapsed;
                          remaining = computed.inMilliseconds > 0
                              ? computed
                              : Duration.zero;
                        }

                        return DeviceCard(
                          key: ValueKey<String>(device.id),
                          device: device,
                          isCurrentDevice: state.currentDevice?.id == device.id,
                          isInUse: state.deviceInUse?.id == device.id,
                          remaining: remaining,
                          isShimmering: showShimmer,
                          connectionStatus: connectionStatus,
                          isConnected: device.isSelected,
                          isSelectable:
                              (state.profile?.status.isActive ?? false) &&
                              PermissionHelper.hasPermission(
                                PermissionKey.changeActivePosDevice,
                              ),
                          onConnect: () async {
                            if (state.connectionStatus.value1.isLoading ||
                                state.moduleStatus.isLoading) {
                              return;
                            }

                            if (state.deviceInUse != null &&
                                state.deviceInUse?.id != device.id) {
                              CustomSnackBar.error(
                                context,
                                message: state.deviceInUse?.id == device.id
                                    ? LocaleKeys.this_device_in_use_error.tr()
                                    : LocaleKeys.there_is_a_device_in_use.tr(),
                                clearOldSnack: true,
                              );
                              return;
                            }

                            final String? error = await context
                                .read<PosManagementCubit>()
                                .setDeviceConnection(
                                  deviceId: device.id,
                                  connect: true,
                                );

                            if (error != null) {
                              if (context.mounted) {
                                context.showErrorSnackBar(message: error);
                              }
                            } else {
                              widget.deviceSelectionCallback?.call(device);
                            }
                          },
                          onDisconnect: () async {
                            if (state.connectionStatus.value1.isLoading ||
                                state.moduleStatus.isLoading) {
                              return;
                            }

                            final String? error = await context
                                .read<PosManagementCubit>()
                                .setDeviceConnection(
                                  deviceId: device.id,
                                  connect: false,
                                );

                            if (error != null) {
                              if (context.mounted) {
                                context.showErrorSnackBar(message: error);
                              }
                            } else {
                              widget.deviceSelectionCallback?.call(device);
                            }
                          },
                        );
                      }).toList(),
                    ),
                    const FooterLocator.sliver(clearExtent: false),
                  ],
                )
              : CustomScrollView(
                  physics: physics,
                  controller: _scrollController,
                  slivers: <Widget>[
                    const HeaderLocator.sliver(clearExtent: false),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(40, 100, 40, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          spacing: 16,
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              Icons.devices_other,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            Text(
                              LocaleKeys.no_devices_found.tr(),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                            Text(
                              LocaleKeys.pull_to_refresh.tr(),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const FooterLocator.sliver(clearExtent: false),
                  ],
                );
        },
      );

  void _showDeviceHelpSheet(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    CustomBottomSheet.show(
      context,
      height: 600,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      title: LocaleKeys.pos_device_help.tr(),
      prefixWidget: Icon(
        Icons.info_outline,
        color: theme.primaryColor,
        size: 24,
      ),
      widget: (BuildContext context) => ListView(
        padding: const EdgeInsets.only(top: 30, bottom: 60),
        physics: const BouncingScrollPhysics(),

        // spacing: 16,
        // mainAxisSize: MainAxisSize.min,
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // How to select device
          _buildHelpSection(
            context,
            icon: Icons.touch_app,
            title: LocaleKeys.how_to_select_device.tr(),
            description: LocaleKeys.select_device_description.tr(),
            color: kGreenColor,
          ),
          kGap15,

          // Device requirements
          _buildHelpSection(
            context,
            icon: Icons.smartphone,
            title: LocaleKeys.device_requirements.tr(),
            description: LocaleKeys.device_requirements_description.tr(),
            color: kOrangeColor,
          ),
          kGap15,

          // Single active device rule explanation
          _buildHelpSection(
            context,
            icon: Icons.swap_horiz,
            title: LocaleKeys.only_one_active_device_title.tr(),
            description: LocaleKeys.only_one_active_device_description.tr(),
            color: theme.primaryColor,
          ),
          kGap15,

          // No devices found
          _buildHelpSection(
            context,
            icon: Icons.devices_other_outlined,
            title: LocaleKeys.no_devices_visible.tr(),
            description: LocaleKeys.no_devices_help.tr(),
            color: kRedColor,
          ),
          kGap15,

          // Requirements list
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: kGrayColor500.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kGrayColor500.withAlpha(51)),
            ),
            child: Column(
              spacing: 12,
              children: <Widget>[
                // Android device required
                _buildRequirementItem(
                  context,
                  icon: Icons.android,
                  text: LocaleKeys.android_device_required.tr(),
                ),

                // Required manifest permissions
                _buildRequirementItem(
                  context,
                  icon: Icons.location_on,
                  text: LocaleKeys.permission_access_fine_location.tr(),
                ),
                _buildRequirementItem(
                  context,
                  icon: Icons.network_check,
                  text: LocaleKeys.permission_access_network_state.tr(),
                ),
                _buildRequirementItem(
                  context,
                  icon: Icons.public,
                  text: LocaleKeys.permission_internet.tr(),
                ),
                _buildRequirementItem(
                  context,
                  icon: Icons.phone_android,
                  text: LocaleKeys.permission_read_phone_state.tr(),
                ),
                _buildRequirementItem(
                  context,
                  icon: Icons.nfc,
                  text: LocaleKeys.permission_nfc.tr(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpSection(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    final TextTheme textTheme = context.textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: textTheme.bodyMedium?.copyWith(
                  color: kGrayColor500,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRequirementItem(
    BuildContext context, {
    required IconData icon,
    required String text,
  }) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Icon(icon, color: kGrayColor500, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}
