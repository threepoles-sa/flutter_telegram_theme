import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:nested/nested.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart'
    hide State;
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:salon_template/data/repositories/campaign_repository.dart';
import 'package:salon_template/data/repositories/report_repository.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/campaign/cubit/campaign_cubit.dart';
import 'package:salon_template/modules/campaign/widgets/campaign_loading_skeleton.dart';
import 'package:salon_template/modules/campaign/widgets/campaign_progress_bar.dart';
import 'package:salon_template/modules/campaign/widgets/campaign_promo_media_card.dart';
import 'package:salon_template/modules/campaign/widgets/campaign_stats_section.dart';
import 'package:salon_template/modules/campaign/widgets/campaign_type_card.dart';
import 'package:salon_template/modules/campaign/widgets/set_address_flag.dart';
import 'package:salon_template/modules/new_reservation/widgets/service_list_tile.dart';
import 'package:salon_template/services/feature_control.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_text_styles.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/location_selection_sheet.dart';
import 'package:salon_template/widgets/pattern_grid.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:url_launcher/url_launcher.dart';

part 'campaign_view_helpers.dart';

class _PromoHighlightsSelection {
  const _PromoHighlightsSelection({required this.services});

  final List<Service> services;
}

@RoutePage()
class CampaignView extends StatefulWidget {
  const CampaignView({super.key});

  @override
  State<CampaignView> createState() => _CampaignViewState();
}

class _CampaignViewState extends State<CampaignView> with _CampaignViewHelpers {
  final GlobalKey _typeSelectionKey = GlobalKey();
  final EasyRefreshController _easyRefreshController = EasyRefreshController();
  @override
  final AppServices appServices = GetIt.I<AppServices>();
  @override
  final String currency =
      GetIt.I<UserSettingsCubit>().state.salonSettings?.currency.code ?? '';
  final FeatureControl featureControl = FeatureControl.instance;
  late final bool isManagingCampaignsEnabled = featureControl.isCampaignEnabled;

