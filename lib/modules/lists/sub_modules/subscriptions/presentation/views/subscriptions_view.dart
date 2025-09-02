import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/repos/subscription_repository.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/services/tap_payment_service.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_state.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/available_plans_page.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/subscriptions_history_page.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/helper/app_permission_helper.dart';

@RoutePage()
class SubscriptionsView extends StatefulWidget {
  const SubscriptionsView({
    @QueryParam('initialIndex') this.initialIndex = 0,
    super.key,
  });
  final int initialIndex;

  @override
  State<SubscriptionsView> createState() => _SubscriptionsViewState();
}

class _SubscriptionsViewState extends State<SubscriptionsView> {
  @override
  void initState() {
    super.initState();
    AppPermissionHelper.requestPermission(
      appPermission: AppPermission.camera,
      onGranted: () {},
      onDenied: () {
        CustomSnackBar.warning(
          context,
          message: LocaleKeys.you_cannot_use_card_scanner.tr(),
        );
      },
      onPermanentlyDenied: () {
        CustomSnackBar.warning(
          context,
          message: LocaleKeys.you_cannot_use_card_scanner.tr(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => BlocProvider<SubscriptionsCubit>(
        create: (BuildContext context) => SubscriptionsCubit(
          subscriptionRepository: SubscriptionRepository(
            apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            paymentService: TapPaymentService(),
          ),
        )..init(),
        child: BlocListener<SubscriptionsCubit, SubscriptionsState>(
          listenWhen: (
            SubscriptionsState previous,
            SubscriptionsState current,
          ) =>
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
            builder: (BuildContext context, SubscriptionsState state) =>
                PopScope(
              canPop: false,
              onPopInvokedWithResult: (bool didPop, Object? result) async {
                if ((!didPop) && context.router.canPop()) {
                  context.router.pop(state.hasSubscriptionChanged);
                }
              },
              child: DefaultTabController(
                length: 2,
                initialIndex:
                    (widget.initialIndex == 0 || widget.initialIndex == 1)
                        ? widget.initialIndex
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
      );
}
