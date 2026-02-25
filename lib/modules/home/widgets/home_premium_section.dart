import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/benefits_card.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';

class HomePremiumSection extends StatefulWidget {
  const HomePremiumSection({super.key});

  @override
  State<HomePremiumSection> createState() => _HomePremiumSectionState();
}

class _HomePremiumSectionState extends State<HomePremiumSection> {
  bool _isConfirmSheetOpen = false;

  Future<void> _showConfirmTrialSheet(HomeCubit homeCubit) async {
    if (_isConfirmSheetOpen) {
      return;
    }

    _isConfirmSheetOpen = true;
    await CustomBottomSheet.show(
      context,
      height: 800,
      title: '',
      cancelText: LocaleKeys.cancel.tr(),
      widget: (BuildContext bottomSheetContext) => BlocProvider<HomeCubit>.value(
          value: homeCubit,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
            child: Column(
              spacing: 14,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: ListView(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    children: <Widget>[
                      // Premium icon badge
                      SvgPicture.asset(
                        AppStrings.giftIcon,
                        width: 70,
                        height: 70,
                      ),
                      kGap15,

                      // "What you'll get" heading (green)
                      Text(
                        LocaleKeys.home_premium_gift_includes.tr(),
                        style: TextStyle(
                          fontSize: 17,
                          color: context.appColors.secondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      kGap15,

                      // Short explanatory line (regular body text)
                      Text(
                        LocaleKeys.home_premium_gift_activate_cta.tr(),
                        style: const TextStyle(fontSize: 17),
                        textAlign: TextAlign.center,
                      ),
                      kGap15,

                      Text(
                        LocaleKeys.plus_features.tr(),
                        style: TextStyle(
                          fontSize: 25,
                          color: context.appColors.secondary,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      // Benefits list (localized, from remote/fallback)
                      BenefitsCard(
                        header: kEmptyWidget,
                        categories: PremiumHelper.getBenefitCategories(
                          languageCode: context.locale.languageCode,
                        ),
                      ),
                    ],
                  ),
                ),

                // Confirm button with loading state
                BlocBuilder<HomeCubit, HomeState>(
                  buildWhen: (HomeState previous, HomeState current) =>
                      previous.trialRequestStatus != current.trialRequestStatus,
                  builder: (BuildContext context, HomeState state) {
                    final bool isLoading =
                        state.trialRequestStatus == RequestStatus.loading;
                    return IndicatorButton(
                      onPressed: () {
                        if (state.trialRequestStatus.isLoading) {
                          return;
                        }
                        context.read<HomeCubit>().requestTrial();
                      },
                      isLoading: isLoading,
                      text: LocaleKeys.home_premium_gift_activate.tr(),
                      onLoadingText: LocaleKeys.home_trial_requesting.tr(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
    );
    _isConfirmSheetOpen = false;
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<HomeCubit, HomeState>(
        listenWhen: (HomeState p, HomeState c) =>
            p.trialRequestStatus != c.trialRequestStatus,
        listener: (BuildContext context, HomeState state) {
          if (state.trialRequestStatus == RequestStatus.success) {
            if (_isConfirmSheetOpen && Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
              _isConfirmSheetOpen = false;
            }
            CustomSnackBar.successful(
              context,
              message: LocaleKeys.home_trial_success_message.tr(),
            );
          } else if (state.trialRequestStatus == RequestStatus.failure) {
            // Do NOT close the confirmation sheet on error — keep it open so the
            // user can retry or read the error message.
            CustomSnackBar.error(
              context,
              message: (state.trialRequestError != null &&
                      state.trialRequestError!.trim().isNotEmpty)
                  ? state.trialRequestError!
                  : LocaleKeys.home_trial_failure_message.tr(),
            );
          }
        },
        builder: (BuildContext context, HomeState state) {
          final bool available = state.isTrialAvailable;
          final RequestStatus status = state.trialRequestStatus;
          final bool loading = status == RequestStatus.loading;
          final bool success = status == RequestStatus.success;

          final String buttonLabel = available
              ? (loading
                  ? LocaleKeys.home_trial_requesting.tr()
                  : success
                      ? LocaleKeys.home_trial_requested.tr()
                      : LocaleKeys.home_premium_gift_explore.tr())
              : LocaleKeys.home_trial_unavailable.tr();

          return available
              ? Column(
                  spacing: 8,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    // Gift icon
                    SvgPicture.asset(AppStrings.giftIcon, width: 76, height: 76),

                    // Headline + subtitle (use new premium_gift texts)
                    Text(
                      LocaleKeys.home_premium_gift_headline.tr(),
                      style: context.appTextStyles.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    //
                    Text(
                      LocaleKeys.home_premium_gift_explore_with_plus.tr(),
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),

                    // Redeem / Trial button (uses premium_gift activate text when idle)
                    TextButton(
                      onPressed: (!available || loading || success)
                          ? null
                          : () => _showConfirmTrialSheet(
                              context.read<HomeCubit>()),
                      child: Text(
                        buttonLabel,
                        style: context.textTheme.titleMedium?.copyWith(
                          color: available
                              ? context.appColors.secondary
                              : context.appColors.onSurfaceDisabled,
                        ),
                      ),
                    ),
                  ],
                )
              : kEmptyWidget;
        },
      );
}
