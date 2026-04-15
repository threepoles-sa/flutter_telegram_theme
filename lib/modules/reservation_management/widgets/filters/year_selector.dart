import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/themes/v2/app_colors.dart';

class YearSelector extends StatefulWidget {
  final DateTime selectedYear;
  final ValueChanged<DateTime> onYearSelected;

  const YearSelector({
    required this.selectedYear,
    required this.onYearSelected,
    super.key,
  });

  @override
  State<YearSelector> createState() => _YearSelectorState();
}

class _YearSelectorState extends State<YearSelector> {
  final ScrollController _yearListController = ScrollController();
  bool _didInitialJump = false;
  bool _isLoadingMoreYears = false;
  late List<int> _years;

  @override
  void initState() {
    super.initState();
    final int centerYear = widget.selectedYear.year;
    _years = _buildYearRange(centerYear);
    _yearListController.addListener(_handleYearScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _jumpToSelectedYear();
    });
  }

  @override
  void dispose() {
    _yearListController.removeListener(_handleYearScroll);
    _yearListController.dispose();
    super.dispose();
  }

  List<int> _buildYearRange(int centerYear) {
    const int range = 11; // show 5 previous, selected, 5 next
    const int half = range ~/ 2;
    return List<int>.generate(range, (int i) => centerYear - half + i);
  }

  void _jumpToSelectedYear() {
    if (_didInitialJump || !_yearListController.hasClients) {
      return;
    }

    final int centerYear = widget.selectedYear.year;
    final int index = _years.indexWhere((int y) => y == centerYear);

    if (index == -1) {
      return;
    }

    const double itemWidth = 70.0; // approximate item width
    final double offset =
        (index * itemWidth) -
        (MediaQuery.of(context).size.width / 2) +
        (itemWidth / 2);

    _yearListController.jumpTo(
      offset.clamp(0.0, _yearListController.position.maxScrollExtent),
    );
    _didInitialJump = true;
  }

  void _handleYearScroll() {
    _maybeLoadMoreYears();
  }

  void _maybeLoadMoreYears() {
    if (!_yearListController.hasClients || _isLoadingMoreYears) return;

    const double threshold = 150.0;
    final double maxExtent = _yearListController.position.maxScrollExtent;
    final double offset = _yearListController.offset;

    if (maxExtent - offset <= threshold) {
      _appendNextYears();
      return;
    }
  }

  void _appendNextYears() {
    if (_isLoadingMoreYears) return;
    _isLoadingMoreYears = true;

    final int lastYear = _years.last;
    final List<int> nextYears = List<int>.generate(
      5,
      (int index) => lastYear + index + 1,
    );

    setState(() {
      _years = <int>[..._years, ...nextYears];
    });

    _isLoadingMoreYears = false;
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AppColors colors = context.appColors;
    final int centerYear = widget.selectedYear.year;

    return SizedBox(
      height: 56,
      child: ListView.separated(
        controller: _yearListController,
        scrollDirection: Axis.horizontal,
        itemCount: _years.length,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        separatorBuilder: (BuildContext context, int i) =>
            const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int i) {
          final int year = _years[i];
          final bool isSelected = year == centerYear;

          return GestureDetector(
            onTap: () {
              // Preserve month/day from the provided selectedYear when selecting a new year
              widget.onYearSelected(
                DateTime(year, widget.selectedYear.month, widget.selectedYear.day),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: isSelected
                  ? BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(kBorderRadius),
                      border: Border.all(color: colors.primary),
                    )
                  : BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(kBorderRadius),
                    ),
              child: Center(
                child: Text(
                  year.toString(),
                  style: textTheme.bodyLarge
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
