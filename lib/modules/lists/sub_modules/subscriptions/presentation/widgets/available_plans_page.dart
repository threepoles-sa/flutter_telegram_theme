import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_state.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/benefits_card.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/manage_subscription_button.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/plan_item_card.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:url_launcher/url_launcher.dart';

class AvailablePlansPage extends StatefulWidget {
  const AvailablePlansPage({super.key});

  @override
  State<AvailablePlansPage> createState() => _AvailablePlansPageState();
}

class _AvailablePlansPageState extends State<AvailablePlansPage>
    with AutomaticKeepAliveClientMixin {
  late PageController _pageController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85, initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<SubscriptionsCubit, SubscriptionsState>(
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
              child: RefreshIndicator(
                onRefresh: () async {
                  context.read<SubscriptionsCubit>().getAvailablePlans();
                },
                child: Column(
                  children: <Widget>[
                    const SizedBox(height: 16),

                    SizedBox(
                      height: 150,
                      child: PageView.builder(
                        key: const PageStorageKey<String>(
                          'available_plans_page_view',
                        ),
                        controller: _pageController,
                        itemCount: plans.length,
                        itemBuilder: (BuildContext context, int index) {
                          final SubscriptionModel plan = plans[index];
                          return GestureDetector(
                            onTap: () {
                              _pageController.animateToPage(
                                index,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            },
                            child: PlanItemCard(
                              subscriptionModel: plan,
                              allPlans: plans,
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Categorized benefits
                    Expanded(
                      child: Padding(
                        padding: kScaffoldPadding,
                        child: BenefitsCard(
                          categories: state.benefitCategories,
                        ),
                      ),
                    ),

                    // Subscribe button
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: ManageSubscriptionButton(
                        label: LocaleKeys.manage_subscription.tr(),
                        isLoading: state.subscribeStatus.isLoading,
                        onPressed: () {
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
            ),
          );
        }
      },
    );
  }
}
