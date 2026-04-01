import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_model.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Badge widget to display subscription status.
class SubscriptionStatusBadge extends StatelessWidget {
  const SubscriptionStatusBadge({required this.status, super.key});

  final SubscriptionStatus status;

  @override
  Widget build(BuildContext context) => Skeleton.leaf(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _backgroundColor(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(_icon, size: 14, color: _foregroundColor(context)),
          const SizedBox(width: 6),
          Text(
            _label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: _foregroundColor(context),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    ),
  );

  String get _label {
    switch (status) {
      case SubscriptionStatus.active:
        return LocaleKeys.subscription_active.tr();
      case SubscriptionStatus.cancelled:
        return LocaleKeys.subscription_cancelled.tr();
      case SubscriptionStatus.expired:
        return LocaleKeys.subscription_expired.tr();
      case SubscriptionStatus.pending:
        return LocaleKeys.subscription_pending.tr();
      case SubscriptionStatus.inactive:
        return LocaleKeys.inactive.tr();
    }
  }

  IconData get _icon {
    switch (status) {
      case SubscriptionStatus.active:
        return Icons.check_circle_outline;
      case SubscriptionStatus.cancelled:
        return Icons.cancel_outlined;
      case SubscriptionStatus.expired:
        return Icons.access_time;
      case SubscriptionStatus.pending:
        return Icons.hourglass_empty;
      case SubscriptionStatus.inactive:
        return Icons.block;
    }
  }

  Color _backgroundColor(BuildContext context) {
    switch (status) {
      case SubscriptionStatus.active:
        return context.appColors.successIndicatorContainer;
      case SubscriptionStatus.cancelled:
        return context.appColors.errorContainer;
      case SubscriptionStatus.expired:
        return context.appColors.warningContainer;
      case SubscriptionStatus.pending:
        return context.appColors.timelineStatusBackground.withValues(
          alpha: 0.15,
        );
      case SubscriptionStatus.inactive:
        return context.appColors.surfaceContainerHigh;
    }
  }

  Color _foregroundColor(BuildContext context) {
    switch (status) {
      case SubscriptionStatus.active:
        return context.appColors.statusSuccess;
      case SubscriptionStatus.cancelled:
        return context.appColors.error;
      case SubscriptionStatus.expired:
        return context.appColors.warning;
      case SubscriptionStatus.pending:
        return context.appColors.warning;
      case SubscriptionStatus.inactive:
        return context.appColors.onSurfaceVariant;
    }
  }
}
