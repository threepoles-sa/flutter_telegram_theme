import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/payment_verification_result.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscription_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/payment_result/generic_payment_result_widget.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:skeletonizer/skeletonizer.dart';

@RoutePage()
class PaymentResultView extends StatelessWidget {
  final String? tapId;
  final String? id;
  final String? transactionId;
  final String? gatewayTransactionId;

  const PaymentResultView({
    super.key,
    @QueryParam('tap_id') this.tapId,
    @QueryParam('id') this.id,
    @QueryParam('transaction_id') this.transactionId,
    @QueryParam('gateway_transaction_id') this.gatewayTransactionId,
  });

  String? get _effectiveTransactionId =>
      tapId ?? id ?? transactionId ?? gatewayTransactionId;

  void _navigateToSubscriptions(BuildContext context) {
    context.router.replace(const SubscriptionsRoute());
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: linearGradientDecoration(context),
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: NavigationHelper.buildBackButton(context),
        title: Text(LocaleKeys.payment.tr()),
      ),
      body: BlocProvider<SubscriptionManagementCubit>(
        create: (BuildContext context) {
          final SubscriptionManagementCubit cubit =
              SubscriptionManagementCubit();
          if (_effectiveTransactionId != null &&
              _effectiveTransactionId!.isNotEmpty) {
            cubit.verifyPayment(_effectiveTransactionId!);
          }
          return cubit;
        },
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
              child: _PaymentResultContent(
                transactionId: _effectiveTransactionId,
                onNavigate: () => _navigateToSubscriptions(context),
              ).webMax(maxWidth: 640),
            ),
          ),
        ),
      ),
    ),
  );
}

class _PaymentResultContent extends StatelessWidget {
  const _PaymentResultContent({
    required this.transactionId,
    required this.onNavigate,
  });

  final String? transactionId;
  final VoidCallback onNavigate;

  @override
  Widget build(BuildContext context) {
    if (transactionId == null || transactionId!.isEmpty) {
      return GenericPaymentResultWidget(
        type: PaymentResultType.notFound,
        onPressed: onNavigate,
      );
    }
    return BlocBuilder<
      SubscriptionManagementCubit,
      SubscriptionManagementState
    >(
      builder: (BuildContext context, SubscriptionManagementState state) {
        Widget content;

        if (state.verificationResult != null) {
          final PaymentVerificationResult result = state.verificationResult!;
          if (result.success) {
            content = GenericPaymentResultWidget(
              type: PaymentResultType.success,
              onPressed: onNavigate,
            );
          } else if (result.isCancelled) {
            content = GenericPaymentResultWidget(
              type: PaymentResultType.cancelled,
              onPressed: onNavigate,
            );
          } else {
            content = GenericPaymentResultWidget(
              type: PaymentResultType.failure,
              onPressed: onNavigate,
              message: result.message,
            );
          }
        } else {
          // Default/Loading state placeholder or Not Found
          if (state.checkoutStatus.isLoading ||
              state.checkoutStatus == RequestStatus.initial) {
            // Use Success type as the skeleton template logic requested
            content = GenericPaymentResultWidget(
              type: PaymentResultType.success,
              onPressed: () {},
            );
          } else {
            content = GenericPaymentResultWidget(
              type: PaymentResultType.notFound,
              onPressed: onNavigate,
            );
          }
        }

        return Skeletonizer(
          enabled:
              state.checkoutStatus.isLoading ||
              state.checkoutStatus == RequestStatus.initial,
          child: content,
        );
      },
    );
  }
}
