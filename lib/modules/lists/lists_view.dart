import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:auto_route/auto_route.dart';
import 'package:banner_widget/banner_widget.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/core/refresh/refresh_on_visibility_extension.dart';
import 'package:salon_template/core/refresh/stale_key.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/data/repositories/app_features_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/app_shell_route_helper.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/env_management/env_management_service.dart';
import 'package:salon_template/modules/base_view/cubit/base_view_cubit.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/app_settings/cubit/app_settings_cubit.dart';
import 'package:salon_template/modules/lists/widgets/feature_card.dart';
import 'package:salon_template/modules/lists/widgets/theme_toggle_button.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/feature_control.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_text_styles.dart';
import 'package:salon_template/widgets/compact_setup_card.dart';
import 'package:salon_template/widgets/empty_state.dart';
import 'package:salon_template/widgets/entity_card.dart';
import 'package:salon_template/widgets/entity_grid.dart';
import 'package:salon_template/widgets/gradient_background.dart';
import 'package:salon_template/widgets/language_selector_widget.dart';
import 'package:salon_template/widgets/pattern_grid.dart';
import 'package:salon_template/widgets/platform_message_card.dart';
import 'package:salon_template/widgets/role_chips.dart';
import 'package:salon_template/widgets/subscription_badge.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/extensions/organization_list_extension.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/on_initialized.dart';
import 'package:sharik_app_core/data/models/organization.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/subscription_record.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/CustomListTile.dart';
import 'package:sharik_app_core/widgets/avatar.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:super_animations/super_animations.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/bio_auth.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class ListsView extends StatelessWidget {
  final AppServices appServices = GetIt.I.get<AppServices>();
  late final User user;
  late final Salon salon;
  late final bool isSwitchUserEnable;

  ListsView({super.key}) {
    user = appServices.user ?? kNullUser;
    salon = appServices.salon ?? kNullSalon;
    isSwitchUserEnable = appServices.authSettings?.isSwitchUserEnable ?? false;
  }

  final BiometricAuthHelper _bioAuth = BiometricAuthHelper();
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  final AppFeaturesRepository _appFeaturesRepository = AppFeaturesRepository();
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  late final bool canViewSettings = PermissionHelper.hasPermission(
    PermissionKey.viewSalonSettings,
  );
  final bool isCustomSiteManagementEnabled =
      FeatureControl.instance.isCustomerSiteManagementEnabled;

  Future<void> _updateQuickLogin({
    required BuildContext context,
    required AppSettingsCubit cubit,
    required bool newValue,
    required String phone,
  }) async {
    // Set loading state immediately
    cubit.setLoadingState();

    final bool oldValue = cubit.state.authSettings.isQuickLoginEnabled(phone);
    if (newValue) {
      final bool isDeviceSupported = await _bioAuth.isDeviceSupported;
      if (!isDeviceSupported) {
        cubit.resetLoadingState(); // Reset loading
        if (context.mounted) {
          CustomSnackBar.error(context, message: LocaleKeys.biometric.tr());
        }
        return;
      }
      final bool authorized = await _bioAuth.isAuthorizedToLogin();
      if (!context.mounted) return;
      if (authorized) {
        await cubit.updateQuickLoginStatus(true).then((String? error) {
          if (!context.mounted) return;
          if (error.isNotBlank) {
            _eventSender?.addEvent(
              AnalyticsEvent(
                _eventTags.settingsChanged,
                properties: <String, dynamic>{
                  'item_type': 'app_setting',
                  'setting_type': 'quick_login',
                  'old_value': oldValue,
                  'new_value': newValue,
                  'error': error,
                },
              ),
            );
            CustomSnackBar.error(context, message: error ?? '');
          } else {
            _eventSender?.addEvent(
              AnalyticsEvent(
                _eventTags.settingsChanged,
                properties: <String, dynamic>{
                  'item_type': 'app_setting',
                  'setting_type': 'quick_login',
                  'old_value': oldValue,
                  'new_value': newValue,
                },
              ),
            );
            CustomSnackBar.successful(
              context,
              message: LocaleKeys.quick_login_enabled_successfully.tr(),
            );
          }
        });
      } else {
        cubit.resetLoadingState(); // Reset loading on authorization failure
        CustomSnackBar.error(context, message: LocaleKeys.biometric.tr());
      }
    } else {
      await cubit.updateQuickLoginStatus(false).then((String? error) {
        if (!context.mounted) return;
        if (error.isNotBlank) {
          CustomSnackBar.error(context, message: error ?? '');
        } else {
          CustomSnackBar.successful(
            context,
            message: LocaleKeys.quick_login_disabled_successfully.tr(),
          );
        }
      });
    }
  }

  bool isFunctionAccessible(BuildContext context) =>
      appServices.isFunctionAccessible(
        context: context,
        showSheet: true,
        action: FunctionAction.other,
      );

  void _trackSettingChange({
    required String settingType,
    required oldValue,
    required newValue,
    required Future<void> Function() updateFn,
  }) {
    _eventSender?.addEvent(
      AnalyticsEvent(
        _eventTags.settingsChanged,
        properties: <String, dynamic>{
          'item_type': 'app_setting',
          'setting_type': settingType,
          'old_value': oldValue,
          'new_value': newValue,
        },
      ),
    );
    updateFn();
  }

  Future<void> _reloadAppShell(BuildContext context) async {
    await AppShellRouteHelper.replaceWithNavigationShell(context);

    // Sync global setup progress so the BaseView banner reflects the
    // currently selected salon after a branch/account switch.
    try {
      // Read current ListsCubit state to determine setup progress for the
      // newly-selected salon.
      final ListsCubit listsCubit = context.read<ListsCubit>();
      final ListsState st = listsCubit.state;

      appServices.updateSetupProgress(
        isSpecialistsCompleted: st.isSpecialistsCompleted,
        isServicesCompleted: st.isServicesCompleted,
        isWorkingHoursCompleted: st.isWorkingHoursCompleted,
      );
    } catch (e, s) {
      logger.w(
        'Failed to sync setup progress with BaseViewCubit',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<void> _showBranchesPickerSheet(BuildContext context) async {
    final ListsCubit listsCubit = context.read<ListsCubit>();
    final StackRouter appRouter = context.appRouter;

    final List<Salon>? branches = listsCubit.state.organizations
        ?.expand((Organization element) => element.salons)
        .toList();

    // Route directly to BranchesBaseRoute if user has less than 2 branches to avoid showing the sheet with a single branch option
    if (branches != null && branches.length < 2 ||
        listsCubit.state.branchesRequestStatus.isLoading) {
      appRouter.push(const BranchesBaseRoute());
      return;
    }

    await CustomBottomSheet.show(
      context,
      title: LocaleKeys.change_salon.tr(),
      useRootNavigator: true,
      height: 800,
      widget: (BuildContext sheetContext) {
        final AppColors colors = Theme.of(context).extension<AppColors>()!;
        final AppTextStyles textStyles = Theme.of(
          context,
        ).extension<AppTextStyles>()!;
        return BlocProvider.value(
          value: listsCubit,
          child: BlocBuilder<ListsCubit, ListsState>(
            buildWhen: (ListsState previous, ListsState current) =>
                previous.organizations != current.organizations ||
                previous.branchesRequestStatus !=
                    current.branchesRequestStatus ||
                previous.branchesErrorMessage != current.branchesErrorMessage ||
                previous.salon != current.salon,
            builder: (BuildContext context, ListsState state) {
              final List<Organization>? organizations = state.organizations;
              final List<Organization> othersOrganizations =
                  organizations
                      ?.where(
                        (Organization o) => o.id != state.salon.organizationId,
                      )
                      .toList() ??
                  <Organization>[];
              final Organization? currentOrganization = organizations
                  ?.activeOrganization(state.salon.id ?? '');
              logger.i('Current organization: ${state.salon.id}');
              final List<Salon>? branches = currentOrganization?.salons
                  .where((Salon s) => s.id != state.salon.id)
                  .toList();
              final bool hasBranches = branches != null && branches.isNotEmpty;

              final bool isLoading =
                  state.branchesRequestStatus == RequestStatus.loading;

              return SafeArea(
                top: false,
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: isLoading && branches == null
                            ? EntityGrid<Salon>(
                                isLoading: true,
                                itemBuilder: (BuildContext _, Salon _) =>
                                    const SizedBox.shrink(),
                              )
                            : (branches == null || branches.isEmpty)
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 50,
                                      ),
                                      child: EmptyState(
                                        title: LocaleKeys.no_other_branches
                                            .tr(),
                                      ),
                                    ),
                                  ),

                                  // Your other salons
                                  if (!hasBranches) ...<Widget>[
                                    Text(
                                      LocaleKeys.your_other_salons.tr(),
                                      style: textStyles.title,
                                    ),

                                    // Organization list
                                    Expanded(
                                      child: EntityGrid<Organization>(
                                        items: othersOrganizations,
                                        itemBuilder:
                                            (
                                              BuildContext _,
                                              Organization org,
                                            ) => EntityCard(
                                              title: org.name,
                                              imageUrl: org.imageUrl,
                                              onTap: () async {
                                                final Salon? firstBranch =
                                                    org.defaultSalon;
                                                if (firstBranch == null) {
                                                  return;
                                                }

                                                final bool switched =
                                                    await listsCubit
                                                        .selectBranchFromSheet(
                                                          firstBranch,
                                                        );
                                                if (!switched) {
                                                  return;
                                                }

                                                if (sheetContext.mounted) {
                                                  Navigator.of(
                                                    sheetContext,
                                                  ).maybePop();
                                                }

                                                if (context.mounted) {
                                                  await _reloadAppShell(
                                                    context,
                                                  );
                                                }
                                              },
                                            ),
                                      ),
                                    ),
                                  ],
                                ],
                              )
                            : EntityGrid<Salon>(
                                items: branches,
                                itemBuilder: (BuildContext _, Salon branch) =>
                                    EntityCard(
                                      title: branch.name,
                                      address: branch.placeGeometry?.address
                                          ?.trim(),
                                      imageUrl: branch.imagePath,
                                      selected: branch.id == state.salon.id,
                                      onTap: () async {
                                        final bool switched = await listsCubit
                                            .selectBranchFromSheet(branch);
                                        if (!switched) {
                                          return;
                                        }

                                        if (sheetContext.mounted) {
                                          Navigator.of(sheetContext).maybePop();
                                        }

                                        if (context.mounted) {
                                          await _reloadAppShell(context);
                                        }
                                      },
                                    ),
                              ),
                      ),
                    ),

                    if (state.branchesErrorMessage.isNotBlank)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          state.branchesErrorMessage ?? '',
                          style: Theme.of(context)
                              .extension<AppTextStyles>()!
                              .bodySmall
                              .copyWith(color: colors.error),
                        ),
                      ),

                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 16),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(sheetContext).maybePop();
                          appRouter.push(const BranchesBaseRoute());
                        },
                        child: Text(LocaleKeys.show_more.tr()),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppColors colors = theme.extension<AppColors>()!;
    final AppTextStyles textStyles = theme.extension<AppTextStyles>()!;
    final TextStyle versionTitleStyle = textStyles.bodyLarge.copyWith(
      color: colors.onSurfaceSecondary,
    );
    // Unified style for section titles used throughout this view
    final TextStyle sectionTitleStyle = textStyles.subTitle.copyWith(
      fontSize: 16,
      color: colors.onSurface,
    );
    final StackRouter appRouter = context.appRouter;

    const BoxConstraints toggleButtonConstraints = BoxConstraints(
      maxHeight: 36.0,
    );
    OutlineInputBorder dropDownDecoration = OutlineInputBorder(
      borderRadius: kDefaultRadius,
      borderSide: BorderSide(width: 1, color: colors.outlineVariant),
    );

    final Set<PatternGridTileBorderSide> borderSides =
        <PatternGridTileBorderSide>{PatternGridTileBorderSide.top};

    final bool canViewServices = PermissionHelper.hasPermission(
      PermissionKey.viewServices,
    );
    final bool canViewSalonSettings = PermissionHelper.hasPermission(
      PermissionKey.viewSalonSettings,
    );
    final bool canViewWorkingHours = PermissionHelper.hasPermission(
      PermissionKey.viewWorkingHours,
    );
    final bool canViewTeamMembers = PermissionHelper.hasPermission(
      PermissionKey.viewTeam,
    );

    return GradientBackground(
      color: Color.lerp(colors.surface, colors.primaryVariant, 0.18)!,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(LocaleKeys.settings.tr()),
          backgroundColor: Colors.transparent,
          systemOverlayStyle: theme.appBarTheme.systemOverlayStyle,
          actions: <Widget>[
            // Switch Salon/Branch
            InkWell(
              onTap: () => _showBranchesPickerSheet(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(1000),
                  border: Border.all(color: colors.outline),
                ),
                child: Row(
                  spacing: 8,
                  children: <Widget>[
                    Text(
                      LocaleKeys.switch_salon.tr(),
                      style: textStyles.subTitle.copyWith(
                        fontSize: 16,
                        height: 1,
                      ),
                    ),

                    const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  ],
                ),
              ),
            ),
            kGap15,
          ],
        ),
        body: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            // Always use the same BlocProvider constructor. If a singleton
            // `ListsCubit` is already registered return it, otherwise create
            // a local instance and register it so the same instance is
            // available elsewhere in the app.
            BlocProvider<ListsCubit>(
              create: (BuildContext _) {
                if (GetIt.I.isRegistered<ListsCubit>()) {
                  return GetIt.I<ListsCubit>();
                }

                final ListsCubit cubit = ListsCubit(
                  user: user,
                  salon: salon,
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                );

                GetIt.I.registerSingleton<ListsCubit>(cubit);
                return cubit;
              },
            ),

            BlocProvider<UserSettingsCubit>.value(
              value: GetIt.I<UserSettingsCubit>(),
            ),
            BlocProvider<AvailableRolesCubit>.value(
              value: GetIt.I<AvailableRolesCubit>(),
            ),
            BlocProvider<AppSettingsCubit>(
              create: (BuildContext context) => AppSettingsCubit(
                salon: salon,
                user: user,
                userPreferences:
                    GetIt.I<UserSettingsCubit>().state.userPreferences,
                userRepository: UserRepository(
                  userId: user.id,
                  salonId: salon.id,
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                ),
                authSettings: appServices.authSettings,
              ),
            ),
          ],
          child: BlocSelector<UserSettingsCubit, UserSettingsState, UserPreferences>(
            selector: (UserSettingsState state) => state.userPreferences,
            builder: (BuildContext context, UserPreferences userPreferences) {
              final String dateFormat = userPreferences.dateFormat;

              return BlocBuilder<ListsCubit, ListsState>(
                builder: (BuildContext context, ListsState state) {
                  final User user = state.user;
                  final Salon salon = state.salon;
                  final SubscriptionRecord? subscriptionRecord =
                      salon.subscription;
                  final bool hasSubscription =
                      subscriptionRecord != null && subscriptionRecord.isActive;

                  return ListView(
                    padding: const EdgeInsets.only(top: 20, bottom: 60),
                    physics: const BouncingScrollPhysics(),
                    children: <Widget>[
                      // User image
                      CustomListTile(
                        backgroundColor: colors.surface,
                        selectable: false,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: Align(
                          alignment: Alignment.topCenter,
                          child: Avatar(
                            size: 60,
                            imageUrl: user.imgUrl,
                            name: user.name,
                            border: hasSubscription
                                ? Border.all(color: kOrangeColor200, width: 3)
                                : null,
                          ),
                        ),
                        title: Expanded(
                          child: Row(
                            spacing: 12,
                            children: <Widget>[
                              // Name and subscription badge
                              Expanded(
                                child: Row(
                                  spacing: 12,
                                  children: <Widget>[
                                    Flexible(
                                      child: Text(
                                        user.name,
                                        softWrap: true,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: textStyles.title.copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    SubscriptionBadge(
                                      hasSubscription: hasSubscription,
                                      canGetTrial: state.canGetTrial,
                                    ),
                                  ],
                                ),
                              ),

                              // Edit profile
                              InkWell(
                                onTap: () async {
                                  final bool isAccessible =
                                      isFunctionAccessible(context);
                                  if (!isAccessible) {
                                    return;
                                  }
                                  appRouter.push(
                                    AccountInformationRoute(
                                      onUpdated:
                                          (
                                            User? updatedUser,
                                            Salon? updatedSalon,
                                          ) {
                                            if (updatedUser != null) {
                                              // ignore: use_build_context_synchronously
                                              context
                                                  .read<ListsCubit>()
                                                  .updateUser(updatedUser);
                                            }
                                            if (updatedSalon != null) {
                                              // ignore: use_build_context_synchronously
                                              context
                                                  .read<ListsCubit>()
                                                  .updateSalon(updatedSalon);
                                            }
                                          },
                                    ),
                                  );
                                },
                                child: Row(
                                  spacing: 8,
                                  children: <Widget>[
                                    Text(
                                      LocaleKeys.edit.tr(),
                                      style: textStyles.bodyLarge.copyWith(
                                        color: colors.primary,
                                      ),
                                    ),
                                    Icon(
                                      FontAwesomeIcons.penToSquare,
                                      size: 16,
                                      color: colors.primary,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        subTitle1: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            (user.fullPhoneNumber).formatPhoneNumber,
                            textDirection: TextDirection.ltr,
                          ),
                        ),
                        subTitle2: Column(
                          spacing: 6,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            subscriptionRecord != null &&
                                    PermissionHelper.hasPermission(
                                      PermissionKey.manageSubscription,
                                    )
                                ? Text(
                                    '${LocaleKeys.subscription_end_date.tr()}: ${subscriptionRecord.endDate.formatDate(dateFormat: dateFormat)} (${LocaleKeys.subscription_remaining_days.plural(subscriptionRecord.remainingDays())})',
                                    style: textStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: colors.onSurfaceTertiary,
                                    ),
                                  )
                                : kEmptyWidget,

                            Skeletonizer(
                              enabled: state.userDataRequestStatus.isLoading,
                              child: Text(
                                '${LocaleKeys.salon.tr()}: ${salon.name}',
                              ),
                            ),
                            // User role
                            // Role display — reactive if AvailableRolesCubit is registered
                            RoleChips(roles: user.roles),
                          ],
                        ),
                        bottomWidget:
                            PatternGrid(
                              children: <Widget>[
                                if (PermissionHelper.hasPermission(
                                  PermissionKey.manageSubscription,
                                ))
                                  PatternGridTile(
                                    position: PatternGridTilePosition.middle,
                                    icon: Icons.subscriptions,
                                    borderSides: borderSides,
                                    title: LocaleKeys.subscriptions_record.tr(),
                                    onTap: () => context.router.push(
                                      const SubscriptionsRoute(),
                                    ),
                                  ),
                                if (!kIsWeb)
                                  BlocProvider<AppSettingsCubit>(
                                    create: (BuildContext ctx) {
                                      final AuthSettings? authSettings =
                                          appServices.authSettings;
                                      return AppSettingsCubit(
                                        salon: salon,
                                        user: user,
                                        authSettings: authSettings,
                                        userPreferences: userPreferences,
                                        userRepository: UserRepository(
                                          userId: user.id,
                                          salonId: salon.id,
                                          apiBaseHelper:
                                              GetIt.I<ApiBaseHelper>(),
                                        ),
                                      );
                                    },
                                    child: Builder(
                                      builder: (BuildContext ctx) =>
                                          BlocBuilder<
                                            AppSettingsCubit,
                                            AppSettingsState
                                          >(
                                            buildWhen:
                                                (
                                                  AppSettingsState p,
                                                  AppSettingsState n,
                                                ) =>
                                                    p.authSettings !=
                                                        n.authSettings ||
                                                    p.requestStatus !=
                                                        n.requestStatus,
                                            builder: (BuildContext ctx, AppSettingsState st) {
                                              final bool
                                              isQuickLoginEnabled = st
                                                  .authSettings
                                                  .isQuickLoginEnabled(
                                                    !kIsWeb
                                                        ? (user.phoneNumber ??
                                                              '')
                                                        : '',
                                                  );
                                              return PatternGridTile(
                                                position:
                                                    PatternGridTilePosition
                                                        .last,
                                                icon: Icons.fingerprint,
                                                borderSides: borderSides,
                                                title: LocaleKeys
                                                    .enable_quick_login
                                                    .tr(),
                                                onTap: () async {
                                                  if (st
                                                          .requestStatus
                                                          .isLoading ||
                                                      isQuickLoginEnabled) {
                                                    return;
                                                  }
                                                  await _updateQuickLogin(
                                                    context: ctx,
                                                    cubit: ctx
                                                        .read<
                                                          AppSettingsCubit
                                                        >(),
                                                    newValue:
                                                        !isQuickLoginEnabled,
                                                    phone: !kIsWeb
                                                        ? (user.phoneNumber ??
                                                              '')
                                                        : '',
                                                  );
                                                },
                                                trailing: AnimatedToggleSwitch<bool>.dual(
                                                  current: isQuickLoginEnabled,
                                                  first: false,
                                                  second: true,
                                                  spacing: -10,
                                                  height: 32,
                                                  borderWidth: 0,
                                                  indicatorSize: const Size(
                                                    32,
                                                    32,
                                                  ),
                                                  style: ToggleStyle(
                                                    borderColor:
                                                        Colors.transparent,
                                                    backgroundColor:
                                                        isQuickLoginEnabled
                                                        ? kPrimaryColor
                                                              .withOpacity(0.2)
                                                        : colors
                                                              .onSurfaceTertiary
                                                              .withOpacity(0.2),
                                                    borderRadius:
                                                        const BorderRadius.all(
                                                          Radius.circular(32.0),
                                                        ),
                                                    boxShadow: <BoxShadow>[
                                                      BoxShadow(
                                                        color:
                                                            isQuickLoginEnabled
                                                            ? kPrimaryColor
                                                                  .withOpacity(
                                                                    0.3,
                                                                  )
                                                            : colors
                                                                  .onSurfaceTertiary
                                                                  .withOpacity(
                                                                    0.2,
                                                                  ),
                                                        spreadRadius: 0,
                                                        blurRadius: 3,
                                                        offset: const Offset(
                                                          0,
                                                          1,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  styleBuilder: (bool value) =>
                                                      ToggleStyle(
                                                        indicatorColor: value
                                                            ? kPrimaryColor
                                                            : colors
                                                                  .onSurfaceTertiary,
                                                        backgroundColor: value
                                                            ? kPrimaryColor
                                                            : colors
                                                                  .onSurfaceTertiary,
                                                      ),
                                                  iconBuilder: (bool value) =>
                                                      Container(
                                                        width: 24,
                                                        height: 24,
                                                        decoration:
                                                            BoxDecoration(
                                                              color: colors
                                                                  .surface,
                                                              shape: BoxShape
                                                                  .circle,
                                                            ),
                                                      ),
                                                  textBuilder: (bool value) =>
                                                      const SizedBox.shrink(),
                                                  loading: st
                                                      .requestStatus
                                                      .isLoading,
                                                  loadingIconBuilder:
                                                      (
                                                        BuildContext context,
                                                        DetailedGlobalToggleProperties<
                                                          bool
                                                        >
                                                        global,
                                                      ) => Padding(
                                                        padding:
                                                            const EdgeInsets.all(
                                                              6,
                                                            ),
                                                        child:
                                                            CircularProgressIndicator(
                                                              color: colors
                                                                  .surface,
                                                            ),
                                                      ),
                                                  onChanged:
                                                      st.requestStatus.isLoading
                                                      ? null
                                                      : (
                                                          bool value,
                                                        ) => _updateQuickLogin(
                                                          context: ctx,
                                                          cubit: ctx
                                                              .read<
                                                                AppSettingsCubit
                                                              >(),
                                                          newValue: value,
                                                          phone: !kIsWeb
                                                              ? (user.phoneNumber ??
                                                                    '')
                                                              : '',
                                                        ),
                                                ),
                                              );
                                            },
                                          ),
                                    ),
                                  ),
                              ],
                            ).refreshOn(
                              key: StaleKey.settings,
                              onRefresh: () async {
                                if (!context.mounted) {
                                  return;
                                }
                                await context
                                    .read<ListsCubit>()
                                    .refreshUserData();
                                if (context.mounted) {
                                  context.read<ListsCubit>().init();
                                }
                              },
                            ),
                      ),

                      // - Completed setup if the user is owner and the setup isn't completed
                      PermissionHelper.hasPermission(
                            PermissionKey.createService,
                          )
                          ? BlocBuilder<ListsCubit, ListsState>(
                              buildWhen:
                                  (ListsState previous, ListsState current) =>
                                      previous.isSalonSetupDone !=
                                          current.isSalonSetupDone ||
                                      state.isSpecialistsCompleted !=
                                          current.isSpecialistsCompleted ||
                                      state.isServicesCompleted !=
                                          current.isServicesCompleted ||
                                      state.isWorkingHoursCompleted !=
                                          current.isWorkingHoursCompleted,
                              builder: (BuildContext context, ListsState state) {
                                double progressPercentage =
                                    (state.isSpecialistsCompleted ? 1 : 0) +
                                    (state.isServicesCompleted ? 1 : 0) +
                                    (state.isWorkingHoursCompleted ? 1 : 0);

                                return state.isSalonSetupDone
                                    ? kEmptyWidget
                                    : CompactSetupCard(
                                        progress: progressPercentage / 3.0,
                                        onTap: () {
                                          final ListsCubit cubit = context
                                              .read<ListsCubit>();
                                          final ListsState st = cubit.state;
                                          if (!st.isSpecialistsCompleted) {
                                            cubit.scrollToIncompleteSetup(
                                              center: true,
                                            );
                                          } else {
                                            cubit
                                                .requestCenterOnSalonSettingsOpen();
                                            cubit.scrollToIncompleteSetup(
                                              center: true,
                                            );
                                          }
                                        },
                                        isSpecialistsCompleted:
                                            state.isSpecialistsCompleted,
                                        isServicesCompleted:
                                            state.isServicesCompleted,
                                        isWorkingHoursCompleted:
                                            state.isWorkingHoursCompleted,
                                      );
                              },
                            )
                          : kEmptyWidget,

                      // Platform message cards shown inside a banner carousel when available.
                      Builder(
                        builder: (BuildContext ctx) {
                          final List<BannerResource>
                          bannerResources = <BannerResource>[
                            if (state.showPaymentIssuesBanner)
                              BannerResource.widget(
                                type: BannerResourceType.widget,
                                widget: PlatformMessageCard(
                                  leading: SvgPicture.asset(
                                    AppStrings.reportProblemIcon,
                                    width: 48,
                                    height: 48,
                                  ),
                                  titleKey: LocaleKeys.payment_issue_title,
                                  descriptionKey: LocaleKeys.payment_issue_desc,
                                  primaryActionText: LocaleKeys
                                      .payment_issue_manage_subscriptions
                                      .tr(),
                                  onPrimaryAction: () async {
                                    try {
                                      await launchUrl(
                                        Uri.parse(
                                          FirebaseRemoteConfig.instance.getString(
                                            RemoteConfigKeys
                                                .subscriptionManagementLoginUrl,
                                          ),
                                        ),
                                        mode: LaunchMode.externalApplication,
                                      );
                                    } catch (e) {}
                                  },
                                  secondaryActionText: LocaleKeys
                                      .payment_issue_remind_me_later
                                      .tr(),
                                  onSecondaryAction: () => context
                                      .read<ListsCubit>()
                                      .markPaymentIssuesBannerAsSeen(),
                                ),
                              ),

                            if (userPreferences.showSupportTeamCard)
                              BannerResource.widget(
                                type: BannerResourceType.widget,
                                widget: PlatformMessageCard(
                                  leading: SvgPicture.asset(
                                    AppStrings.personSupportIcon,
                                    width: 48,
                                    height: 48,
                                  ),
                                  titleKey: LocaleKeys.contact_expert_title,
                                  descriptionKey:
                                      LocaleKeys.contact_expert_desc,
                                  primaryActionText: LocaleKeys
                                      .contact_expert_schedule_now
                                      .tr(),
                                  onPrimaryAction: () async {
                                    final String? supportUrl = FeatureControl
                                        .instance
                                        .supportContactUrl;
                                    if (supportUrl.isNotBlank) {
                                      try {
                                        await launchUrl(
                                          Uri.parse(supportUrl ?? ''),
                                          mode: LaunchMode.externalApplication,
                                        );
                                      } catch (e) {}
                                    }
                                  },
                                  secondaryActionText: LocaleKeys
                                      .contact_expert_not_now
                                      .tr(),
                                  onSecondaryAction: () =>
                                      appServices.updateUserPreferences(
                                        userPreferences.copyWith(
                                          showSupportTeamCard: false,
                                        ),
                                      ),
                                ),
                              ),
                          ];

                          final bool hasMultipleBanners =
                              bannerResources.length > 1;

                          return SuperAnimatedVisibility(
                            key: const Key('lists_view_banner_carousel'),
                            visible: bannerResources.isNotEmpty,
                            animations: <SuperAnimationStep>[
                              const SuperAnimationStep.size(
                                begin: 0.0,
                                end: 1.0,
                                axisAlignment: 0,
                                axis: Axis.vertical,
                                curve: Curves.easeOut,
                              ),
                              const SuperAnimationStep.fade(
                                begin: 0,
                                end: 1,
                                curve: Curves.easeOut,
                              ),
                            ],
                            child: CustomBannerWidget(
                              resources: bannerResources,
                              showIndicators: hasMultipleBanners,
                              autoPlay: hasMultipleBanners,
                              autoPlayDuration: const Duration(seconds: 10),
                              indicatorPosition: IndicatorPosition.belowCenter,
                              indicatorPadding: const EdgeInsets.only(
                                bottom: 0,
                              ),
                              indicatorActiveColor: Theme.of(
                                ctx,
                              ).extension<AppColors>()!.onSurface,
                              indicatorInactiveColor: Theme.of(ctx)
                                  .extension<AppColors>()!
                                  .unselectedIndicatorColor
                                  .withValues(alpha: 0.53),
                            ),
                          );
                        },
                      ),

                      // Setting options grid
                      if (canViewServices ||
                          canViewSalonSettings ||
                          canViewWorkingHours ||
                          canViewTeamMembers) ...<Widget>[
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: 20,
                            bottom: 12,
                            start: 16,
                          ),
                          child: Text(
                            LocaleKeys.salon.tr(),
                            style: sectionTitleStyle,
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: PatternGrid(
                            children: <Widget>[
                              if (canViewSalonSettings)
                                PatternGridTile(
                                  icon: Icons.settings_rounded,
                                  title: LocaleKeys.salon_settings.tr(),
                                  onTap: () =>
                                      appRouter.push(SalonSettingsRoute()),
                                ),

                              if (canViewServices)
                                PatternGridTile(
                                  key: context.read<ListsCubit>().servicesKey,
                                  iconWidget: Center(
                                    child: SvgPicture.asset(
                                      AppStrings.mapBeautySalonIcon,
                                      width: 18,
                                      height: 18,
                                    ),
                                  ),
                                  title: LocaleKeys.services_and_packages.tr(),
                                  showIndicator:
                                      !state.isServicesCompleted &&
                                      !state.isSalonSetupDone,
                                  indicatorLabel: LocaleKeys.setup_required
                                      .tr(),
                                  onTap: () => context.router.push(
                                    ServicesManagementRoute(
                                      onServicesChanged: () => context
                                          .read<ListsCubit>()
                                          .checkSalonSetupStatus(
                                            isServicesCompleted: true,
                                          ),
                                    ),
                                  ),
                                ),

                              // Specialists management moved from Salon Settings
                              if (canViewTeamMembers)
                                PatternGridTile(
                                  key: context
                                      .read<ListsCubit>()
                                      .specialistsKey,
                                  iconWidget: Center(
                                    child: SvgPicture.asset(
                                      AppStrings.groupIcon,
                                      width: 18,
                                      height: 18,
                                    ),
                                  ),
                                  title: LocaleKeys.team_and_contracts.tr(),
                                  showIndicator:
                                      !state.isSpecialistsCompleted &&
                                      !state.isSalonSetupDone,
                                  indicatorLabel: LocaleKeys.setup_required
                                      .tr(),
                                  onTap: () => appRouter.push(
                                    FinancialHistoryRoute(
                                      onSpecialistAdded: () => context
                                          .read<ListsCubit>()
                                          .checkSalonSetupStatus(
                                            isSpecialistsCompleted: true,
                                          ),
                                    ),
                                  ),
                                ),

                              if (canViewWorkingHours)
                                PatternGridTile(
                                  key: context
                                      .read<ListsCubit>()
                                      .workingHoursKey,
                                  icon: Icons.access_time_outlined,
                                  title: LocaleKeys.opening_hours.tr(),
                                  showIndicator:
                                      !state.isWorkingHoursCompleted &&
                                      !state.isSalonSetupDone,
                                  indicatorLabel: LocaleKeys.setup_required
                                      .tr(),
                                  onTap: () => context.router.push(
                                    OpeningHoursRoute(
                                      onWeekDaysChanged: (_) => context
                                          .read<ListsCubit>()
                                          .checkSalonSetupStatus(
                                            isWorkingHoursCompleted: true,
                                          ),
                                    ),
                                  ),
                                ),

                              // Financial reports access
                              PatternGridTile(
                                icon: Icons.bar_chart_rounded,
                                title: LocaleKeys.financial_reports.tr(),
                                onTap: () {
                                  // Track event and navigate to reports
                                  _eventSender?.addEvent(
                                    AnalyticsEvent(
                                      _eventTags.financialReportsClicked,
                                    ),
                                  );
                                  appRouter.push(const ReportsRoute());
                                },
                              ),

                              // Invoice templates quick access
                              if (canViewSettings)
                                PatternGridTile(
                                  title: LocaleKeys.invoice_templates_title
                                      .tr(),
                                  icon: Icons.description_outlined,
                                  onTap: () {
                                    context.router.push(
                                      const InvoiceTemplatesRoute(),
                                    );
                                  },
                                ),

                              // Ratings management
                              PatternGridTile(
                                icon: Icons.star_outline_rounded,
                                title: LocaleKeys.ratings.tr(),
                                onTap: () =>
                                    context.router.push(const RatingsRoute()),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Advanced
                      Padding(
                        padding: const EdgeInsetsDirectional.all(16),
                        child: Text(
                          LocaleKeys.advanced_features.tr(),
                          style: sectionTitleStyle,
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16),
                        child: Column(
                          spacing: 16,
                          children: <Widget>[
                            if (PermissionHelper.hasPermission(
                                  PermissionKey.manageCampaigns,
                                ) &&
                                FeatureControl.instance.isCampaignEnabled)
                              FeatureCard(
                                title: LocaleKeys.campaign_eid_title.tr(),
                                badgeLabel: LocaleKeys.setup_now.tr(),
                                image: Image.asset(
                                  AppStrings.eidCampaignIcon,
                                  width: 46,
                                ).image,
                                onTap: () =>
                                    context.router.push(const CampaignRoute()),
                              ),

                            if (PermissionHelper.hasPermission(
                              PermissionKey.viewPosDevices,
                            ))
                              FeatureCard(
                                title: LocaleKeys.pos_management.tr(),
                                badgeLabel: LocaleKeys.setup_now.tr(),
                                image: Image.asset(
                                  !context.isDarkMode
                                      ? (context.isRtl
                                            ? AppStrings.shareekPayArDarkImage
                                            : AppStrings.shareekPayEnDarkImage)
                                      : (context.isRtl
                                            ? AppStrings.shareekPayArImage
                                            : AppStrings.shareekPayEnImage),
                                  width: 46,
                                ).image,
                                onTap: () =>
                                    context.router.push(PosManagementRoute()),
                              ),

                            if (canViewSettings &&
                                isCustomSiteManagementEnabled)
                              FeatureCard(
                                image: Image.asset(
                                  AppStrings.websiteFeatureImage,
                                  width: 78,
                                  height: 78,
                                ).image,
                                title: LocaleKeys
                                    .reservation_website_management_title
                                    .tr(),
                                badgeLabel: LocaleKeys.customize_now.tr(),
                                onTap: () => context.router.push(
                                  const ReservationWebsiteManagementRoute(),
                                ),
                              ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: PatternGrid(
                          startWithTwo: false,
                          children: <Widget>[
                            //   PatternGridTile(
                            //     iconWidget: Center(
                            //       child: Image.asset(
                            //         context.isRtl
                            //             ? AppStrings.shareekPayArDarkImage
                            //             : AppStrings.shareekPayEnDarkImage,
                            //         width: 28,
                            //         height: 28,
                            //       ),
                            //     ),
                            //     title: LocaleKeys.pos_management.tr(),
                            //     onTap: () =>
                            //         context.router.push(PosManagementRoute()),
                            //   ),

                            // if (canViewSettings &&
                            //     isCustomSiteManagementEnabled)
                            //   PatternGridTile(
                            //     position: PatternGridTilePosition.last,
                            //     icon: FontAwesomeIcons.link,
                            //     title: LocaleKeys
                            //         .reservation_website_management_title
                            //         .tr(),
                            //     onTap: () => context.router.push(
                            //       const ReservationWebsiteManagementRoute(),
                            //     ),
                            //   ),
                            PatternGridTile(
                              icon: Icons.share_outlined,
                              iconColor: Colors.white,
                              backgroundColor: kBlackColor,
                              iconBackgroundColor: Colors.white.withValues(
                                alpha: 0.1,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.normal,
                                color: Colors.white,
                              ),
                              title: LocaleKeys.share_app_earn_reward.tr(),
                              onTap: () async =>
                                  appRouter.push(const InvitationRoute()),
                            ),
                          ],
                        ),
                      ),

                      // App settings inline (moved from AppSettingsView)
                      Padding(
                        padding: const EdgeInsetsDirectional.all(16),
                        child: Text(
                          LocaleKeys.app.tr(),
                          style: sectionTitleStyle,
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
                          builder:
                              (
                                BuildContext context,
                                AppSettingsState state,
                              ) => PatternGrid(
                                startWithTwo: false,
                                children: <Widget>[
                                  PatternGridTile(
                                    icon: Icons.language,
                                    title: LocaleKeys.app_language.tr(),
                                    trailing: LanguageSelectorWidget(
                                      selectedLanguageCode:
                                          state.userPreferences.language ??
                                          context.languageCode,
                                      onLanguageChanged: (String languageCode) {
                                        final String? oldValue =
                                            state.userPreferences.language;
                                        _trackSettingChange(
                                          settingType: 'language',
                                          oldValue: oldValue,
                                          newValue: languageCode,
                                          updateFn: () async {
                                            context
                                                .read<AppSettingsCubit>()
                                                .updateLanguage(
                                                  context,
                                                  languageCode,
                                                );
                                          },
                                        );
                                      },
                                    ),
                                  ),

                                  PatternGridTile(
                                    icon: Icons.access_time,
                                    title: LocaleKeys.time_format.tr(),
                                    trailing: ToggleButtons(
                                      constraints: toggleButtonConstraints,
                                      renderBorder: true,
                                      borderColor: colors.outline,
                                      selectedBorderColor: colors.primary,
                                      selectedColor: colors.onSelected,
                                      fillColor: Colors
                                          .transparent, // ToggleOption handles fill
                                      splashColor: colors.primary.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      onPressed: (int index) {
                                        final String oldValue =
                                            state.userPreferences.timeFormat;
                                        final String newValue = index == 0
                                            ? 'h:mm a'
                                            : 'HH:mm';
                                        _trackSettingChange(
                                          settingType: 'time_format',
                                          oldValue: oldValue,
                                          newValue: newValue,
                                          updateFn: () async {
                                            context
                                                .read<AppSettingsCubit>()
                                                .updateTimeFormat(
                                                  context,
                                                  newValue,
                                                );
                                          },
                                        );
                                      },
                                      isSelected: <bool>[
                                        state.userPreferences.timeFormat ==
                                            'h:mm a',
                                        state.userPreferences.timeFormat ==
                                            'HH:mm',
                                      ],
                                      children: <Widget>[
                                        ToggleOption(
                                          title: LocaleKeys.h_12.tr(),
                                          minWidth: 100.0,
                                          isSelected:
                                              state
                                                  .userPreferences
                                                  .timeFormat ==
                                              'h:mm a',
                                          borderRadius:
                                              const BorderRadiusDirectional.horizontal(
                                                start: Radius.circular(8),
                                              ),
                                        ),
                                        ToggleOption(
                                          title: LocaleKeys.h_24.tr(),
                                          minWidth: 100.0,
                                          isSelected:
                                              state
                                                  .userPreferences
                                                  .timeFormat ==
                                              'HH:mm',
                                          borderRadius:
                                              const BorderRadiusDirectional.horizontal(
                                                end: Radius.circular(8),
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  PatternGridTile(
                                    icon: Icons.date_range,
                                    title: LocaleKeys.date_format.tr(),
                                    trailing: SizedBox(
                                      width: 200,
                                      child: Material(
                                        child: DropdownButtonFormField<String>(
                                          isExpanded: true,
                                          initialValue:
                                              state.userPreferences.dateFormat,
                                          style: textStyles.bodyLarge.copyWith(
                                            color: colors.onSurface,
                                          ),
                                          icon: Icon(
                                            Icons.expand_more_outlined,
                                            color: colors.onSurface,
                                          ),
                                          decoration: kTimeTextFieldDecoration
                                              .copyWith(
                                                fillColor: colors.surface,
                                                prefixIcon: Icon(
                                                  Icons.calendar_today_outlined,
                                                  color: colors.onSurface,
                                                ),
                                                labelStyle:
                                                    textStyles.bodyLarge,
                                                disabledBorder:
                                                    dropDownDecoration,
                                                focusedBorder:
                                                    dropDownDecoration,
                                                border: dropDownDecoration,
                                                enabledBorder:
                                                    dropDownDecoration,
                                              ),
                                          onChanged: (String? newValue) {
                                            final String oldValue = state
                                                .userPreferences
                                                .dateFormat;
                                            final String actualNewValue =
                                                newValue ??
                                                kDefaultDateTimeFormat;
                                            _trackSettingChange(
                                              settingType: 'date_format',
                                              oldValue: oldValue,
                                              newValue: actualNewValue,
                                              updateFn: () async {
                                                context
                                                    .read<AppSettingsCubit>()
                                                    .updateDateFormat(
                                                      context,
                                                      actualNewValue,
                                                    );
                                              },
                                            );
                                          },
                                          items: kAvailableDateTimeFormats
                                              .map<DropdownMenuItem<String>>(
                                                (
                                                  String value,
                                                ) => DropdownMenuItem<String>(
                                                  value: value,
                                                  child: Text(
                                                    DateFormat(
                                                      value,
                                                      kEnLocale.languageCode,
                                                    ).format(DateTime.now()),
                                                    style: textStyles.bodyLarge,
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // UI mode (dark / light)
                                  PatternGridTile(
                                    icon: Icons.brightness_6,
                                    title: LocaleKeys.ui_mode.tr(),
                                    trailing: ThemeToggleButton(
                                      isDarkMode: state
                                          .userPreferences
                                          .isDarkModeEnabled,
                                      onToggle: (bool newValue) {
                                        _trackSettingChange(
                                          settingType: 'ui_mode',
                                          oldValue: !newValue,
                                          newValue: newValue,
                                          updateFn: () async {
                                            context
                                                .read<AppSettingsCubit>()
                                                .updateDarkMode(
                                                  context,
                                                  newValue,
                                                );
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                        ),
                      ),

                      // Feedback + Terms & Conditions + Contact Us + Help Center
                      Padding(
                        padding: const EdgeInsetsDirectional.all(16),
                        child: Text(
                          LocaleKeys.support_and_help.tr(),
                          style: sectionTitleStyle,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: PatternGrid(
                          startWithTwo: false,
                          children: <Widget>[
                            // Feedback tile
                            PatternGridTile(
                              iconWidget: Center(
                                child: SvgPicture.asset(
                                  AppStrings.suggestionsIcon,
                                  width: 18,
                                  height: 18,
                                ),
                              ),
                              title: LocaleKeys.suggestions_and_complaints.tr(),
                              onTap: () =>
                                  appRouter.push(const FeedbackRoute()),
                            ),
                            PatternGridTile(
                              iconWidget: Center(
                                child: SvgPicture.asset(
                                  AppStrings.contactUsIcon,
                                  width: 18,
                                  height: 18,
                                ),
                              ),
                              title: LocaleKeys.contact_us.tr(),
                              onTap: () async => launchUrl(
                                Uri.parse(AppStrings.whatsappContactUrl),
                                mode: LaunchMode.externalApplication,
                              ),
                            ),
                            PatternGridTile(
                              iconWidget: Center(
                                child: SvgPicture.asset(
                                  AppStrings.termsConditionsIcon,
                                  width: 18,
                                  height: 18,
                                ),
                              ),
                              title: LocaleKeys.terms_and_conditions.tr(),
                              onTap: () {
                                logger.i(
                                  'screen_name: ${globalAppRouter.currentPath}',
                                );
                                context.pushRoute(
                                  const TermsAndConditionsRoute(),
                                );
                              },
                            ),

                            if (_appFeaturesRepository.isHelpCenterEnabled)
                              PatternGridTile(
                                icon: Icons.help_outline,
                                title: LocaleKeys.help_center.tr(),
                                onTap: () =>
                                    context.pushRoute(HelpCenterRoute()),
                              ),

                            // if (flavor.isNotProduction)
                            //   PatternGridTile(
                            //     icon: FontAwesomeIcons.whatsapp,
                            //     title: LocaleKeys.shareek_whats.tr(),
                            //     onTap: () => context.pushRoute(
                            //       const ShareekWhatsRoute(),
                            //     ),
                            //   ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsetsDirectional.all(16),
                        child: Text(
                          LocaleKeys.the_account.tr(),
                          style: sectionTitleStyle,
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: PatternGrid(
                          children: <Widget>[
                            // Switch account
                            PatternGridTile(
                              icon: FontAwesomeIcons.userGroup,
                              title: LocaleKeys.switch_account.tr(),
                              onTap: () => isFunctionAccessible(context)
                                  ? appRouter.push(const SwitchAccountRoute())
                                  : null,
                            ),

                            if (EnvManagementService.instance.isEnabledForBuild)
                              PatternGridTile(
                                icon: Icons.tune,
                                title: 'Env Management',
                                onTap: () =>
                                    appRouter.push(const EnvManagementRoute()),
                              ),

                            // Sign out
                            PatternGridTile(
                              icon: Icons.logout_outlined,
                              title: LocaleKeys.sign_out.tr(),
                              danger: true,
                              onTap: () async {
                                final AppTextStyles textStyles = Theme.of(
                                  context,
                                ).extension<AppTextStyles>()!;
                                CustomBottomSheet.show(
                                  context
                                          .router
                                          .root
                                          .navigatorKey
                                          .currentContext ??
                                      context,
                                  title: LocaleKeys.logout_confirmation_title
                                      .tr(),
                                  height: 220,
                                  widget: (BuildContext sheetContext) => Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Text(
                                        LocaleKeys.logout_confirmation_message
                                            .tr(),
                                        style: textStyles.subTitle.copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                        softWrap: true,
                                        maxLines: 4,
                                      ),
                                      SafeArea(
                                        top: false,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: <Widget>[
                                            Expanded(
                                              child: ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: colors.error,
                                                  foregroundColor:
                                                      colors.surface,
                                                  side: BorderSide.none,
                                                ),
                                                onPressed: () async {
                                                  await context.router.root
                                                      .maybePop();
                                                  final BaseViewCubit?
                                                  baseViewCubit =
                                                      GetIt.I
                                                          .isRegistered<
                                                            BaseViewCubit
                                                          >()
                                                      ? GetIt.I<BaseViewCubit>()
                                                      : null;
                                                  baseViewCubit
                                                      ?.setSuppressExitConfirmation(
                                                        true,
                                                      );
                                                  if (GetIt.I
                                                      .isRegistered<
                                                        ReservationManagementCubit
                                                      >()) {
                                                    await GetIt.I
                                                        .unregister<
                                                          ReservationManagementCubit
                                                        >();
                                                  }
                                                  if (GetIt.I
                                                      .isRegistered<
                                                        OnInitialized
                                                      >()) {
                                                    await GetIt.I
                                                        .unregister<
                                                          OnInitialized
                                                        >();
                                                  }
                                                  final bool shouldSwitchUser =
                                                      isSwitchUserEnable;
                                                  try {
                                                    await appServices.signOut(
                                                      isLogoutPermanently:
                                                          !shouldSwitchUser,
                                                    );
                                                  } finally {
                                                    if (shouldSwitchUser) {
                                                      await appRouter.replaceAll(<
                                                        PageRouteInfo<dynamic>
                                                      >[
                                                        const SwitchAccountRoute(),
                                                      ]);
                                                    } else {
                                                      await appRouter
                                                          .replaceAll(<
                                                            PageRouteInfo<
                                                              dynamic
                                                            >
                                                          >[
                                                            OnboardingRoute(
                                                              isLoginMode: true,
                                                            ),
                                                          ]);
                                                    }
                                                    // Best-effort: if still alive, re-enable exit confirmation.
                                                    baseViewCubit
                                                        ?.setSuppressExitConfirmation(
                                                          false,
                                                        );
                                                  }
                                                },
                                                child: Text(
                                                  LocaleKeys.sign_out.tr(),
                                                ),
                                              ),
                                            ),
                                            kHorizontalSpace,
                                            Expanded(
                                              child: OutlinedButton(
                                                style: OutlinedButton.styleFrom(
                                                  side: BorderSide(
                                                    color: colors.onSurface,
                                                  ),
                                                  foregroundColor:
                                                      colors.onSurface,
                                                ),
                                                onPressed: () => context
                                                    .router
                                                    .root
                                                    .maybePop(),
                                                child: Text(
                                                  LocaleKeys.cancel.tr(),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      // App version
                      BlocBuilder<ListsCubit, ListsState>(
                        buildWhen: (ListsState previous, ListsState current) =>
                            previous.appVersion != current.appVersion,
                        builder: (BuildContext context, ListsState state) =>
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                spacing: 8,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  // App version title
                                  Text(
                                    LocaleKeys.app_version.tr(),
                                    style: versionTitleStyle,
                                  ),

                                  // App version from state
                                  if (state.appVersion != null)
                                    Text(
                                      state.appVersion ?? 'N/A',
                                      style: versionTitleStyle,
                                      textDirection: TextDirection.ltr,
                                    ),
                                ],
                              ),
                            ),
                      ),

                      if (flavor.isNotProduction)
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'User Data: ',
                                  style: textStyles.title.copyWith(
                                    fontSize: 20,
                                  ),
                                ),
                                kVerticalSpace,
                                SelectableText(
                                  user
                                      .toJson()
                                      .entries
                                      .map(
                                        (MapEntry<String, dynamic> e) =>
                                            '${e.key}: ${e.value}',
                                      )
                                      .join('\n'),
                                  textDirection: TextDirection.ltr,
                                  style: textStyles.subTitle.copyWith(
                                    fontSize: 16,
                                  ),
                                ),
                                kVerticalSpace,
                                kVerticalSpace,
                                Text(
                                  'Salon Data: ',
                                  style: textStyles.title.copyWith(
                                    fontSize: 20,
                                  ),
                                ),
                                kVerticalSpace,
                                SelectableText(
                                  salon
                                      .toJson()
                                      .entries
                                      .map(
                                        (MapEntry<String, dynamic> e) =>
                                            '${e.key}: ${e.value}',
                                      )
                                      .join('\n'),
                                  textDirection: TextDirection.ltr,
                                  style: textStyles.subTitle.copyWith(
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
