import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/repos/subscription_repository.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_state.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/subscriptions_history_page.dart';
// Removed duplicate imports
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

@RoutePage()
class SubscriptionsView extends StatelessWidget {
  const SubscriptionsView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<SubscriptionsCubit>(
    create: (BuildContext context) => SubscriptionsCubit(
      subscriptionRepository: SubscriptionRepository(
        apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      ),
    )..init(),
    child: BlocListener<SubscriptionsCubit, SubscriptionsState>(
      listenWhen: (SubscriptionsState previous, SubscriptionsState current) =>
          previous.subscriptionsHistoryStatus !=
          current.subscriptionsHistoryStatus,
      listener: (BuildContext context, SubscriptionsState state) {
        if ((state.subscriptionsHistoryStatus.isFailure &&
            state.errorMessage != null &&
            state.subscriptionsHistory.isNotEmpty)) {
          CustomSnackBar.error(context, message: state.errorMessage!);
        }
      },
      child: BlocBuilder<SubscriptionsCubit, SubscriptionsState>(
        builder: (BuildContext context, SubscriptionsState state) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, Object? result) async {
            if ((!didPop) && context.router.canPop()) {
              context.router.pop();
            }
          },
          child: Container(
            decoration: kLinearGradientDecoration,
            child: Scaffold(
              appBar: AppBar(title: Text(LocaleKeys.subscriptions_record.tr())),
              body:  SubscriptionsHistoryPage(),
            ),
          ),
        ),
      ),
    ),
  );
}
