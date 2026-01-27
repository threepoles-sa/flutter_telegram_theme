import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/payment_verification_result.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscription_management_cubit.dart';
import 'package:salon_template/routes/deep_links.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';

@RoutePage()
class PaymentResultView extends StatefulWidget {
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

  @override
  State<PaymentResultView> createState() => _PaymentResultViewState();
}

class _PaymentResultViewState extends State<PaymentResultView> {
  late final SubscriptionManagementCubit _cubit;

  bool _isVerifying = false;
  String? _errorMessage;
  PaymentVerificationResult? _result;
  String? _transactionId;

  @override
  void initState() {
    super.initState();
    _cubit = SubscriptionManagementCubit();
    _extractTransactionIdAndVerify();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void _extractTransactionIdAndVerify() {
    // Try multiple possible parameter names from route args
    _transactionId = widget.tapId ??
        widget.id ??
        widget.transactionId ??
        widget.gatewayTransactionId;

    if (_transactionId != null && _transactionId!.isNotEmpty) {
      _verifyPayment();
    } else {
      setState(() {
        _errorMessage = LocaleKeys.payment_was_not_completed.tr();
      });
    }
  }

  Future<void> _verifyPayment() async {
    if (_transactionId == null) return;

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    final PaymentVerificationResult? result = await _cubit.verifyPayment(
      _transactionId!,
    );

    setState(() {
      _isVerifying = false;
      _result = result;
      if (result == null) {
        _errorMessage = LocaleKeys.error_happened.tr();
      }
    });
  }

  void _navigateToSubscriptions() {
    // Navigate back to subscriptions - try popping first
    if (context.router.canPop()) {
      context.router.popUntilRouteWithPath(DeepLinks.subscriptions);
    } else {
      // If direct URL access, navigate to home
      context.router.pushPath('/${DeepLinks.navigationBar}');
    }
  }

  void _retryPayment() {
    if (_result?.retryUrl != null) {
      // Navigate to the retry URL directly using pushPath
      context.router.pushPath('/${DeepLinks.checkout}/${_result!.retryUrl}');
    } else {
      _navigateToSubscriptions();
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: kLinearGradientDecoration,
    child: Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.payment.tr()),
        leading: NavigationHelper.buildBackButton(context),
      ),
      body: BlocProvider<SubscriptionManagementCubit>.value(
        value: _cubit,
        child: _buildBody(context),
      ),
    ),
  );

  Widget _buildBody(BuildContext context) {
    if (_isVerifying) {
      return _buildLoadingState(context);
    }

    if (_errorMessage != null && _result == null) {
      return _buildErrorState(context, _errorMessage!);
    }

    if (_result != null) {
      return _result!.success
          ? _buildSuccessState(context)
          : _buildFailureState(context);
    }

    return _buildLoadingState(context);
  }

  Widget _buildLoadingState(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        const CircularProgressIndicator(),
        const SizedBox(height: 24),
        Text(
          LocaleKeys.loading.tr(),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    ),
  );

  Widget _buildSuccessState(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.symmetric(
      horizontal: context.isLargerThanTablet ? 48 : 24,
      vertical: context.isLargerThanTablet ? 48 : 32,
    ),
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(
            Icons.check_circle_outline,
            color: Colors.green,
            size: 80,
          ),
          const SizedBox(height: 24),
          Text(
            LocaleKeys.payment_successful.tr(),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            LocaleKeys.subscription_created_successfully.tr(),
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: 250,
            child: ElevatedButton(
              onPressed: _navigateToSubscriptions,
              child: Text(LocaleKeys.subscription.tr()),
            ),
          ),
        ],
      ).webMax(maxWidth: 500),
    ),
  );

  Widget _buildFailureState(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.symmetric(
      horizontal: context.isLargerThanTablet ? 48 : 24,
      vertical: context.isLargerThanTablet ? 48 : 32,
    ),
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(
            Icons.error_outline,
            color: Colors.red,
            size: 80,
          ),
          const SizedBox(height: 24),
          Text(
            LocaleKeys.payment_failed.tr(),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            _result?.message ?? LocaleKeys.payment_was_not_completed.tr(),
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          if (_result?.retryUrl != null) ...<Widget>[
            SizedBox(
              width: 250,
              child: ElevatedButton(
                onPressed: _retryPayment,
                child: Text(LocaleKeys.retry.tr()),
              ),
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            width: 250,
            child: OutlinedButton(
              onPressed: _navigateToSubscriptions,
              child: Text(LocaleKeys.subscription.tr()),
            ),
          ),
        ],
      ).webMax(maxWidth: 500),
    ),
  );

  Widget _buildErrorState(BuildContext context, String message) =>
      SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: context.isLargerThanTablet ? 48 : 24,
          vertical: context.isLargerThanTablet ? 48 : 32,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.warning_amber_outlined,
                color: Colors.orange,
                size: 80,
              ),
              const SizedBox(height: 24),
              Text(
                LocaleKeys.error.tr(),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                message,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: 250,
                child: ElevatedButton(
                  onPressed: _navigateToSubscriptions,
                  child: Text(LocaleKeys.subscription.tr()),
                ),
              ),
            ],
          ).webMax(maxWidth: 500),
        ),
      );
}
