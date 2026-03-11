import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/appearance_repository.dart';
import 'package:salon_template/data/repositories/appearance_repository.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/appearance/cubit/appearance_cubit.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:salon_template/modules/appearance/widgets/appearance_google_place_section.dart';
import 'package:salon_template/modules/appearance/cubit/appearance_cubit.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:salon_template/modules/appearance/widgets/appearance_google_place_section.dart';
import 'package:salon_template/modules/reservation_website_management/cubit/salon_path_cubit.dart';
import 'package:salon_template/modules/reservation_website_management/cubit/salon_path_state.dart';
import 'package:salon_template/modules/reservation_website_management/data/salon_path_repository.dart';
import 'package:salon_template/modules/reservation_website_management/helper/path_validator.dart';
import 'package:salon_template/modules/reservation_website_management/models/salon_path_model.dart';
import 'package:salon_template/modules/reservation_website_management/widgets/path_input_field.dart';
import 'package:salon_template/modules/reservation_website_management/widgets/previous_path_item.dart';
import 'package:salon_template/modules/reservation_website_management/widgets/reservation_site_settings.dart';
import 'package:salon_template/modules/salon_settings/cubit/salon_settings_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/feature_control.dart';
import 'package:salon_template/services/remote_config_service.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_text_styles.dart';
import 'package:salon_template/widgets/pattern_grid.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class ReservationWebsiteManagementView extends StatelessWidget {
  const ReservationWebsiteManagementView({super.key});

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: kTransparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
    child: Scaffold(
      backgroundColor: context.appColors.surface,
      appBar: AppBar(
        title: Text(LocaleKeys.reservation_website_management_title.tr()),
      ),
      body: SafeArea(
        child: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<SalonPathCubit>(
              create: (_) {
                final ApiBaseHelper apiBaseHelper = GetIt.I
                    .get<ApiBaseHelper>();
                return SalonPathCubit(
                  SalonPathRepository(apiBaseHelper: apiBaseHelper),
                );
              },
            ),
            BlocProvider<SalonSettingsCubit>(
              create: (_) {
                final AppServices appServices = GetIt.I.get<AppServices>();
                final UserSettingsState userSettings = GetIt.I
                    .get<UserSettingsCubit>()
                    .state;
                final ApiBaseHelper apiBaseHelper = GetIt.I
                    .get<ApiBaseHelper>();
                final String languageCode =
                    userSettings.userPreferences.language ??
                    WidgetsBinding
                        .instance
                        .platformDispatcher
                        .locale
                        .languageCode;
                final SalonSettings salonSettings =
                    userSettings.salonSettings ?? const SalonSettings();

                return SalonSettingsCubit(
                  salonSettings: salonSettings,
                  appSettings: userSettings.appSettings,
                  salon: appServices.salon!,
                  user: appServices.user!,
                  authSettings: appServices.authSettings,
                  userPreferences: userSettings.userPreferences.copyWith(
                    language: languageCode,
                  ),
                  userRepository: UserRepository(
                    userId: appServices.user!.id,
                    salonId: appServices.salon!.id,
                    apiBaseHelper: apiBaseHelper,
                  ),
                  salonRepository: SalonRepository(
                    userId: appServices.user!.id,
                    salonId: appServices.salon!.id,
                    apiBaseHelper: apiBaseHelper,
                  ),
                );
              },
            ),
            BlocProvider<AppearanceCubit>(
              create: (_) => AppearanceCubit(AppearanceRepository())..init(),
            ),
          ],
          child: const ReservationWebsiteManagementBody(),
        ),
      ),
    ),
  );
}

class ReservationWebsiteManagementBody extends StatefulWidget {
  const ReservationWebsiteManagementBody({super.key});

  @override
  State<ReservationWebsiteManagementBody> createState() =>
      _ReservationWebsiteManagementBodyState();
}

