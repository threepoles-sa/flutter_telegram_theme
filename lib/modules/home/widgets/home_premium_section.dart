import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';

class HomePremiumSection extends StatefulWidget {
  const HomePremiumSection({super.key});

  @override
  State<HomePremiumSection> createState() => _HomePremiumSectionState();
}

class _HomePremiumSectionState extends State<HomePremiumSection>
    with AutomaticKeepAliveClientMixin {
  late final Widget _lottie;
  bool _isConfirmSheetOpen = false;

  @override
  bool get wantKeepAlive => true; // Keep this widget alive to preserve Lottie state

  Future<void> _showConfirmTrialSheet(HomeCubit homeCubit) async {
    if (_isConfirmSheetOpen) {
      return;
    }

    _isConfirmSheetOpen = true;
    await CustomBottomSheet.show(
      context,
      height: 400,
      title: LocaleKeys.home_trial_confirm_title.tr(),
      cancelText: LocaleKeys.cancel.tr(),
      widget: (BuildContext bottomSheetContext) {
        final ThemeData theme = Theme.of(bottomSheetContext);
        return BlocProvider<HomeCubit>.value(
          value: homeCubit,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
            child: Column(
              spacing: 20,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Premium icon badge
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: kDarkGreenColor.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.workspace_premium,
                      size: 60,
                      color: kDarkGreenColor,
                    ),
                  ),
                ),

                Text(
                  LocaleKeys.home_trial_confirm_message.tr(),
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const Spacer(),

                // Confirm button with loading state
                BlocBuilder<HomeCubit, HomeState>(
                  buildWhen: (HomeState previous, HomeState current) =>
                      previous.trialRequestStatus != current.trialRequestStatus,
                  builder: (BuildContext context, HomeState state) {
                    final bool isLoading =
                        state.trialRequestStatus == RequestStatus.loading;
                    return IndicatorButton(
                      onPressed: () {
                        if (state.trialRequestStatus.isLoading) return;
                        context.read<HomeCubit>().requestTrial();
                      },
                      isLoading: isLoading,
                      text: LocaleKeys.home_trial_confirm_action.tr(),
                      onLoadingText: LocaleKeys.home_trial_requesting.tr(),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
    _isConfirmSheetOpen = false;
  }

  @override
  void initState() {
    super.initState();
    // Create the Lottie widget once and reuse the instance to avoid
    // reloading/recreating the animation on parent rebuilds.
    _lottie = Lottie.asset(
      AppStrings.premiumLottie,
      height: 150,
      width: 150,
      repeat: false,
      frameRate: FrameRate.max,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final ThemeData theme = Theme.of(context);
    final TextStyle? bodyStyle = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 16,
    );
    final TextStyle? sectionStyle = theme.textTheme.titleMedium?.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: kDarkGreenColor,
    );

    return BlocConsumer<HomeCubit, HomeState>(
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
            message:
                (state.trialRequestError != null &&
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
                  : LocaleKeys.home_trial_start.tr())
            : LocaleKeys.home_trial_unavailable.tr();

        return available
            ? Column(
                spacing: 8,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  // Premium icon (cached instance)
                  _lottie,

                  // Section title
                  Text(
                    LocaleKeys.plan_access_reason_desc.tr(),
                    style: bodyStyle,
                    textAlign: TextAlign.center,
                  ),

                  // Redeem / Trial button
                  TextButton(
                    onPressed: (!available || loading || success)
                        ? null
                        : () =>
                              _showConfirmTrialSheet(context.read<HomeCubit>()),
                    child: Text(buttonLabel, style: sectionStyle),
                  ),
                ],
              )
            : kEmptyWidget;
      },
    );
  }
}
