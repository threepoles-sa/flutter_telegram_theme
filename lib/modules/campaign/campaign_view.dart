import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:nested/nested.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart'
    hide State;
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:salon_template/data/repositories/campaign_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/campaign/cubit/campaign_cubit.dart';
import 'package:salon_template/modules/campaign/widgets/campaign_type_card.dart';
import 'package:salon_template/services/feature_control.dart';
import 'package:salon_template/widgets/animated_switch.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';

@RoutePage()
class CampaignView extends StatefulWidget {
  const CampaignView({super.key});

  @override
  State<CampaignView> createState() => _CampaignViewState();
}

class _CampaignViewState extends State<CampaignView> {
  final AppServices appServices = GetIt.I<AppServices>();
  final String currency =
      GetIt.I<UserSettingsCubit>().state.salonSettings?.currency.code ?? '';
  final bool isManagingCampaignsEnabled =
      FeatureControl.instance.isCampaignEnabled;

  Future<void> _onCancel(BuildContext context) async {
    final TextTheme textTheme = context.textTheme;

    CustomBottomSheet.show(
      context,
      height: 400,
      title: LocaleKeys.campaign_cancel.tr(),
      widget: (BuildContext sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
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

  Future<void> _onChangeType(BuildContext context) async {
    final CampaignCubit cubit = context.read<CampaignCubit>();
    final CampaignProfile? profile = cubit.state.profile;
    CampaignType? currentType = profile?.type;

    final dynamic result = await CustomBottomSheet.show(
      context,
      height: 600,
      title: LocaleKeys.campaign_packages.tr(),
      confirmText: LocaleKeys.campaign_subscribe.tr(),
      onConfirm: (BuildContext context) {
        if (currentType == null) {
          CustomSnackBar.warning(
            context,
            message: LocaleKeys.campaign_you_must_select_a_package.tr(),
          );
        } else {
          context.appRouter.maybePop(currentType);
        }
      },
      widget: (BuildContext sheetContext) => StatefulBuilder(
        builder:
            (BuildContext context, void Function(void Function()) setState) =>
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      spacing: 12,
                      mainAxisSize: MainAxisSize.min,
                      children: CampaignType.values
                          .map(
                            (CampaignType t) => InkWell(
                              onTap: () {
                                setState(() => currentType = t);
                              },
                              child: CampaignTypeCard(
                                type: t,
                                currency: currency,
                                isSelected: t == currentType,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
      ),
    );
    final CampaignType? choice = result as CampaignType?;

    if (choice != null && choice != profile?.type) {
      await cubit.changeCampaignType(choice);
      final CampaignState newState = cubit.state;
      if (newState.changeTypeStatus == RequestStatus.success) {
        CustomSnackBar.successful(
          context,
          message: LocaleKeys.campaign_change.tr(),
        );
      } else if (newState.changeTypeStatus == RequestStatus.failure) {
        CustomSnackBar.error(
          context,
          message: newState.errorMessage ?? LocaleKeys.error.tr(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: <SingleChildWidget>[
      BlocProvider<CampaignCubit>(
        create: (_) {
          final CampaignRepository repo = CampaignRepository(
            apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            salonId: appServices.salon?.id ?? '',
            userId: appServices.user?.id ?? '',
          );
          return CampaignCubit(repo)..loadProfile();
        },
      ),
      BlocProvider<UserSettingsCubit>.value(
        value: GetIt.I<UserSettingsCubit>(),
      ),
    ],
    child: Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.campaign_eid_title.tr())),
      bottomNavigationBar: BlocBuilder<CampaignCubit, CampaignState>(
        buildWhen: (CampaignState previous, CampaignState current) =>
            previous.status != current.status ||
            previous.profile != current.profile ||
            previous.cancelStatus != current.cancelStatus ||
            previous.changeTypeStatus != current.changeTypeStatus,
        builder: (BuildContext context, CampaignState state) {
          final CampaignProfile? profile = state.profile;

          // if (profile == null || !isManagingCampaignsEnabled) {
          //   return kEmptyWidget;
          // }

          return SafeArea(
            minimum: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: IndicatorButton(
                    onPressed: () async {
                      if (state.cancelStatus.isLoading ||
                          state.changeTypeStatus.isLoading) {
                        return;
                      }
                      _onCancel(context);
                    },
                    outlined: true,
                    isLoading: state.cancelStatus.isLoading,
                    text: LocaleKeys.campaign_cancel.tr(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: IndicatorButton(
                    onPressed: () async {
                      if (state.changeTypeStatus.isLoading ||
                          state.cancelStatus.isLoading) {
                        return;
                      }
                      await _onChangeType(context);
                    },
                    isLoading: state.changeTypeStatus == RequestStatus.loading,
                    text: LocaleKeys.campaign_change.tr(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      body: BlocBuilder<CampaignCubit, CampaignState>(
        buildWhen: (CampaignState previous, CampaignState current) =>
            previous.status != current.status ||
            previous.profile != current.profile,
        builder: (BuildContext context, CampaignState state) {
          // profile should be non-null when status is success
          final CampaignProfile? profile = state.profile;
          final CampaignCubit cubit = context.read<CampaignCubit>();

          if (state.status == RequestStatus.loading || profile == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Campaign status
                Row(
                  spacing: 16,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(LocaleKeys.campaign_activate_subscription.tr()),
                  ],
                ),

                // Switch
                AnimatedSwitch(
                  value: profile.enabled,
                  loading: state.status == RequestStatus.loading,
                  onChanged: (bool newVal) async {
                    if (newVal) {
                      await cubit.subscribeCampaign(profile.type);
                    } else {
                      final Either<ApiException, CampaignProfile> res =
                          await cubit.cancelCampaign();
                      res.fold(
                        (ApiException e) => CustomSnackBar.error(
                          context,
                          message: e.toString(),
                        ),
                        (_) => null,
                      );
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
