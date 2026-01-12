import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_history_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscription_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/account_info_card.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/current_subscription_card.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/subscription_file_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/subscription_history_table.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/subscription_plans_dialog.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Main body for subscription management (Web only).
class SubscriptionManagementBody extends StatefulWidget {
  const SubscriptionManagementBody({super.key});

  @override
  State<SubscriptionManagementBody> createState() =>
      _SubscriptionManagementBodyState();
}

class _SubscriptionManagementBodyState
    extends State<SubscriptionManagementBody> {
  int _historyPage = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SubscriptionManagementCubit>().loadInitialData();
      context.read<SubscriptionManagementCubit>().loadSubscriptionHistory();
    });
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<SubscriptionManagementCubit, SubscriptionManagementState>(
    listener: _handleStateChanges,
    builder: (BuildContext context, SubscriptionManagementState state) {
      // Wait until all loading is complete
      if (!state.allLoadingComplete) {
        return Skeletonizer(
          enabled: true,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _buildTopSection(
                    state,
                    context.isLargerThanTablet,
                    isLoading: true,
                  ),
                  const SizedBox(height: 24),
                  SubscriptionHistoryTable(
                    availablePlans: state.plans,
                    history: SubscriptionHistory.dummy(),
                    isLoading: false,
                    downloadingSubscriptionId: null,
                    onNextPage: _loadNextPage,
                    onPreviousPage: _loadPreviousPage,
                    onDownloadInvoice: _downloadInvoice,
                    onRequestRefund: _showRefundDialog,
                  ),
                  const SizedBox(height: 32),
                ],
              ).webMax(maxWidth: 1200),
            ),
          ),
        );
      }

      // All failed - show global error
      if (state.allFailed) {
        return ErrorStateWidget(
          errorMessage: state.plansError ?? 
              state.currentSubscriptionError ?? 
              state.historyError ?? 
              LocaleKeys.error_happened.tr(),
          onRetry: () {
            context.read<SubscriptionManagementCubit>().retryAllLoading();
          },
        );
      }

      // Some succeeded - show content with inline errors
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Account Info + Current Subscription
              _buildTopSection(
                state,
                context.isLargerThanTablet,
                isLoading: false,
              ),
              const SizedBox(height: 24),
              // History Table with inline error handling
              if (state.historyStatus.isFailure)
                ErrorStateWidget(
                  errorMessage: state.historyError ?? LocaleKeys.error_happened.tr(),
                  onRetry: () {
                    context.read<SubscriptionManagementCubit>().loadSubscriptionHistory();
                  },
                )
              else
                SubscriptionHistoryTable(
                  availablePlans: state.plans,
                  history: state.history,
                  isLoading: false,
                  downloadingSubscriptionId: state.downloadingSubscriptionId,
                  onNextPage: _loadNextPage,
                  onPreviousPage: _loadPreviousPage,
                  onDownloadInvoice: _downloadInvoice,
                  onRequestRefund: _showRefundDialog,
                ),
              const SizedBox(height: 32),
            ],
          ).webMax(maxWidth: 1200),
        ),
      );
    },
  );

  Widget _buildTopSection(
    SubscriptionManagementState state,
    bool isDesktop, {
    required bool isLoading,
  }) {
    final Widget accountCard = AccountInfoCard(
      referralCode: isLoading ? 'SHAREDK-1234' : state.referralCode,
      onAddSubscription: _showAddSubscriptionDialog,
    );

    final Widget? subscriptionCard = isLoading
        ? CurrentSubscriptionCard(
            subscription: Subscription.dummy(),
            availablePlans: state.plans,
          )
        : state.currentSubscription != null
        ? CurrentSubscriptionCard(
            subscription: state.currentSubscription!,
            availablePlans: state.plans,
            onRequestRefund: () =>
                _showRefundDialog(state.currentSubscription!.id),
          )
        : null;

    if (isDesktop) {
      // Side-by-side on desktop: Account = flex 1, Subscription = flex 2
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Flexible(flex: 1, child: accountCard),
            if (subscriptionCard != null) ...<Widget>[
              const SizedBox(width: 16),
              Flexible(flex: 2, child: subscriptionCard),
            ],
          ],
        ),
      );
    } else {
      // Stacked on tablet/mobile
      return Column(
        children: <Widget>[
          accountCard,
          if (subscriptionCard != null) ...<Widget>[
            const SizedBox(height: 16),
            subscriptionCard,
          ],
        ],
      );
    }
  }

  void _handleStateChanges(
    BuildContext context,
    SubscriptionManagementState state,
  ) {
    // No global listener needed - errors are handled inline
  }

  void _loadNextPage() {
    _historyPage++;
    context.read<SubscriptionManagementCubit>().loadSubscriptionHistory(
      page: _historyPage,
    );
  }

  void _loadPreviousPage() {
    if (_historyPage > 1) {
      _historyPage--;
      context.read<SubscriptionManagementCubit>().loadSubscriptionHistory(
        page: _historyPage,
      );
    }
  }

  void _showAddSubscriptionDialog() {
    SubscriptionPlansDialog.show(context);
  }

  Future<void> _downloadInvoice(String subscriptionId) async {
    final Uint8List? bytes = await context
        .read<SubscriptionManagementCubit>()
        .downloadInvoice(subscriptionId);

    if (bytes != null && mounted) {
      await saveSubscriptionFile(
        bytes: bytes,
        fileName: 'invoice_$subscriptionId.pdf',
        onSuccess: () {},
        onError: () {
          CustomSnackBar.error(
            context,
            message: LocaleKeys.error_happened.tr(),
          );
        },
      );
    } else if (mounted) {
      CustomSnackBar.error(
        context,
        message: LocaleKeys.error_happened.tr(),
      );
    }
  }

  Future<void> _showRefundDialog(String subscriptionId) async {
    final TextEditingController reasonController = TextEditingController();

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(LocaleKeys.request_refund.tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(LocaleKeys.refund_confirmation_message.tr()),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: LocaleKeys.refund_reason.tr(),
                hintText: LocaleKeys.refund_reason_hint.tr(),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(LocaleKeys.cancel.tr()),
          ),
          IndicatorButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            isLoading: false,
            text: LocaleKeys.request_refund.tr(),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final bool success = await context
          .read<SubscriptionManagementCubit>()
          .requestRefund(subscriptionId, reason: reasonController.text);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(LocaleKeys.refund_submitted.tr())),
        );
      }
    }

    reasonController.dispose();
  }
}
