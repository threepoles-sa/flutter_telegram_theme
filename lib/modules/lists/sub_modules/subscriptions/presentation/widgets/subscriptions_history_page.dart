import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_state.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/history_item_card.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SubscriptionsHistoryPage extends StatelessWidget {
  const SubscriptionsHistoryPage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SubscriptionsCubit, SubscriptionsState>(
        builder: (BuildContext context, SubscriptionsState state) {
          final AppServices appServices = GetIt.I<AppServices>();
          if (!(appServices.user?.role.isAdmin ?? true)) {
            return  ErrorStateWidget(
              errorTitle: LocaleKeys.only_salon_manager_can_show_subscriptions_history.tr(),
              errorMessage: '',
              customIcon: Icons.do_not_disturb_alt_outlined,
            );
          } else {
            if (state.subscriptionsHistoryStatus.isFailure &&
                state.errorMessage != null &&
                state.subscriptionsHistory.isEmpty) {
              return ErrorStateWidget(
                errorTitle: state.errorMessage!,
                errorMessage: '',
                onRetry: () => context
                    .read<SubscriptionsCubit>()
                    .getSubscriptionsHistory(),
              );
            } else {
              final List<SubscriptionModel> subscriptions =
                  state.subscriptionsHistoryStatus.isLoading
                      ? SubscriptionModel.fakeSubscriptions
                      : state.subscriptionsHistory;
              return Skeletonizer(
                enabled: state.subscriptionsHistoryStatus.isLoading,
                child: RefreshIndicator(
                  onRefresh: () async {
                    context
                        .read<SubscriptionsCubit>()
                        .getSubscriptionsHistory();
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: subscriptions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 24),
                    itemBuilder: (BuildContext context, int index) =>
                        HistoryItemCard(
                      subscriptionModel: subscriptions[index],
                    ),
                  ),
                ),
              );
            }
          }
        },
      );
}
