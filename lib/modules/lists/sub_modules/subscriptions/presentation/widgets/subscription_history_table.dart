import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_history_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_plan_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/subscription_status_badge.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

/// Table widget for displaying subscription history.
class SubscriptionHistoryTable extends StatelessWidget {
  const SubscriptionHistoryTable({
    required this.history,
    required this.isLoading,
    this.availablePlans,
    this.onNextPage,
    this.onPreviousPage,
    this.onDownloadInvoice,
    this.onRequestRefund,
    this.downloadingSubscriptionId,
    super.key,
  });

  final SubscriptionHistory? history;
  final List<SubscriptionPlan>? availablePlans;
  final bool isLoading;
  final String? downloadingSubscriptionId;
  final VoidCallback? onNextPage;
  final VoidCallback? onPreviousPage;
  final void Function(String subscriptionId)? onDownloadInvoice;
  final void Function(String subscriptionId)? onRequestRefund;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    // Remove the clipBehavior unless strictly necessary, it might clip shadows.
    // Container clipBehavior defaults to none.
    // We used clipBehavior.antiAlias in previous version.
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(kBorderRadius),
        border: Border.all(color: context.appColors.outline),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: context.appColors.shadow.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              LocaleKeys.subscriptions_record.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Skeletonizer(
            enabled: isLoading,
            child: (history == null || history!.items.isEmpty) && isLoading
                ? _buildTable(context, isDummy: true)
                : (history == null || history!.items.isEmpty)
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        LocaleKeys.there_is_no_data.tr(),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: context.appColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                : Column(
                    children: <Widget>[
                      _buildTable(context),
                      _buildPagination(context),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(BuildContext context, {bool isDummy = false}) {
    final ThemeData theme = Theme.of(context);
    final AppColors appColors = context.appColors;
    final List<Subscription> items = isDummy
        ? List<Subscription>.generate(5, (_) => Subscription.dummy())
        : history!.items;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        // Handle infinite width gracefully
        final double minWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 1000.0;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: minWidth),
            child: Theme(
              data: Theme.of(context).copyWith(
                dividerColor: appColors.outlineVariant,
                dividerTheme: DividerThemeData(
                  color: appColors.outlineVariant,
                  space: 1,
                  thickness: 1,
                  indent: 0,
                  endIndent: 0,
                ),
              ),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  appColors.surfaceContainerLowest,
                ),
                headingTextStyle: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                dataTextStyle: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 16,
                ),
                dividerThickness: 1,
                dataRowMinHeight: 64,
                dataRowMaxHeight: 64,
                headingRowHeight: 56,
                dataRowColor: WidgetStateProperty.all(appColors.surface),
                horizontalMargin: 24,
                columnSpacing: 24,
                columns: <DataColumn>[
                  DataColumn(label: Text(LocaleKeys.plan.tr())),
                  DataColumn(label: Text(LocaleKeys.amount.tr())),
                  DataColumn(label: Text(LocaleKeys.status.tr())),
                  DataColumn(label: Text(LocaleKeys.start_date.tr())),
                  DataColumn(label: Text(LocaleKeys.end_date.tr())),
                  DataColumn(
                    label: Text(LocaleKeys.cancellation_date.tr()),
                  ), // New column for cancellation date
                  DataColumn(label: Text(LocaleKeys.auto_renew.tr())),
                  DataColumn(label: Text(LocaleKeys.invoice.tr())),
                  DataColumn(label: Text(LocaleKeys.quick_actions.tr())),
                ],
                rows: items
                    .map(
                      (Subscription sub) => DataRow(
                        cells: <DataCell>[
                          DataCell(Text(_getPlanName(sub))),
                          DataCell(
                            MoneyText(
                              value: sub.amount,
                              currency: sub.currency,
                              valueStyle: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          DataCell(SubscriptionStatusBadge(status: sub.status)),
                          DataCell(
                            Text(
                              sub.status == SubscriptionStatus.cancelled
                                  ? '-'
                                  : _formatDate(sub.startDate),
                            ),
                          ),
                          DataCell(
                            Text(
                              sub.status == SubscriptionStatus.cancelled
                                  ? '-'
                                  : _formatDate(sub.endDate),
                            ),
                          ),
                          DataCell(
                            Text(
                              sub.cancellationDate != null
                                  ? _formatDate(sub.cancellationDate!)
                                  : '-',
                            ),
                          ), // New cell for cancellation date
                          DataCell(
                            _buildAutoRenewCell(context, sub.autoRenewEnabled),
                          ),
                          DataCell(_buildInvoiceButton(context, sub)),
                          DataCell(_buildActionsCell(context, sub)),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAutoRenewCell(BuildContext context, bool enabled) =>
      Skeleton.leaf(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: enabled
                ? context.appColors.successIndicatorContainer
                : context.appColors.surfaceContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                enabled ? Icons.autorenew : Icons.cancel_outlined,
                size: 14,
                color: enabled
                    ? context.appColors.statusSuccess
                    : context.appColors.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(
                enabled ? LocaleKeys.enabled.tr() : LocaleKeys.disabled.tr(),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: enabled
                      ? context.appColors.statusSuccess
                      : context.appColors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildInvoiceButton(BuildContext context, Subscription sub) {
    final bool isDownloading = downloadingSubscriptionId == sub.id;
    final Color buttonColor = isDownloading
        ? context.appColors.primaryVariant.withValues(alpha: 0.3)
        : context.appColors.primaryVariant;

    return Skeleton.shade(
      child: OutlinedButton.icon(
        onPressed: (onDownloadInvoice != null && !isDownloading)
            ? () => onDownloadInvoice!(sub.id)
            : null,
        icon: isDownloading
            ? SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    context.appColors.primaryVariant,
                  ),
                ),
              )
            : Icon(
                Icons.download_rounded,
                size: 16,
                color: context.appColors.primaryVariant,
              ),
        label: Text(
          isDownloading
              ? LocaleKeys.downloading.tr()
              : LocaleKeys.download.tr(),
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: buttonColor, fontSize: 14),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: buttonColor.withValues(alpha: 0.5)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }

  Widget _buildActionsCell(BuildContext context, Subscription sub) {
    if (!sub.canRefund) {
      return const SizedBox.shrink();
    }

    return Skeleton.shade(
      child: OutlinedButton(
        onPressed: onRequestRefund != null
            ? () => onRequestRefund!(sub.id)
            : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: context.appColors.primaryVariant,
          side: BorderSide(color: context.appColors.primaryVariant),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          LocaleKeys.refund.tr(),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 14,
            color: context.appColors.primaryVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildPagination(BuildContext context) {
    final Color greyColor = context.appColors.onSurfaceVariant;
    final Color borderColor = context.appColors.inputBorder;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.appColors.outline)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Skeleton.shade(
            child: OutlinedButton(
              onPressed: history!.hasPreviousPage ? onPreviousPage : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: history!.hasPreviousPage
                    ? context.appColors.onSurface
                    : greyColor,
                side: BorderSide(
                  color: history!.hasPreviousPage
                      ? context.appColors.onSurface
                      : borderColor,
                ),
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(kBorderRadius),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(
                LocaleKeys.previous.tr(),
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontSize: 14),
              ),
            ),
          ),
          Text(
            '${history!.page} / ${history!.totalPages}',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          Skeleton.shade(
            child: OutlinedButton(
              onPressed: history!.hasNextPage ? onNextPage : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: history!.hasNextPage
                    ? context.appColors.onSurface
                    : greyColor,
                side: BorderSide(
                  color: history!.hasNextPage
                      ? context.appColors.onSurface
                      : borderColor,
                ),
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(kBorderRadius),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(
                LocaleKeys.next.tr(),
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) {
      return '-';
    }
    return DateFormat('yyyy/MM/dd').format(date);
  }

  String _getPlanName(Subscription sub) {
    if (availablePlans == null || availablePlans!.isEmpty) {
      return sub.amount == 0
          ? LocaleKeys.free.tr().toUpperCase()
          : sub.planName;
    }

    // Try to find by subscriptionPlanId first
    if (sub.subscriptionPlanId != null) {
      final SubscriptionPlan? planById = availablePlans!.firstWhereOrNull(
        (SubscriptionPlan p) =>
            p.id.toString() == sub.subscriptionPlanId.toString(),
      );
      if (planById != null && planById.planName.isNotEmpty) {
        return planById.planName;
      }
    }

    // Try to find by planName (in case it's actually a name, not an ID)
    final SubscriptionPlan? planByName = availablePlans!.firstWhereOrNull(
      (SubscriptionPlan p) =>
          p.planName.toLowerCase() == sub.planName.toLowerCase(),
    );
    if (planByName != null) {
      return planByName.planName;
    }

    // Finally, try matching planName as ID
    final SubscriptionPlan? planByIdFallback = availablePlans!.firstWhereOrNull(
      (SubscriptionPlan p) => p.id.toString() == sub.planName,
    );
    if (planByIdFallback != null && planByIdFallback.planName.isNotEmpty) {
      return planByIdFallback.planName;
    }

    return sub.amount == 0 ? LocaleKeys.free.tr().toUpperCase() : sub.planName;
  }
}
