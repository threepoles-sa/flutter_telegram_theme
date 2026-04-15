import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_plan_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscription_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/checkout_form_section.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/checkout_order_summary_card.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class SubscriptionCheckoutView extends StatelessWidget {
  const SubscriptionCheckoutView({
    @PathParam('planId') required this.planId,
    this.plan,
    super.key,
  });

  final String planId;
  final SubscriptionPlan? plan;

  @override
  Widget build(BuildContext context) => Container(
    decoration: linearGradientDecoration(context),
    child: Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.checkout.tr()),
        leading: NavigationHelper.buildBackButton(context),
      ),
      body: BlocProvider<SubscriptionManagementCubit>(
        create: (BuildContext context) {
          final SubscriptionManagementCubit cubit =
              SubscriptionManagementCubit();
          if (plan != null) {
            cubit.selectPlanDirectly(plan!);
          } else {
            cubit.selectPlanById(planId);
          }
          return cubit;
        },
        child: const _CheckoutBody(),
      ),
    ),
  );
}

class _CheckoutBody extends StatelessWidget {
  const _CheckoutBody();

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<SubscriptionManagementCubit, SubscriptionManagementState>(
        listenWhen:
            (
              SubscriptionManagementState previous,
              SubscriptionManagementState current,
            ) =>
                previous.checkoutStatus != current.checkoutStatus ||
                previous.checkoutUrl != current.checkoutUrl,
        listener: (BuildContext context, SubscriptionManagementState state) {
          if (state.checkoutStatus.isSuccess && state.checkoutUrl != null) {
            _handlePaymentRedirect(state.checkoutUrl!);
          }
        },
        builder: (BuildContext context, SubscriptionManagementState state) {
          if (state.selectedPlan == null) {
            if (state.plansStatus.isFailure) {
              return Center(
                child: Text(
                  state.plansError ?? LocaleKeys.error_happened.tr(),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: context.appColors.error,
                  ),
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: context.isLargerThanTablet ? 48 : 24,
              vertical: context.isLargerThanTablet ? 48 : 32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (context.isLargerThanTablet)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        flex: 3,
                        child: CheckoutFormSection(plan: state.selectedPlan!),
                      ),
                      const SizedBox(width: 32),
                      Expanded(
                        flex: 2,
                        child: CheckoutOrderSummaryCard(
                          plan: state.selectedPlan!,
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      CheckoutFormSection(plan: state.selectedPlan!),
                      const SizedBox(height: 32),
                      CheckoutOrderSummaryCard(plan: state.selectedPlan!),
                    ],
                  ),
              ],
            ).webMax(maxWidth: 1200),
          );
        },
      );

  Future<void> _handlePaymentRedirect(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
        webOnlyWindowName: '_self',
      );
    }
  }
}