class _ReservationWebsiteManagementBodyState
    extends State<ReservationWebsiteManagementBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  late final TextEditingController _cancellationHoursController;
  late final TextEditingController _autoBanTimesController;
  late final TextEditingController _autoBanDaysController;
  late final TextEditingController _availabilitySlotDurationController;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    final SalonSettings settings = context
        .read<SalonSettingsCubit>()
        .state
        .salonSettings;
    _cancellationHoursController = TextEditingController(
      text: settings.userCancellationHours.toString(),
    );
    _autoBanTimesController = TextEditingController(
      text: settings.autoBanTimes.toString(),
    );
    _autoBanDaysController = TextEditingController(
      text: settings.autoBanDays.toString(),
    );
    _availabilitySlotDurationController = TextEditingController(
      text: settings.availabilitySlotDuration.toString(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _cancellationHoursController.dispose();
    _autoBanTimesController.dispose();
    _autoBanDaysController.dispose();
    _availabilitySlotDurationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final AppColors appColors = context.appColors;
    final AppTextStyles appTextStyles = context.appTextStyles;
    final String base = RemoteConfigService().getClientSiteBaseUrl();
    final bool canEditSettings = PermissionHelper.canEditSalonSettings;
    final bool isCustomSiteManagementEnabled =
        FeatureControl.instance.isCustomerSiteManagementEnabled;
    const EdgeInsetsDirectional tooltipPadding = EdgeInsetsDirectional.only(
      start: 6.0,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: BlocConsumer<SalonPathCubit, SalonPathState>(
        listenWhen: (SalonPathState previous, SalonPathState current) {
          if (previous.justSaved != current.justSaved) {
            return true;
          }
          if (previous.errorMessage != current.errorMessage) {
            return true;
          }
          return false;
        },
        listener: (BuildContext context, SalonPathState state) {
          if (state.errorMessage != null) {
            CustomSnackBar.error(context, message: state.errorMessage!);
            context.read<SalonPathCubit>().clearError();
            return;
          }

          if (state.justSaved) {
            CustomSnackBar.successful(
              context,
              message: LocaleKeys.saved_successfully.tr(),
            );
            FocusScope.of(context).unfocus();
            _formKey.currentState?.reset();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) {
                return;
              }
              context.read<SalonPathCubit>().acknowledgeSaved();
            });
          }
        },
        builder: (BuildContext context, SalonPathState state) {
          if (state.requestStatus.isLoading && state.data == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final SalonPath? data = state.data;
          if (data == null) {
            return const SizedBox.shrink();
          }

          final String fullUrl = '$base${data.current}';
          final String rawPrefix = base.replaceFirst(RegExp(r'^https?://'), '');
          final String urlPrefix = rawPrefix.endsWith('/')
              ? rawPrefix
              : '$rawPrefix/';

          return Form(
            key: _formKey,
            child: Column(
              spacing: 16,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    children: <Widget>[
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: colors.tertiary, width: 1),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            // Header
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 22,
                              ),
                              decoration: BoxDecoration(
                                color: appColors.onTertiary.withValues(
                                  alpha: 0.50,
                                ),
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(14),
                                  topRight: Radius.circular(14),
                                ),
                                border: Border(
                                  bottom: BorderSide(
                                    color: colors.tertiary,
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: Row(
                                spacing: 16,
                                children: <Widget>[
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: appColors.info.withValues(
                                        alpha: 0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.link,
                                      color: appColors.info.withValues(
                                        alpha: 0.85,
                                      ),
                                      size: 20,
                                    ),
                                  ),

                                  Text(
                                    LocaleKeys
                                        .reservation_website_management_current_link
                                        .tr(),
                                    style: appTextStyles.subTitle.copyWith(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w500,
                                      color: appColors.onSurface.withValues(
                                        alpha: 0.87,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Previous path
                            if (data.previous != null &&
                                data.previousExpiresAt != null &&
                                data.isPreviousActive)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  20,
                                  20,
                                  0,
                                ),
                                child: PreviousPathItem(
                                  path: data.previous!,
                                  expiresAt: data.previousExpiresAt!,
                                  onReuse: () => context
                                      .read<SalonPathCubit>()
                                      .reusePrevious(),
                                  isLoading: state.requestStatus.isLoading,
                                ),
                              ),

                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                spacing: 12,
                                children: <Widget>[
                                  PathInputField(
                                    controller: _controller,
                                    initial: state.candidate ?? data.current,
                                    checking: state.checkingAvailability,
                                    available: state.available,
                                    justSaved: state.justSaved,
                                    validator: validateSalonPath,
                                    onChanged: (String v) => context
                                        .read<SalonPathCubit>()
                                        .inputChanged(v),
                                    currentFullUrl: fullUrl,
                                    currentPath: data.current,
                                    urlPrefix: urlPrefix,
                                  ),
                                ],
                              ),
                            ),

                            Row(
                              children: <Widget>[
                                _LinkAction(
                                  icon: SvgPicture.asset(
                                    AppStrings.eyeIcon,
                                    width: 18,
                                    height: 18,
                                    colorFilter: ColorFilter.mode(
                                      appColors.onSurface,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                  label: LocaleKeys
                                      .reservation_website_management_open_link
                                      .tr(),
                                  onPressed: () => _openUrl(context, fullUrl),
                                  isLeft: true,
                                ),

                                _LinkAction(
                                  icon: SvgPicture.asset(
                                    AppStrings.copyIcon,
                                    width: 18,
                                    height: 18,
                                    colorFilter: ColorFilter.mode(
                                      appColors.onSurface,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                  label: LocaleKeys
                                      .reservation_website_management_copy_link
                                      .tr(),
                                  onPressed: () =>
                                      _copyToClipboard(context, fullUrl),
                                  isLeft: false,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      kGap20,

                      // Customize appointment site
                      PatternGridTile(
                        title: LocaleKeys
                            .reservation_website_management_appearance
                            .tr(),
                        position: PatternGridTilePosition.single,
                        iconWidget: Center(
                          child: SvgPicture.asset(
                            AppStrings.mapBeautySalonIcon,
                            width: 18,
                            height: 18,
                          ),
                        ),
                        onTap: () {
                          context.router.push(const AppearanceRoute());
                        },
                      ),
                      kGap20,
                      // Google place section moved from appearance screen
                      BlocBuilder<AppearanceCubit, AppearanceState>(
                        builder:
                            (
                              BuildContext context,
                              AppearanceState appearanceState,
                            ) {
                              if (appearanceState.requestStatus.isLoading &&
                                  appearanceState.settings ==
                                      AppearanceSettings.empty) {
                                return const SizedBox.shrink();
                              }
                              return AppearanceGooglePlaceSection(
                                settings: appearanceState.settings,
                              );
                            },
                      ),
                      kGap20,

                      // Text(
                      //   LocaleKeys.statistics.tr(),
                      //   style: appTextStyles.title.copyWith(fontSize: 25),
                      // ),
                      // kGap20,

                      // SummaryStatsCard(
                      //   moreButton: TextButton(
                      //     onPressed: () {
                      //       // TODO: navigate to detailed reports
                      //     },
                      //     style: TextButton.styleFrom(
                      //       padding: EdgeInsets.zero,
                      //       minimumSize: const Size(0, 60),
                      //       tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      //       foregroundColor: colors.onSurface,
                      //     ),
                      //     child: Row(
                      //       mainAxisSize: MainAxisSize.min,
                      //       crossAxisAlignment: CrossAxisAlignment.start,
                      //       children: <Widget>[
                      //         Text(
                      //           LocaleKeys.more_reports.tr(),
                      //           style: theme.textTheme.bodyMedium,
                      //         ),

                      //         const Icon(Icons.chevron_right, size: 20),
                      //       ],
                      //     ),
                      //   ),
                      //   children: <SummaryStatTile>[
                      //     SummaryStatTile(
                      //       iconWidget: SvgPicture.asset(
                      //         AppStrings.peopleIcon,
                      //         width: 18,
                      //         height: 18,
                      //         colorFilter: ColorFilter.mode(
                      //           appColors.onSurface,
                      //           BlendMode.srcIn,
                      //         ),
                      //       ),
                      //       value: '700',
                      //       label: LocaleKeys
                      //           .reservation_website_management_reservations_count
                      //           .tr(),
                      //     ),
                      //     SummaryStatTile(
                      //       iconWidget: SvgPicture.asset(
                      //         AppStrings.calendarIcon,
                      //         width: 18,
                      //         height: 18,
                      //         colorFilter: ColorFilter.mode(
                      //           appColors.onSurface,
                      //           BlendMode.srcIn,
                      //         ),
                      //       ),
                      //       value: '200',
                      //       label: LocaleKeys
                      //           .reservation_website_management_visitors_count
                      //           .tr(),
                      //     ),
                      //     SummaryStatTile(
                      //       iconWidget: SvgPicture.asset(
                      //         AppStrings.sarIcon,
                      //         width: 18,
                      //         height: 18,
                      //         colorFilter: ColorFilter.mode(
                      //           appColors.onSurface,
                      //           BlendMode.srcIn,
                      //         ),
                      //       ),
                      //       value: '1902',
                      //       label: LocaleKeys
                      //           .reservation_website_management_total_amount
                      //           .tr(),
                      //     ),
                      //   ],
                      // ),
                      if (isCustomSiteManagementEnabled) ...<Widget>[
                        kGap25,
                        ReservationSiteSettings(
                          canEdit: canEditSettings,
                          tooltipPadding: tooltipPadding,
                          cancellationHoursController:
                              _cancellationHoursController,
                          autoBanTimesController: _autoBanTimesController,
                          autoBanDaysController: _autoBanDaysController,
                          availabilitySlotDurationController:
                              _availabilitySlotDurationController,
                        ),
                      ],

                      kGap25,
                    ],
                  ),
                ),

                BlocBuilder<SalonSettingsCubit, SalonSettingsState>(
                  builder:
                      (
                        BuildContext context,
                        SalonSettingsState settingsState,
                      ) => IndicatorButton(
                        text: LocaleKeys.reservation_website_management_confirm
                            .tr(),
                        onLoadingText: LocaleKeys
                            .reservation_website_management_confirm
                            .tr(),
                        isLoading:
                            settingsState.requestStatus.isLoading ||
                            state.requestStatus.isLoading,
                        onPressed: () async {
                          if (settingsState.requestStatus.isLoading ||
                              state.requestStatus.isLoading) {
                            return;
                          }
                          final bool valid =
                              _formKey.currentState?.validate() ?? false;
                          if (!valid) {
                            return;
                          }
                          final String candidate = (state.candidate ?? '')
                              .trim();

                          final String currentNormalized =
                              data.current.startsWith('/')
                              ? data.current.substring(1)
                              : data.current;

                          final bool candidateChanged =
                              candidate.isNotEmpty &&
                              candidate != currentNormalized;
                          final bool settingsChanged =
                              isCustomSiteManagementEnabled &&
                              canEditSettings &&
                              settingsState.isThereAnyChanges;

                          if (!candidateChanged && !settingsChanged) {
                            CustomSnackBar.warning(
                              context,
                              message: LocaleKeys
                                  .reservation_website_management_no_changes
                                  .tr(),
                            );
                            return;
                          }

                          final SalonPathCubit pathCubit = context
                              .read<SalonPathCubit>();
                          final SalonSettingsCubit settingsCubit = context
                              .read<SalonSettingsCubit>();

                          List<String> settingsErrors = <String>[];

                          await Future.wait(<Future<void>>[
                            if (candidateChanged)
                              pathCubit.save(candidate).then((_) {}),
                            if (settingsChanged)
                              settingsCubit
                                  .submit(context: context)
                                  .then(
                                    (List<String> errors) =>
                                        settingsErrors = errors,
                                  ),
                          ]);

                          if (!context.mounted) return;

                          if (settingsChanged && settingsErrors.isEmpty) {
                            CustomSnackBar.successful(
                              context,
                              message: LocaleKeys.saved_successfully.tr(),
                            );
                          }
                        },
                      ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _copyToClipboard(BuildContext context, String link) async {
    await Clipboard.setData(ClipboardData(text: link));
    CustomSnackBar.successful(context, message: LocaleKeys.url_copied.tr());

    HapticFeedback.lightImpact();
  }

  Future<void> _openUrl(BuildContext context, String link) async {
    try {
      final Uri uri = Uri.tryParse(link)!;
      launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      CustomSnackBar.error(context, message: LocaleKeys.invalid_url.tr());
      return;
    }
  }
}

class _LinkAction extends StatelessWidget {
  final Widget icon;
  final String label;
  final VoidCallback onPressed;
  final bool isLeft;

  const _LinkAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.isLeft,
  });

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: context.appColors.outline),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(
              context.isLtr ? (isLeft ? 16 : 0) : (isLeft ? 0 : 16),
            ),
            bottomRight: Radius.circular(
              context.isLtr ? (isLeft ? 0 : 16) : (isLeft ? 16 : 0),
            ),
          ),
        ),
        child: Row(
          spacing: 6,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            icon,
            Text(
              label,
              style: context.appTextStyles.bodyMedium.copyWith(
                color: context.appColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
