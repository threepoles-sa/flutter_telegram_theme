import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/app_features_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/app_settings/cubit/app_settings_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/presentation/ui/widgets/invitation_content.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/routes/deep_links.dart';
import 'package:salon_template/widgets/gradient_background.dart';
import 'package:salon_template/widgets/pattern_grid.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/on_initialized.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/subscription_record.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/CustomListTile.dart';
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
          child: BlocSelector<UserSettingsCubit, UserSettingsState, String>(
            selector: (UserSettingsState state) =>
                state.userPreferences.dateFormat,
            builder: (BuildContext context, String dateFormat) => BlocBuilder<ListsCubit, ListsState>(
              builder: (BuildContext context, ListsState state) {
                final User user = state.user;
                final Salon salon = state.salon;
                final List<UserRole> userRoles = user.roles;
                final UserRole? userRole = userRoles.isNotEmpty
                    ? userRoles.first
                    : null;
                final SubscriptionRecord? subscriptionRecord =
                    salon.subscription;

                return ListView(
                  padding: const EdgeInsets.only(top: 20, bottom: 60),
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
                      image: CachedNetworkImageProvider(user.imgUrl ?? ''),
                      title: Expanded(
                        child: Row(
                          spacing: 8,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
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

                            // User role
                            // Role display — reactive if AvailableRolesCubit is registered
                            BlocBuilder<
                              AvailableRolesCubit,
                              AvailableRolesState
                            >(
                              builder:
                                  (BuildContext ctx, AvailableRolesState st) {
                                    final UserRole? roleDef = ctx
                                        .read<AvailableRolesCubit>()
                                        .getRoleByName(userRole?.value ?? '');
                                    return Row(
                                      spacing: 4,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: <Widget>[
                                        Icon(
                                          roleDef?.icon ?? userRole?.icon,
                                          size: 16,
                                          color: theme.primaryColor,
                                        ),
                                        Text(
                                          roleDef?.name != null
                                              ? roleDef!.name.tr()
                                              : (userRole?.value ==
                                                        'super-admin'
                                                    ? LocaleKeys.owner.tr()
                                                    : (userRole?.name.tr() ??
                                                          '')),
                                          style: textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w500,
                                            color: kDarkWhiteColor400,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                            ),
                          ],
                        ),
                      ),
                      subTitle1: Text(
                        (user.fullPhoneNumber).formatPhoneNumber,
                        textDirection: TextDirection.ltr,
                      ),
                      subTitle2: Column(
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
                        ],
                      ),
                    ),

                    // - Completed setup if the user is owner and the setup isn't completed
                    PermissionHelper.hasPermission(PermissionKey.createService)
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
                                  : _CompactSetupCard(
                                      progressPercentage: progressPercentage,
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
                                      textTheme: textTheme,
                                    );
                            },
                          )
                        : kEmptyWidget,

                    // Main title
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 30.0,
                        bottom: 12,
                        start: 16,
                      ),
                      child: Text(
                        LocaleKeys.main.tr(),
                        style: textTheme.bodyLarge?.copyWith(
                          color: kDarkWhiteColor400,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: PatternGrid(
                        children: <Widget>[
                          PatternGridTile(
                            icon: Icons.person_2_outlined,
                            title: LocaleKeys.account_data.tr(),
                            onTap: () async => appRouter.push(
                              AccountInformationRoute(
                                onUpdated:
                                    (User? updatedUser, Salon? updatedSalon) {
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
                            icon: Icons.settings_outlined,
                            title: LocaleKeys.app_settings.tr(),
                            onTap: () =>
                                appRouter.push(const AppSettingsRoute()),
                          ),
                          if (PermissionHelper.hasPermission(
                            PermissionKey.viewSalonSettings,
                          ))
                            PatternGridTile(
                              icon: Icons.storefront_outlined,
                              title: LocaleKeys.salon_settings.tr(),
                              onTap: () =>
                                  appRouter.push(const SalonSettingsRoute()),
                            ),
                          // Feedback tile
                          PatternGridTile(
                            icon: Icons.feedback_outlined,
                            title: LocaleKeys.suggestions_and_complaints.tr(),
                            onTap: () => appRouter.push(const FeedbackRoute()),
                          ),
                          // Specialists management moved from Salon Settings
                          if (PermissionHelper.hasPermission(
                            PermissionKey.viewTeam,
                          ))
                            PatternGridTile(
                              key: context.read<ListsCubit>().specialistsKey,
                              icon: Icons.person_add_alt_1_outlined,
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
                              icon: Icons.account_balance_wallet_outlined,
                              title: LocaleKeys.contracts_record.tr(),
                              onTap: () => appRouter.push(
                                FinancialHistoryRoute(
                                  specialistId: user.id ?? '',
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Quick Login + Share App
                    Padding(
                      padding: const EdgeInsetsDirectional.all(16),
                      child: Text(
                        LocaleKeys.quick_actions.tr(),
                        style: textTheme.bodyLarge?.copyWith(
                          color: kDarkWhiteColor400,
                          fontWeight: FontWeight.w600,
                        ),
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
                                final UserPreferences userPreferences =
                                    GetIt.I<UserSettingsCubit>()
                                        .state
                                        .userPreferences;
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
                                                        shape: BoxShape.circle,
                                                      ),
                                                ),
                                            textBuilder: (bool value) =>
                                                const SizedBox.shrink(),
                                            loading: st.requestStatus.isLoading,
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
                            icon: Icons.share_outlined,
                            iconColor: kBlackColor,
                            backgroundColor: kBlackColor,
                            iconBackgroundColor: kWhiteColor,
                            trailingIconColor: kWhiteColor,
                            textStyle: textTheme.titleMedium?.copyWith(
                              color: kWhiteColor,
                            ),
                            title: LocaleKeys.share_app_earn_reward.tr(),
                            onTap: () async {
                              CustomBottomSheet.show(
                                globalAppRouter
                                        .root
                                        .navigatorKey
                                        .currentContext ??
                                    context,
                                height: 700,
                                title: LocaleKeys.share_app.tr(),
                                widget: (BuildContext context) =>
                                    const InvitationContent(iconSize: 150),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    // Terms & Conditions + Contact Us + Help Center
                    Padding(
                      padding: const EdgeInsetsDirectional.all(16),
                      child: Text(
                        LocaleKeys.support_and_help.tr(),
                        style: textTheme.bodyLarge?.copyWith(
                          color: kDarkWhiteColor400,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: PatternGrid(
                        startWithTwo: false,
                        children: <Widget>[
                          PatternGridTile(
                            icon: Icons.call_outlined,
                            title: LocaleKeys.contact_us.tr(),
                            onTap: () async => launchUrl(
                              Uri.parse(AppStrings.whatsappContactUrl),
                              mode: LaunchMode.externalApplication,
                            ),
                          ),
                          PatternGridTile(
                            icon: Icons.gavel,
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
                              onTap: () => context.pushRoute(HelpCenterRoute()),
                            ),
                          PatternGridTile(
                            icon: Icons.info_outline,
                            title: LocaleKeys.shareek_whats.tr(),
                            onTap: () => context.pushRoute(
                              ShareekWhatsRoute(),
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
                        style: textTheme.bodyLarge?.copyWith(
                          color: kDarkWhiteColor400,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: PatternGrid(
                        startWithTwo: false,
                        children: <Widget>[
                          PatternGridTile(
                            icon: Icons.swap_horiz_outlined,
                            title: LocaleKeys.switch_account.tr(),
                            onTap: () => isFunctionAccessible(context)
                                ? appRouter.push(const SwitchAccountRoute())
                                : null,
                          ),
                          PatternGridTile(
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                                context.router.root.maybePop();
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
                                                await appServices
                                                    .signOut(
                                                      isLogoutPermanently:
                                                          !isSwitchUserEnable,
                                                    )
                                                    .then(
                                                      (value) async =>
                                                          isSwitchUserEnable
                                                          ? await appRouter
                                                                .replaceNamed(
                                                                  '/${DeepLinks.switchAccount}',
                                                                )
                                                          : await appRouter.replace(
                                                              const LoginRoute(),
                                                            ),
                                                    );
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
                              Text('User Data: ', style: textTheme.titleLarge),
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
                              Text('Salon Data: ', style: textTheme.titleLarge),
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
            ),
          ),
        ),
      ),
    );
  }
}

// Segmented progress bar (three contiguous pills) ---------------------------
class _SetupSegmentsRow extends StatelessWidget {
  const _SetupSegmentsRow({
    required this.isSpecialistsCompleted,
    required this.isServicesCompleted,
    required this.isWorkingHoursCompleted,
    this.showLabelsBelow = false,
    this.makeAllSegmentsFullyRounded = false,
  });

  final bool isSpecialistsCompleted;
  final bool isServicesCompleted;
  final bool isWorkingHoursCompleted;
  final bool showLabelsBelow;
  final bool makeAllSegmentsFullyRounded;

  @override
  Widget build(BuildContext context) {
    final bool isRtl = context.isRtl;
    List<_SegmentMeta> metas = <_SegmentMeta>[
      _SegmentMeta(LocaleKeys.team.tr(), isSpecialistsCompleted),
      _SegmentMeta(LocaleKeys.services.tr(), isServicesCompleted),
      _SegmentMeta(LocaleKeys.working_hours.tr(), isWorkingHoursCompleted),
    ];

    metas.sort((final _SegmentMeta a, final _SegmentMeta b) {
      if (a.done == b.done) return 0;
      return a.done ? -1 : 1; // completed first
    });

    // Build seamless segments: use a Stack with positioned overlay to avoid visible white gaps.
    final BorderRadius baseRadius = BorderRadius.circular(12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double totalWidth = constraints.maxWidth;
            const double gap = 2; // white gap width
            final double adjustedWidth =
                (totalWidth - gap * (metas.length - 1)) / metas.length;
            return Container(
              height: 14,
              color: kTransparent, // background forms the gap color
              child: Stack(
                children: <Widget>[
                  for (int i = 0; i < metas.length; i++)
                    AnimatedPositioned(
                      key: ValueKey<String>('seg_$i-${metas[i].done}'),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      left: isRtl ? null : i * (adjustedWidth + gap),
                      right: isRtl ? i * (adjustedWidth + gap) : null,
                      width: adjustedWidth,
                      top: 0,
                      height: 14,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        decoration: BoxDecoration(
                          color: metas[i].done ? kDarkGreenColor : kYellow,
                          borderRadius: makeAllSegmentsFullyRounded
                              ? baseRadius
                              : BorderRadius.only(
                                  topLeft: i == 0
                                      ? baseRadius.topLeft
                                      : Radius.zero,
                                  bottomLeft: i == 0
                                      ? baseRadius.bottomLeft
                                      : Radius.zero,
                                  topRight: i == metas.length - 1
                                      ? baseRadius.topRight
                                      : Radius.zero,
                                  bottomRight: i == metas.length - 1
                                      ? baseRadius.bottomRight
                                      : Radius.zero,
                                ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        if (showLabelsBelow) ...<Widget>[
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              for (final _SegmentMeta m in metas)
                Expanded(
                  child: Text(
                    m.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: m.done ? kDarkGreenColor : kYellow,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SegmentMeta {
  const _SegmentMeta(this.label, this.done);
  final String label;
  final bool done;
}

class _CompactSetupCard extends StatelessWidget {
  const _CompactSetupCard({
    required this.progressPercentage,
    required this.onTap,
    required this.isSpecialistsCompleted,
    required this.isServicesCompleted,
    required this.isWorkingHoursCompleted,
    required this.textTheme,
  });

  final double progressPercentage;
  final VoidCallback onTap;
  final bool isSpecialistsCompleted;
  final bool isServicesCompleted;
  final bool isWorkingHoursCompleted;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final int completed = progressPercentage.toInt();
    final double percent =
        progressPercentage / 3; // kept for percentage badge only

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kWhiteColor100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kWhiteColor200, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    LocaleKeys.complete_your_data.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: kBlackColor,
                    ),
                  ),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: onTap,
                  icon: Icon(
                    completed == 3
                        ? Icons.remove_red_eye_outlined
                        : Icons.edit_outlined,
                    size: 24,
                    color: kPrimaryColor,
                  ),
                  label: Text(
                    completed == 3
                        ? LocaleKeys.completed.tr()
                        : LocaleKeys.complete.tr(),
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: kPrimaryColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withOpacity(.08),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        '${(percent * 100).toStringAsFixed(0)}%',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: kPrimaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SetupSegmentsRow(
                    isSpecialistsCompleted: isSpecialistsCompleted,
                    isServicesCompleted: isServicesCompleted,
                    isWorkingHoursCompleted: isWorkingHoursCompleted,
                    showLabelsBelow: true,
                    makeAllSegmentsFullyRounded: true,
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
