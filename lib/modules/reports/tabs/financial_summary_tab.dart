part of '../reports_view.dart';

/// Lightweight tab that hosts the FinancialSummaryView.
class FinancialSummaryTab extends StatefulWidget {
  final String dateFormat;
  final String currency;
  final TextStyle? chartsTextStyle;
  final TextDirection textDirection;
  final ShareekEventTags eventTags;
  final EventSender? eventSender;

  const FinancialSummaryTab({
    required this.dateFormat,
    required this.currency,
    required this.chartsTextStyle,
    required this.textDirection,
    required this.eventTags,
    this.eventSender,
    super.key,
  });

  // The FinancialSummaryView handles its own loading/error states.
  @override
  State<FinancialSummaryTab> createState() => _FinancialSummaryTabState();
}

class _FinancialSummaryTabState extends State<FinancialSummaryTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // Fetch financial summary when this tab is first created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        try {
          final ReportsCubit cubit = context.read<ReportsCubit>();
          cubit.fetchFinancialSummary();
          // campaign statistics will be loaded by fetchFinancialSummary as well
        } catch (_) {
          // ignore if cubit isn't available in this context yet
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final TextTheme textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: EasyRefresh.builder(
        key: const ValueKey('list_view_refresh'),
        refreshOnStart: false,
        resetAfterRefresh: true,
        callRefreshOverOffset: 50,
        scrollBehaviorBuilder: (ScrollPhysics? physics) =>
            const BouncingScrollBehavior(),
        header: ClassicHeader(
          position: IndicatorPosition.locator,
          showMessage: false,
          safeArea: true,
          clamping: false,
          spacing: 0,
          triggerOffset: 24,
          textBuilder:
              (BuildContext context, IndicatorState state, String text) =>
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      text,
                      style: textTheme.titleMedium?.copyWith(
                        color: kDarkWhiteColor500,
                      ),
                    ),
                  ),
          dragText: LocaleKeys.pull_to_refresh.tr(),
          armedText: LocaleKeys.drop_to_refresh.tr(),
          readyText: LocaleKeys.refreshing.tr(),
          processingText: LocaleKeys.refreshing.tr(),
          processedText: LocaleKeys.refreshed_successfully.tr(),
          failedText: LocaleKeys.failed_refreshed.tr(),
          noMoreText: LocaleKeys.no_more_data.tr(),
          messageText: LocaleKeys.loading.tr(),
        ),
        onRefresh: () async {
          try {
            await context.read<ReportsCubit>().fetchFinancialSummary();
          } catch (_) {
            // ignore: avoid_print
          }
        },
        childBuilder: (BuildContext context, ScrollPhysics physics) =>
            FinancialSummaryView(
              currency: widget.currency,
              scrollPhysics: physics,
            ),
      ),
    );
  }
}
