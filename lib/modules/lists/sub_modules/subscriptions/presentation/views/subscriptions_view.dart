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
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/available_plans_page.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/subscriptions_history_page.dart';
// Removed duplicate imports
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

@RoutePage()
class SubscriptionsView extends StatelessWidget {
  const SubscriptionsView({
    @QueryParam('initialIndex') this.initialIndex = 0,
    super.key,
  });
  final int initialIndex;

  @override
  Widget build(BuildContext context) => BlocProvider<SubscriptionsCubit>(
    create: (BuildContext context) => SubscriptionsCubit(
      subscriptionRepository: SubscriptionRepository(
        apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      ),
    )..init(),
    child: _LocaleBenefitsLoader(
      child: BlocListener<SubscriptionsCubit, SubscriptionsState>(
        listenWhen: (SubscriptionsState previous, SubscriptionsState current) =>
            previous.availablePlansStatus != current.availablePlansStatus ||
            previous.subscriptionsHistoryStatus !=
                current.subscriptionsHistoryStatus,
        listener: (BuildContext context, SubscriptionsState state) {
          if ((state.availablePlansStatus.isFailure &&
                  state.errorMessage != null &&
                  state.availablePlans.isNotEmpty) ||
              (state.subscriptionsHistoryStatus.isFailure &&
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
                context.router.pop(state.hasSubscriptionChanged);
              }
            },
            child: DefaultTabController(
              length: 2,
              initialIndex: (initialIndex == 0 || initialIndex == 1)
                  ? initialIndex
                  : 0,
              child: Container(
                decoration: kLinearGradientDecoration,
                child: Scaffold(
                  appBar: AppBar(
                    title: Text(LocaleKeys.subscriptions.tr()),
                    bottom: TabBar(
                      tabs: <Widget>[
                        Tab(text: LocaleKeys.available.tr()),
                        Tab(text: LocaleKeys.history.tr()),
                      ],
                      dividerHeight: 0,
                    ),
                  ),
                  body: const TabBarView(
                    children: <Widget>[
                      AvailablePlansPage(),
                      SubscriptionsHistoryPage(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A widget that triggers loading categorized benefits for the current locale.
class _LocaleBenefitsLoader extends StatefulWidget {
  const _LocaleBenefitsLoader({required this.child});
  final Widget child;

  @override
  State<_LocaleBenefitsLoader> createState() => _LocaleBenefitsLoaderState();
}

class _LocaleBenefitsLoaderState extends State<_LocaleBenefitsLoader> {
  Locale? _lastLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Locale locale = context.locale;
    if (_lastLocale != locale) {
      _lastLocale = locale;
      // This read doesn't listen; it's safe here and will re-run when locale changes.
      context.read<SubscriptionsCubit>().loadCategorizedBenefits(
        languageCode: locale.languageCode,
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
