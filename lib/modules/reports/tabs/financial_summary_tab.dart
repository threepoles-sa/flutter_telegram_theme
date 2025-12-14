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
          context.read<ReportsCubit>().fetchFinancialSummary();
        } catch (_) {
          // ignore if cubit isn't available in this context yet
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: FinancialSummaryView(currency: widget.currency),
    );
  }
}