  @override
  void dispose() {
    _easyRefreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final ColorScheme colorScheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final AppColors appColors = theme.extension<AppColors>()!;
    final AppTextStyles appTextStyles = theme.extension<AppTextStyles>()!;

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
            final ServicesRepository servicesRepo = ServicesRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              salonId: appServices.salon?.id ?? '',
              userId: appServices.user?.id ?? '',
            );
            final SalonRepository salonRepo = SalonRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              salonId: appServices.salon?.id ?? '',
              userId: appServices.user?.id ?? '',
            );
            return CampaignCubit(
              repo,
              statsRepo,
              servicesRepo,
              salonRepo,
              GetIt.I<UserSettingsCubit>(),
            )..reloadModule();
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

            // list of other branches missing campaign profile; reused later
            final List<CampaignOrganizationBranch> otherBranchesWithoutProfile =
                _branchCandidates(state, showOnlyMissingProfiles: true);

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
                      cubit.reloadModule();
                      // final List<String?> errors =
                      //       await Future.wait(<Future<String?>>[
                      //       ]);
                      // for (final String? err in errors) {
                      //   if (err != null) {
                      //     CustomSnackBar.error(context, message: err);
                      //   }
                      // }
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
                                color: appColors.onSurfaceHint,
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
                            padding: const EdgeInsets.fromLTRB(16, 32, 16, 30),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: isInitialLoading
                                  ? <Widget>[
                                      CampaignLoadingSkeleton(
                                        currency: currency,
                                      ),
                                    ]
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

                                      const CampaignProgressBar(),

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
                                        style: appTextStyles.title.copyWith(
                                          fontSize: 25,
                                          fontWeight: FontWeight.w400,
                                        ),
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
                                                      colorFilter:
                                                          ColorFilter.mode(
                                                        colorScheme.onSurface,
                                                        BlendMode.srcIn,
                                                      ),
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

                                      // branch address selector moved here from bottom actions
                                      if (otherBranchesWithoutProfile
                                          .isNotEmpty)
                                        Stack(
                                          clipBehavior: Clip.none,
                                          children: <Widget>[
                                            IndicatorButton(
                                              isLoading: false,
                                              outlined: true,
                                              onPressed: () async {
                                                await _showBranchSubscriptionSheet(
                                                  context,
                                                  categoryId:
                                                      state
                                                          .selectedCategoryId ??
                                                      '',
                                                  showOnlyMissingProfiles: true,
                                                );
                                              },
                                              icon: Icon(Icons.storefront),
                                              text: 
                                                    LocaleKeys
                                                        .campaign_campaign_participating_branches
                                                        .tr(),
                                            ),
                                            const Positioned(
                                              // alignment: AlignmentDirectional
                                              //     .centerEnd,
                                              top: -8,
                                              right: -8,
                                              child: SetAddressFlag(),
                                            ),
                                          ],
                                        ),

                                      kGap20,

                                      // Campaign media / promotional URL
                                      CampaignPromoMediaCard(
                                        onRequest: () =>
                                            PremiumHelper.wrapMethodWithPremium(
                                              context: context,
                                              () =>
                                                  _onRequestPromoVideo(context),
                                            ),
                                      ),
                                      kGap20,

                                      // Campaign statistics
                                      const CampaignStatsSection(),

                                      // Cancel campaign
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 40,
                                        ),
                                        child: Center(
                                          child: TextButton(
                                            onPressed: () async {
                                              if (state
                                                      .cancelStatus
                                                      .isLoading ||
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
                                                Icon(
                                                  Icons.logout,
                                                  size: 20,
                                                  color: appColors.error,
                                                ),
                                                Text(
                                                  LocaleKeys.campaign_withdraw
                                                      .tr(),
                                                  style: textTheme.bodyLarge
                                                      ?.copyWith(
                                                        color: appColors.error,
                                                      ),
                                                ),
                                              ],
                                            ),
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
                                      kGap5,

                                      // Description
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0,
                                        ),
                                        child: Text(
                                          LocaleKeys
                                              .campaign_eid_initiative_description
                                              .tr(),
                                          style: context.textTheme.bodyMedium,
                                        ),
                                      ),
                                      kGap10,

                                      // Progress bar with remaining time
                                      const CampaignProgressBar(),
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
                                        style: appTextStyles.title.copyWith(
                                          fontSize: 25,
                                          fontWeight: FontWeight.w400,
                                        ),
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
                                            // category type is already available
                                            final CampaignType t = c.type;
                                            return t == CampaignType.basic ||
                                                t == CampaignType.standard;
                                          }).toList();
                                          final List<CampaignCategory>
                                          largeCats = categories.where((
                                            CampaignCategory c,
                                          ) {
                                            final CampaignType t = c.type;
                                            return t == CampaignType.premium;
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
                                                  final CampaignType type =
                                                      cat.type;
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
                      previous.changeTypeStatus != current.changeTypeStatus ||
                      previous.organizationBranches !=
                          current.organizationBranches ||
                      previous.organizationBranchesStatus !=
                          current.organizationBranchesStatus,
                  builder: (BuildContext context, CampaignState state) {
                    final CampaignProfile? profile = state.profile;
                    final bool hasProfile = profile != null && profile.enabled;

                    if (hasProfile) {
                      return kEmptyWidget;
                    }

                    return SafeArea(
                      minimum: const EdgeInsets.symmetric(horizontal: 16),
                      child: !hasProfile
                          ? IndicatorButton(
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
                                await _handleSubscribeCampaign(
                                  context,
                                  categoryId: state.selectedCategoryId ?? '',
                                );
                              },
                              isLoading:
                                  state.changeTypeStatus.isLoading ||
                                  state.status.isLoading,
                              text: LocaleKeys.campaign_subscribe.tr(),
                            )
                          : kEmptyWidget,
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
