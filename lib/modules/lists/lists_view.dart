import 'package:app_settings/app_settings.dart' as os_settings;
import 'package:auto_route/auto_route.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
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
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/CustomListTile.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/helper/bio_auth.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class ListsView extends StatelessWidget {
  final AppServices appServices = GetIt.I.get<AppServices>();
  late final User user;
  late final Salon salon;
  late final bool isUserSpecialist;
  late final bool isUserAdmin;
  late final bool isSwitchUserEnable;

  ListsView({super.key}) {
    user = appServices.user ?? kNullUser;
    salon = appServices.salon ?? kNullSalon;
    isUserSpecialist = user.role.isSpecialist;
    isUserAdmin = user.role.isAdmin;
    isSwitchUserEnable = appServices.authSettings?.isSwitchUserEnable ?? false;
  }

  final BiometricAuthHelper _bioAuth = BiometricAuthHelper();
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;

  Future<void> _updateQuickLogin({
    required BuildContext context,
    required AppSettingsCubit cubit,
    required bool newValue,
    required String phone,
  }) async {
    final bool oldValue = cubit.state.authSettings.isQuickLoginEnabled(phone);
    if (newValue) {
      final bool isDeviceSupported = await _bioAuth.isDeviceSupported;
      if (isDeviceSupported) {
        final bool authorized = await _bioAuth.isAuthorizedToLogin();
        if (!context.mounted) {
          return;
        }
        if (authorized) {
          await cubit.updateQuickLoginStatus(true).then((String? error) {
            if (!context.mounted) {
              return;
            }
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
          context.showWarningSnackBar(
            message: LocaleKeys.the_auth_process_was_not_completed.tr(),
          );
        }
      } else {
        if (!context.mounted) {
          return;
        }
        CustomSnackBar.warning(
          context,
          message: LocaleKeys.your_device_not_enabled_locking_security.tr(),
          actionText: LocaleKeys.enable.tr(),
          onPressed: () {
            os_settings.AppSettings.openAppSettings(
              type: os_settings.AppSettingsType.lockAndPassword,
            );
          },
        );
      }
    } else {
      await cubit.updateQuickLoginStatus(false).then((String? error) {
        if (!context.mounted) {
          return;
        }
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
    final TextTheme textTheme = context.textTheme;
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
          ],
          child: BlocSelector<UserSettingsCubit, UserSettingsState, String>(
            selector: (UserSettingsState state) =>
                state.userPreferences.dateFormat,
            builder: (BuildContext context, String dateFormat) => BlocBuilder<ListsCubit, ListsState>(
              builder: (BuildContext context, ListsState state) {
                final User user = state.user;
                final Salon salon = state.salon;
                final UserRole userRole = user.role;
                final SubscriptionRecord? subscriptionRecord =
                    salon.subscription;

                return ListView(
                  padding: const EdgeInsets.only(top: 20, bottom: 60),
                  children: <Widget>[
                    // 2- User image
                    CustomListTile(
                      backgroundColor: kWhiteColor.withAlpha(100),
                      selectable: false,
                      leadingHeight: 100,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      image: isUserAdmin
                          ? salon.imagePath.isBlank
                                ? kPersonPlaceholder.image
                                : CachedNetworkImageProvider(
                                    salon.imagePath ?? '',
                                  )
                          : user.imgUrl.isBlank
                          ? kPersonPlaceholder.image
                          : CachedNetworkImageProvider(user.imgUrl ?? ''),
                      title: Expanded(
                        child: Row(
                          spacing: 8,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                isUserAdmin ? salon.name : user.name,
                                softWrap: true,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                            // User role
                            Row(
                              spacing: 4,
                              children: <Widget>[
                                Image.asset(
                                  userRole.isAdmin
                                      ? AppStrings.ownerIcon
                                      : AppStrings.supervisorIcon,
                                  height: 10,
                                  width: 10,
                                ),
                                Text(
                                  userRole.isAdmin
                                      ? LocaleKeys.owner.tr()
                                      : userRole.name.tr(),
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: kDarkWhiteColor400,
                                  ),
                                ),
                              ],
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
                          subscriptionRecord != null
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
                    !isUserSpecialist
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
                                  : Container(
                                      margin: const EdgeInsets.all(20),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: kWhiteColor100,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: kWhiteColor200,
                                          width: 1,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: <Widget>[
                                              Expanded(
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: <Widget>[
                                                    // Title
                                                    Flexible(
                                                      child: AutoSizeText(
                                                        LocaleKeys
                                                            .complete_your_data
                                                            .tr(),
                                                        maxLines: 3,
                                                        style: textTheme
                                                            .headlineSmall
                                                            ?.copyWith(
                                                              color:
                                                                  kBlackColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                      ),
                                                    ),

                                                    // Description
                                                    Flexible(
                                                      child: AutoSizeText(
                                                        LocaleKeys
                                                            .complete_your_data_to_improve_your_experience
                                                            .tr(),
                                                        maxLines: 3,
                                                        style: textTheme
                                                            .bodyLarge
                                                            ?.copyWith(
                                                              color:
                                                                  kDarkWhiteColor500,
                                                            ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              // Completing data button
                                              GestureDetector(
                                                behavior:
                                                    HitTestBehavior.opaque,
                                                onTap: () => appRouter.push(
                                                  const SalonSettingsRoute(),
                                                ),
                                                child: RichText(
                                                  text: TextSpan(
                                                    children: <InlineSpan>[
                                                      const WidgetSpan(
                                                        child: Padding(
                                                          padding:
                                                              EdgeInsetsDirectional.only(
                                                                end: 8,
                                                              ),
                                                          child: Icon(
                                                            Icons.edit_outlined,
                                                            color:
                                                                kPrimaryColor,
                                                          ),
                                                        ),
                                                      ),
                                                      TextSpan(
                                                        text: LocaleKeys
                                                            .completing
                                                            .tr(),
                                                        style: textTheme
                                                            .titleLarge
                                                            ?.copyWith(
                                                              color:
                                                                  kPrimaryColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          kVerticalSpace,

                                          // Progress bar
                                          Row(
                                            children: <Widget>[
                                              // Percentage text
                                              Text(
                                                '${(progressPercentage / 3 * 100).toStringAsFixed(0)}%',
                                                style: textTheme.titleLarge
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                              ),
                                              kHorizontalSpace,

                                              Expanded(
                                                child: LinearProgressIndicator(
                                                  backgroundColor: kWhiteColor,
                                                  valueColor:
                                                      const AlwaysStoppedAnimation<
                                                        Color
                                                      >(kPrimaryColor),
                                                  minHeight: 10,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        100,
                                                      ),
                                                  value: progressPercentage / 3,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                            },
                          )
                        : kEmptyWidget,

                    // 5- Main title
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
                        ),
                      ),
                    ),

                    // 6- Grid pattern for key sections (2 items row then 1 full width repeating)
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
                          PatternGridTile(
                            icon: Icons.storefront_outlined,
                            title: LocaleKeys.salon_settings.tr(),
                            onTap: () =>
                                appRouter.push(const SalonSettingsRoute()),
                          ),
                          if (!user.role.isAdmin)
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

                    // 9- Other title
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: 30.0,
                        bottom: 12,
                        start: 16,
                      ),
                      child: Text(
                        LocaleKeys.other_k.tr(),
                        style: textTheme.bodyLarge?.copyWith(
                          color: kDarkWhiteColor400,
                        ),
                      ),
                    ),

                    // 10- Other list redesigned as grid tiles
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: PatternGrid(
                        startWithTwo: false,
                        children: <Widget>[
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
                                            p.authSettings != n.authSettings ||
                                            p.requestStatus != n.requestStatus,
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
                                        trailing: AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 250,
                                          ),
                                          child: st.requestStatus.isLoading
                                              ? SizedBox(
                                                  key: const Key(
                                                    'quick_login_loading_inline',
                                                  ),
                                                  width: 28,
                                                  height: 28,
                                                  child:
                                                      LoadingAnimationWidget.discreteCircle(
                                                        size: 28,
                                                        color: Theme.of(
                                                          ctx,
                                                        ).primaryColor,
                                                        secondRingColor:
                                                            kOrangeColor,
                                                        thirdRingColor:
                                                            kBlueColor,
                                                      ),
                                                )
                                              : Switch(
                                                  key: const Key(
                                                    'quick_login_switch_lists',
                                                  ),
                                                  value: isQuickLoginEnabled,
                                                  onChanged: (bool v) async {
                                                    await _updateQuickLogin(
                                                      context: ctx,
                                                      cubit: ctx
                                                          .read<
                                                            AppSettingsCubit
                                                          >(),
                                                      newValue: v,
                                                      phone: !kIsWeb
                                                          ? (user.phoneNumber ??
                                                                '')
                                                          : '',
                                                    );
                                                  },
                                                ),
                                        ),
                                      );
                                    },
                                  ),
                            ),
                          ),
                          PatternGridTile(
                            icon: Icons.gavel,
                            title: LocaleKeys.terms_and_conditions.tr(),
                            onTap: () => context.pushRoute(
                              const TermsAndConditionsRoute(),
                            ),
                          ),
                          PatternGridTile(
                            icon: Icons.call_outlined,
                            title: LocaleKeys.contact_us.tr(),
                            onTap: () async => launchUrl(
                              Uri.parse(AppStrings.whatsappContactUrl),
                              mode: LaunchMode.externalApplication,
                            ),
                          ),
                          PatternGridTile(
                            icon: Icons.share_outlined,
                            title: LocaleKeys.share_app.tr(),
                            onTap: () async {
                              CustomBottomSheet.show(
                                globalAppRouter
                                        .root
                                        .navigatorKey
                                        .currentContext ??
                                    context,
                                height: 600,
                                title: LocaleKeys.share_app.tr(),
                                widget: (BuildContext context) =>
                                    const InvitationContent(iconSize: 150),
                              );
                            },
                          ),
                          PatternGridTile(
                            icon: Icons.help_outline,
                            title: LocaleKeys.help_center.tr(),
                            onTap: () => context.pushRoute(HelpCenterRoute()),
                          ),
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

/// Grid pattern widget: renders children in repeating pattern of
/// two half-width tiles then one full-width tile, continuing.
// Removed legacy private grid widgets (now using shared PatternGrid & PatternGridTile)
