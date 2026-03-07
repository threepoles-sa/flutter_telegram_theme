import 'dart:io';
import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:country_picker/country_picker.dart';
import 'package:cross_file/cross_file.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;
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
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/campaign/cubit/campaign_cubit.dart';
import 'package:salon_template/modules/campaign/widgets/campaign_type_card.dart';
import 'package:salon_template/modules/campaign/widgets/gradient_linear_progress.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/feature_control.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/feature_toggle_card.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/location_selection_sheet.dart';
import 'package:salon_template/widgets/pattern_grid.dart';
import 'package:salon_template/widgets/summary_stats_card.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/phone_paste_formatter.dart';
import 'package:three_poles_core_app/services/country_preferences_service.dart';
import 'package:three_poles_core_app/widgets/dial_picker.dart';
import 'package:url_launcher/url_launcher.dart';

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

    // contact preferences and owner phone
    bool preferCall = false;
    final User? user = appServices.user;
    Country selectedCountry =
        CountryParser.tryParsePhoneCode(user?.dialCode ?? '') ??
        CountryHelper.getInitialPhoneCountry();
    final TextEditingController phoneController = TextEditingController(
      text: user?.phoneNumber ?? '',
    );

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
                builder: (BuildContext context, CampaignState state) {
                  final intl_countries.Country? selectedCountrySettings =
                      selectedCountry.intlCountry;

                  return Form(
                    key: formKey,
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Column(
                              spacing: 16,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                // contact preference
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: BorderlessTextField(
                                    controller: phoneController,
                                    keyboardType: TextInputType.phone,
                                    maxLength:
                                        selectedCountrySettings?.maxLength ?? 0,
                                    inputFormatters: <TextInputFormatter>[
                                      ...kPhoneNumberFormatter,
                                      PhonePasteFormatter(
                                        dialCode: selectedCountry.phoneCode,
                                      ),
                                    ],
                                    hintText: '123456789',
                                    labelWidget: Text(
                                      LocaleKeys.phone_number.tr(),
                                      style: context.textTheme.bodyLarge
                                          ?.copyWith(color: kBlackColor900),
                                    ),
                                    prefixWidget: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        0,
                                        8,
                                        8,
                                        8,
                                      ),
                                      child: IntrinsicHeight(
                                        child: Row(
                                          spacing: 6,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: <Widget>[
                                            DialPicker(
                                              listenable:
                                                  CountryPreferencesService
                                                      .instance,
                                              favoriteCountries:
                                                  CountryPreferencesService
                                                      .instance
                                                      .favoriteCountries,
                                              selectedCountry: selectedCountry,
                                              onSelectCountry:
                                                  (Country country) {
                                                    setState(
                                                      () => selectedCountry =
                                                          country,
                                                    );
                                                    CountryPreferencesService
                                                        .instance
                                                        .moveToTop(
                                                          country.countryCode,
                                                        );
                                                  },
                                            ),
                                            const VerticalDivider(
                                              width: 3,
                                              endIndent: 2,
                                              indent: 2,
                                              color: kBlackColor,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Row(
                                  spacing: 16,
                                  children: <Widget>[
                                    Expanded(
                                      child: FeatureToggleCard(
                                        isContextEnabled: true,
                                        availabilityNotifier:
                                            ValueNotifier<bool>(true),
                                        compact: true,
                                        value: preferCall,
                                        isLoading: false,
                                        icon: const Icon(Icons.call, size: 14),
                                        onTap: () =>
                                            setState(() => preferCall = true),
                                        onChanged: (bool _) {},
                                        titleWidget: Text(
                                          LocaleKeys.campaign_call.tr(),
                                          style: context.textTheme.titleMedium,
                                        ),
                                        toggleWidget: kEmptyWidget,
                                      ),
                                    ),
                                    Expanded(
                                      child: FeatureToggleCard(
                                        isContextEnabled: true,
                                        availabilityNotifier:
                                            ValueNotifier<bool>(true),
                                        compact: true,
                                        value: !preferCall,
                                        icon: const Icon(
                                          FontAwesomeIcons.whatsapp,
                                          size: 14,
                                        ),
                                        isLoading: false,
                                        onTap: () =>
                                            setState(() => preferCall = false),
                                        onChanged: (bool _) {},
                                        titleWidget: Text(
                                          LocaleKeys.campaign_whatsapp.tr(),
                                          style: context.textTheme.titleMedium,
                                        ),
                                        toggleWidget: kEmptyWidget,
                                      ),
                                    ),
                                  ],
                                ),

                                BorderlessTextField(
                                  controller: controller,
                                  minLines: 3,
                                  maxLines: 5,
                                  textInputAction: TextInputAction.newline,
                                  hintText: LocaleKeys
                                      .campaign_request_promo_video_hint
                                      .tr(),
                                  labelWidget: Text(
                                    LocaleKeys.campaign_add_note_optional.tr(),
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
                          text: LocaleKeys.submit_request.tr(),
                          onLoadingText: LocaleKeys.submit_request.tr(),
                          isLoading: state.submitMediaRequestStatus.isLoading,
                          onPressed: () async {
                            if (state.submitMediaRequestStatus.isLoading) {
                              return;
                            }
                            if (!(formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            final String note = controller.text.trim();
                            final String phoneNumber = phoneController.text
                                .trim();
                            final String? err = await context
                                .read<CampaignCubit>()
                                .submitMediaRequest(
                                  note,
                                  dialCode: phoneNumber.isEmpty
                                      ? null
                                      : selectedCountry.phoneCode,
                                  phoneNumber: phoneNumber.isEmpty
                                      ? null
                                      : phoneNumber,
                                  preferredContactMethod: preferCall
                                      ? 'phone'
                                      : 'whatsapp',
                                );
                                
                            if (!context.mounted) {
                              return;
                            }
                            if (err != null) {
                              CustomSnackBar.error(
                                context,
                                message: err ?? LocaleKeys.error_happened.tr(),
                              );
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
    ).then(
      (_) => Future.delayed(const Duration(seconds: 2), () {
        try {
          controller.dispose();
          phoneController.dispose();
        } catch (e) {}
      }),
    );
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
                              type: CampaignType.values.firstWhere(
                                (CampaignType t) =>
                                    t.discountPercentage ==
                                    cat.discountPercent?.toInt(),
                                orElse: () => CampaignType.basic,
                              ),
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
              return '$days ${LocaleKeys.campaign_campaign_days.tr()} و $hours ${LocaleKeys.campaign_campaign_hours.tr()}';
            } else if (hours > 0) {
              // include minutes when hours are present
              return '$hours ${LocaleKeys.campaign_campaign_hours.tr()} و $minutes ${LocaleKeys.campaign_campaign_minutes.tr()}';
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
              Text(
                LocaleKeys.campaign_duration.tr(),
                style: const TextStyle(fontSize: 25),
              ),

              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: RichText(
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
            return CampaignCubit(repo, statsRepo)..reloadModule();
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
                      final List<String?> errors =
                          await Future.wait(<Future<String?>>[
                            cubit.loadProfile(),
                            cubit.loadStats(),
                            cubit.loadAvailableCampaigns(),
                          ]);
                      for (final String? err in errors) {
                        if (err != null) {
                          CustomSnackBar.error(context, message: err);
                        }
                      }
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
                            padding: const EdgeInsets.fromLTRB(8, 32, 16, 30),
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
                                          final String? mediaUrl =
                                              state.mediaRequest?.mediaUrl;

                                          return mediaUrl.isBlank
                                              ? InkWell(
                                                  onTap: () =>
                                                      _onRequestPromoVideo(
                                                        context,
                                                      ),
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
                                                            LocaleKeys
                                                                .campaign_create_request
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
                                      kGap30,

                                      // // Campaign note
                                      // Center(
                                      //   child: RichText(
                                      //     softWrap: true,
                                      //     textAlign: TextAlign.center,
                                      //     text: TextSpan(
                                      //       // style: const TextStyle(fontSize: 16),
                                      //       // text: LocaleKeys.campaign_discount.tr(),
                                      //       children: <TextSpan>[
                                      //         TextSpan(
                                      //           text:
                                      //               '${LocaleKeys.campaign_note.tr()}: ',
                                      //           style: textTheme.bodyLarge
                                      //               ?.copyWith(
                                      //                 fontWeight:
                                      //                     FontWeight.w500,
                                      //               ),
                                      //         ),
                                      //         TextSpan(
                                      //           text: LocaleKeys
                                      //               .campaign_discount_once
                                      //               .tr(),
                                      //           style: textTheme.bodyLarge,
                                      //         ),
                                      //       ],
                                      //     ),
                                      //   ),
                                      // ),
                                      kGap20,

                                      // Cancel campaign
                                      Center(
                                        child: TextButton(
                                          onPressed: () async {
                                            if (state.cancelStatus.isLoading ||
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
                                      kGap10,

                                      // Description
                                      Text(
                                        LocaleKeys
                                            .campaign_eid_initiative_description
                                            .tr(),
                                        style: context.textTheme.bodyLarge,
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
                                            final int? pct = c.discountPercent
                                                ?.toInt();
                                            return pct == 25 || pct == 50;
                                          }).toList();
                                          final List<CampaignCategory>
                                          largeCats = categories.where((
                                            CampaignCategory c,
                                          ) {
                                            final int? pct = c.discountPercent
                                                ?.toInt();
                                            return pct == 100;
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
                                                  CampaignType type =
                                                      CampaignType.basic;
                                                  final int? pct = cat
                                                      .discountPercent
                                                      ?.toInt();
                                                  if (pct == 25) {
                                                    type = CampaignType.basic;
                                                  } else if (pct == 50) {
                                                    type =
                                                        CampaignType.standard;
                                                  }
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
                      previous.changeTypeStatus != current.changeTypeStatus,
                  builder: (BuildContext context, CampaignState state) {
                    final CampaignProfile? profile = state.profile;
                    final bool hasProfile = profile != null && profile.enabled;

                    // if (profile == null || !isManagingCampaignsEnabled) {
                    //   return kEmptyWidget;
                    // }

                    return SafeArea(
                      minimum: const EdgeInsets.symmetric(horizontal: 16),
                      child: hasProfile
                          ? IndicatorButton(
                              isEnabled: profile.type != CampaignType.premium,
                              onPressed: () async {
                                if (state.changeTypeStatus.isLoading ||
                                    state.cancelStatus.isLoading) {
                                  return;
                                }
                                await _onChangeType(context);
                              },
                              isLoading:
                                  state.changeTypeStatus ==
                                  RequestStatus.loading,
                              text: LocaleKeys.campaign_change.tr(),
                            )
                          : IndicatorButton(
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
                                final String? err = await context
                                    .read<CampaignCubit>()
                                    .subscribeCampaign(
                                      state.selectedCategoryId ?? '',
                                    );
                                if (!context.mounted) return;
                                final CampaignCubit cubit = context
                                    .read<CampaignCubit>();
                                if (cubit.state.requiresLocationSetup) {
                                  cubit.clearRequiresLocationSetup();
                                  await LocationSelectionSheet.show(context);
                                } else if (err != null) {
                                  CustomSnackBar.error(context, message: err);
                                }
                              },
                              isLoading:
                                  state.changeTypeStatus.isLoading ||
                                  state.status.isLoading,
                              text: LocaleKeys.campaign_subscribe.tr(),
                            ),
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
