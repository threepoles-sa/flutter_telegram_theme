import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_state.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/history_item_card.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/manage_subscription_button.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:url_launcher/url_launcher.dart';

class SubscriptionsHistoryPage extends StatelessWidget {
   SubscriptionsHistoryPage({super.key});
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  final ShareekEventTags _eventTags = ShareekEventTags.instance;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SubscriptionsCubit, SubscriptionsState>(
        builder: (BuildContext context, SubscriptionsState state) {
          if (state.subscriptionsHistoryStatus.isFailure &&
              state.errorMessage != null &&
              state.subscriptionsHistory.isEmpty) {
            return ErrorStateWidget(
              errorTitle: state.errorMessage!,
              errorMessage: '',
              onRetry: () =>
                  context.read<SubscriptionsCubit>().getSubscriptionsHistory(),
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
                  context.read<SubscriptionsCubit>().getSubscriptionsHistory();
                },
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: subscriptions.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 24),
                        itemBuilder: (BuildContext context, int index) =>
                            HistoryItemCard(
                              subscriptionModel: subscriptions[index],
                              isLoading:
                                  state.subscriptionsHistoryStatus.isLoading,
                            ),
                      ),
                    ),

                    // Subscribe button
                    SafeArea(
                      child: ManageSubscriptionButton(
                        label: LocaleKeys.manage_subscription.tr(),
                        isLoading: false,
                        onPressed: () {
                          _eventSender?.addEvent(
                            AnalyticsEvent(
                              _eventTags.manageSubscriptionClicked,
                            ),
                          );
                          launchUrl(
                            Uri.parse(AppStrings.subscriptionManagementUrl),
                            mode: LaunchMode.externalApplication,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        },
      );
}
