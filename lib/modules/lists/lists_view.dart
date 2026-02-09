import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/app_features_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/base_view/cubit/base_view_cubit.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/app_settings/cubit/app_settings_cubit.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/feature_control.dart';
import 'package:salon_template/widgets/compact_setup_card.dart';
import 'package:salon_template/widgets/gradient_background.dart';
import 'package:salon_template/widgets/pattern_grid.dart';
import 'package:salon_template/widgets/role_chips.dart';
import 'package:banner_widget/banner_widget.dart';
import 'package:salon_template/widgets/platform_message_card.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/on_initialized.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/subscription_record.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/CustomListTile.dart';
import 'package:super_animations/super_animations.dart';

import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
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

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final TextStyle? versionTitleStyle = textTheme.bodyLarge?.copyWith(
      color: kDarkWhiteColor500,
    );
    // Unified style for section titles used throughout this view
    final TextStyle sectionTitleStyle = const TextStyle(fontSize: 16);
    final StackRouter appRouter = context.appRouter;

    return GradientBackground(
      color: kPrimaryColor.withAlpha(100),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(LocaleKeys.settings.tr()),
          backgroundColor: Colors.transparent,
        ),
        body: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<ListsCubit>(
              create: (BuildContext context) {
                final ListsCubit cubit = ListsCubit(
                  user: user,
                  salon: salon,
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                );

                if (GetIt.I.isRegistered<ListsCubit>()) {
                  // Unregister the previous instance
                  GetIt.I.unregister<ListsCubit>();
                }
                // Register the new instance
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

                  return ListView(
                    padding: const EdgeInsets.only(top: 20, bottom: 60),
                    physics: const BouncingScrollPhysics(),
                    children: <Widget>[
                      // User image
                      CustomListTile(
                        backgroundColor: kWhiteColor.withAlpha(100),
                        selectable: false,
                        leadingHeight: 100,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        image: user.imgUrl.isBlank
                            ? kPersonPlaceholder.image
                            : CachedNetworkImageProvider(user.imgUrl ?? ''),
                        title: Expanded(
                          child: Text(
                            user.name,
                            softWrap: true,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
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
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: kDarkWhiteColor400,
                                    ),
                                  )
                                : kEmptyWidget,

                            Text('${LocaleKeys.salon.tr()}: ${salon.name}'),
                            // User role
                            // Role display — reactive if AvailableRolesCubit is registered
                            RoleChips(roles: user.roles),
                          ],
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
                                            appRouter.push(
                                              const SalonSettingsRoute(),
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
                            if (userPreferences.showSupportTeamCard)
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
                              showIndicators: true,
                              autoPlay: bannerResources.length > 1,
                              autoPlayDuration: const Duration(seconds: 10),
                              indicatorPosition: IndicatorPosition.belowCenter,
                              indicatorPadding: const EdgeInsets.only(
                                bottom: 0,
                              ),
                              indicatorActiveColor: Theme.of(
                                ctx,
                              ).colorScheme.onTertiary,
                              indicatorInactiveColor: Theme.of(ctx)
                                  .colorScheme
                                  .tertiaryContainer
                                  .withValues(alpha: 0.53),
                            ),
                          );
                        },
                      ),

                      // Main title
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          top: 20,
                          bottom: 12,
                          start: 16,
                        ),
                        child: Text(
                          LocaleKeys.main.tr(),
                          style: sectionTitleStyle,
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: PatternGrid(
                          children: <Widget>[
                            PatternGridTile(
                              position: PatternGridTilePosition.first,
                              icon: Icons.person_2_outlined,
                              title: LocaleKeys.account_data.tr(),
                              onTap: () async => appRouter.push(
                                AccountInformationRoute(
                                  onUpdated: (User? updatedUser, Salon? updatedSalon) {
                                    if (updatedUser != null) {
                                      // ignore: use_build_context_synchronously
                                      context.read<ListsCubit>().updateUser(
                                        updatedUser,
                                      );
                                    }
                                    if (updatedSalon != null) {
                                      // ignore: use_build_context_synchronously
                                      context.read<ListsCubit>().updateSalon(
                                        updatedSalon,
                                      );
                                    }
                                  },
                                ),
                              ),
                            ),
                            PatternGridTile(
                              position: PatternGridTilePosition.middle,
                              icon: Icons.settings_outlined,
                              title: LocaleKeys.app_settings.tr(),
                              onTap: () =>
                                  appRouter.push(const AppSettingsRoute()),
                            ),
                            if (PermissionHelper.hasPermission(
                              PermissionKey.viewSalonSettings,
                            ))
                              PatternGridTile(
                                position: PatternGridTilePosition.middle,
                                iconWidget: Center(
                                  child: SvgPicture.asset(
                                    AppStrings.mapBeautySalonIcon,
                                    width: 18,
                                    height: 18,
                                  ),
                                ),
                                title: LocaleKeys.salon_settings.tr(),
                                onTap: () =>
                                    appRouter.push(const SalonSettingsRoute()),
                              ),
                            // Specialists management moved from Salon Settings
                            if (PermissionHelper.hasPermission(
                              PermissionKey.viewTeam,
                            ))
                              PatternGridTile(
                                position: PatternGridTilePosition.middle,
                                key: context.read<ListsCubit>().specialistsKey,
                                iconWidget: Center(
                                  child: SvgPicture.asset(
                                    AppStrings.groupIcon,
                                    width: 18,
                                    height: 18,
                                  ),
                                ),
                                title: LocaleKeys.team.tr(),
                                showIndicator:
                                    !state.isSpecialistsCompleted &&
                                    !state.isSalonSetupDone,
                                indicatorLabel: LocaleKeys.setup_required.tr(),
                                onTap: () => appRouter.push(
                                  SpecialistsManagementRoute(
                                    onSpecialistAdded: () => context
                                        .read<ListsCubit>()
                                        .checkSalonSetupStatus(
                                          isSpecialistsCompleted: true,
                                        ),
                                  ),
                                ),
                              ),
                            if (PermissionHelper.hasPermission(
                              PermissionKey.viewTeamContracts,
                            ))
                              PatternGridTile(
                                position: PatternGridTilePosition.middle,
                                icon: Icons.account_balance_wallet_outlined,
                                title: LocaleKeys.contracts_record.tr(),
                                onTap: () =>
                                    appRouter.push(FinancialHistoryRoute()),
                              ),
                            // Feedback tile
                            PatternGridTile(
                              position: PatternGridTilePosition.last,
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
                          ],
                        ),
                      ),

                      // Quick Login + Share App
                      Padding(
                        padding: const EdgeInsetsDirectional.all(16),
                        child: Text(
                          LocaleKeys.quick_actions.tr(),
                          style: sectionTitleStyle,
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: PatternGrid(
                          startWithTwo: false,
                          children: <Widget>[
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
                                      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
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
                                          final bool isQuickLoginEnabled = st
                                              .authSettings
                                              .isQuickLoginEnabled(
                                                !kIsWeb
                                                    ? (user.phoneNumber ?? '')
                                                    : '',
                                              );
                                          return PatternGridTile(
                                            position:
                                                PatternGridTilePosition.first,
                                            icon: Icons.fingerprint,
                                            title: LocaleKeys.enable_quick_login
                                                .tr(),
                                            onTap: () async {
                                              if (st.requestStatus.isLoading ||
                                                  isQuickLoginEnabled) {
                                                return;
                                              }
                                              await _updateQuickLogin(
                                                context: ctx,
                                                cubit: ctx
                                                    .read<AppSettingsCubit>(),
                                                newValue: !isQuickLoginEnabled,
                                                phone: !kIsWeb
                                                    ? (user.phoneNumber ?? '')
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
                                              indicatorSize: const Size(32, 32),
                                              style: ToggleStyle(
                                                borderColor: Colors.transparent,
                                                backgroundColor:
                                                    isQuickLoginEnabled
                                                    ? kPrimaryColor.withOpacity(
                                                        0.2,
                                                      )
                                                    : kDarkWhiteColor400
                                                          .withOpacity(0.2),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                      Radius.circular(32.0),
                                                    ),
                                                boxShadow: <BoxShadow>[
                                                  BoxShadow(
                                                    color: isQuickLoginEnabled
                                                        ? kPrimaryColor
                                                              .withOpacity(0.3)
                                                        : kDarkWhiteColor400
                                                              .withOpacity(0.2),
                                                    spreadRadius: 0,
                                                    blurRadius: 3,
                                                    offset: const Offset(0, 1),
                                                  ),
                                                ],
                                              ),
                                              styleBuilder: (bool value) =>
                                                  ToggleStyle(
                                                    indicatorColor: value
                                                        ? kPrimaryColor
                                                        : kDarkWhiteColor400,
                                                    backgroundColor: value
                                                        ? kPrimaryColor
                                                        : kDarkWhiteColor400,
                                                  ),
                                              iconBuilder: (bool value) =>
                                                  Container(
                                                    width: 24,
                                                    height: 24,
                                                    decoration:
                                                        const BoxDecoration(
                                                          color: kWhiteColor,
                                                          shape:
                                                              BoxShape.circle,
                                                        ),
                                                  ),
                                              textBuilder: (bool value) =>
                                                  const SizedBox.shrink(),
                                              loading:
                                                  st.requestStatus.isLoading,
                                              loadingIconBuilder:
                                                  (
                                                    BuildContext context,
                                                    DetailedGlobalToggleProperties<
                                                      bool
                                                    >
                                                    global,
                                                  ) => const Padding(
                                                    padding: EdgeInsets.all(6),
                                                    child:
                                                        CircularProgressIndicator(
                                                          color: kWhiteColor,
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
                            PatternGridTile(
                              position: PatternGridTilePosition.last,
                              icon: Icons.share_outlined,
                              iconColor: kWhiteColor100,
                              backgroundColor: kBlackColor,
                              iconBackgroundColor: kLightGrayF2.withValues(
                                alpha: 0.22,
                              ),
                              // trailingIconColor: kWhiteColor,
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.normal,
                                color: kWhiteColor,
                              ),
                              title: LocaleKeys.share_app_earn_reward.tr(),
                              onTap: () async =>
                                  appRouter.push(const InvitationRoute()),
                            ),
                          ],
                        ),
                      ),

                      // Terms & Conditions + Contact Us + Help Center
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
                            PatternGridTile(
                              position: PatternGridTilePosition.first,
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
                              position: PatternGridTilePosition.middle,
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
                                position: PatternGridTilePosition.middle,
                                icon: Icons.help_outline,
                                title: LocaleKeys.help_center.tr(),
                                onTap: () =>
                                    context.pushRoute(HelpCenterRoute()),
                              ),

                            if (flavor.isNotProduction)
                              PatternGridTile(
                                position: PatternGridTilePosition.last,
                                icon: FontAwesomeIcons.whatsapp,
                                title: LocaleKeys.shareek_whats.tr(),
                                onTap: () => context.pushRoute(
                                  const ShareekWhatsRoute(),
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Switch Account + Logout
                      Padding(
                        padding: const EdgeInsetsDirectional.all(16),
                        child: Text(
                          LocaleKeys.account_management.tr(),
                          style: sectionTitleStyle,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: PatternGrid(
                          startWithTwo: false,
                          children: <Widget>[
                            PatternGridTile(
                              position: PatternGridTilePosition.first,
                              iconWidget: Center(
                                child: SvgPicture.asset(
                                  AppStrings.switchIcon,
                                  width: 13,
                                  height: 13,
                                ),
                              ),
                              title: LocaleKeys.switch_account.tr(),
                              onTap: () => isFunctionAccessible(context)
                                  ? appRouter.push(const SwitchAccountRoute())
                                  : null,
                            ),
                            PatternGridTile(
                              position: PatternGridTilePosition.last,
                              icon: Icons.logout_outlined,
                              title: LocaleKeys.sign_out.tr(),
                              danger: true,
                              onTap: () async {
                                final TextTheme textTheme = Theme.of(
                                  context,
                                ).textTheme;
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
                                        style: textTheme.titleLarge,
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
                                                  backgroundColor: kRedColor,
                                                  foregroundColor: kWhiteColor,
                                                  side: BorderSide.none,
                                                ),
                                                onPressed: () async {
                                                  context.router.root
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
                                              child: ElevatedButton(
                                                style:
                                                    kElevatedOutlinedButtonTheme,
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
                                  style: textTheme.titleLarge,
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
                                  style: textTheme.titleMedium,
                                ),
                                kVerticalSpace,
                                kVerticalSpace,
                                Text(
                                  'Salon Data: ',
                                  style: textTheme.titleLarge,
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
                                  style: textTheme.titleMedium,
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
