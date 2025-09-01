import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_state.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/plan_item_card.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/plan_subscribe_button.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';

class AvailablePlansPage extends StatelessWidget {
  const AvailablePlansPage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SubscriptionsCubit, SubscriptionsState>(
        builder: (BuildContext context, SubscriptionsState state) {
          if (state.availablePlansStatus.isFailure &&
              state.errorMessage != null &&
              state.availablePlans.isEmpty) {
            return ErrorStateWidget(
              errorTitle: state.errorMessage!,
              errorMessage: '',
              onRetry: () =>
                  context.read<SubscriptionsCubit>().getAvailablePlans(),
            );
          } else {
            final List<SubscriptionModel> plans =
                state.availablePlansStatus.isLoading
                    ? SubscriptionModel.fakeSubscriptions
                    : state.availablePlans;
            return Skeletonizer(
              enabled: state.availablePlansStatus.isLoading,
              child: SafeArea(
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async {
                          context
                              .read<SubscriptionsCubit>()
                              .getAvailablePlans();
                        },
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: plans.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 24),
                          itemBuilder: (BuildContext context, int index) {
                            final SubscriptionModel plan = plans[index];
                            final bool selected = state.isSelected(plan.id);
                            return InkWell(
                              onTap: () => context
                                  .read<SubscriptionsCubit>()
                                  .selectPlan(plan.id),
                              child: PlanItemCard(
                                subscriptionModel: plan,
                                isSelected: selected,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    PlanSubscribeButton(
                      label: LocaleKeys.subscribe_now.tr(),
                      enabled: state.selectedPlanId != null,
                      isLoading: state.subscribeStatus.isLoading,
                      onPressed: state.selectedPlanId == null
                          ? null
                          : () {
                              context.read<SubscriptionsCubit>().subscribe(
                                    onSuccess: (String success) {
                                      if (context.mounted) {
                                        CustomSnackBar.successful(
                                          context,
                                          message: success,
                                        );
                                      }
                                    },
                                    onError: (String error) {
                                      if (context.mounted) {
                                        CustomSnackBar.error(
                                          context,
                                          message: error,
                                        );
                                      }
                                    },
                                    onClose: () {},
                                    onReady: () {},
                                    onCancel: () {},
                                  );
                            },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          }
        },
      );
}
