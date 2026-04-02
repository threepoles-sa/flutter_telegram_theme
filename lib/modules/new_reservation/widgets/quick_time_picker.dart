import 'package:flutter/material.dart';
import 'package:salon_template/themes/v2/app_colors.dart';

class QuickTimePicker extends StatefulWidget {
  final DateTime selected;
  final int intervalMinutes;
  final bool isDisabled;
  final ValueChanged<DateTime> onSelect;

  const QuickTimePicker({
    required this.selected,
    required this.intervalMinutes,
    required this.isDisabled,
    required this.onSelect,
    super.key,
  });

  @override
  State<QuickTimePicker> createState() => _QuickTimePickerState();
}

class _QuickTimePickerState extends State<QuickTimePicker> {
  late final ScrollController _scrollController;
  late List<DateTime> _slots;
  bool _didNormalizeInitial = false;

  // Static variable to preserve scroll position between widget rebuilds
  static double _savedScrollOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController(
      initialScrollOffset: _savedScrollOffset,
    );
    _slots = _generateSlots(widget.selected);

    // Listen to scroll changes to save position
    _scrollController.addListener(() {
      if (_scrollController.hasClients) {
        _savedScrollOffset = _scrollController.offset;
      }
    });

    // Auto-scroll to selected time
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSelectedTime();
      _normalizeSelectionToStepIfNeeded();
    });
  }

  @override
  void didUpdateWidget(covariant QuickTimePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected.year != widget.selected.year ||
        oldWidget.selected.month != widget.selected.month ||
        oldWidget.selected.day != widget.selected.day ||
        oldWidget.intervalMinutes != widget.intervalMinutes) {
      setState(() {
        _slots = _generateSlots(widget.selected);
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToSelectedTime();
        _normalizeSelectionToStepIfNeeded();
      });
    } else if (oldWidget.selected != widget.selected) {
      // Selected time changed externally; keep highlight consistent and normalize if off-step
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToSelectedTime();
        _normalizeSelectionToStepIfNeeded();
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _normalizeSelectionToStepIfNeeded() {
    if (!mounted) {
      return;
    }
    final int step = widget.intervalMinutes <= 0 ? 5 : widget.intervalMinutes;
    final DateTime s = widget.selected;
    final int flooredMinute = (s.minute ~/ step) * step;
    final DateTime aligned = DateTime(
      s.year,
      s.month,
      s.day,
      s.hour,
      flooredMinute,
    );
    // If minutes already aligned, nothing to do
    if (s.year == aligned.year &&
        s.month == aligned.month &&
        s.day == aligned.day &&
        s.hour == aligned.hour &&
        s.minute == aligned.minute) {
      return;
    }
    // Avoid spamming normalization repeatedly in same frame
    if (_didNormalizeInitial && s.difference(aligned).inMinutes == 0) {
      return;
    }
    _didNormalizeInitial = true;
    widget.onSelect(aligned);
  }

  void _scrollToSelectedTime() {
    final DateTime selectedTime = widget.selected;
    final int index = _findNearestSlotIndexForTime(selectedTime);
    if (index >= 0 && _scrollController.hasClients) {
      final int columnIndex = index ~/ 3; // 3 rows per column
      final double itemWidth = 110; // Column width
      final double spacing = 8; // Separator spacing
      final double targetOffset = (columnIndex * (itemWidth + spacing));
      _scrollController.animateTo(
        targetOffset.clamp(0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  int _findNearestSlotIndexForTime(DateTime time) {
    if (_slots.isEmpty) {
      return -1;
    }
    // round down to nearest interval
    final int step = widget.intervalMinutes <= 0 ? 5 : widget.intervalMinutes;
    final DateTime base = DateTime(
      time.year,
      time.month,
      time.day,
      time.hour,
      time.minute,
    );
    final int roundedMinutes = (base.minute ~/ step) * step;
    final DateTime aligned = DateTime(
      base.year,
      base.month,
      base.day,
      base.hour,
      roundedMinutes,
    );
    // find exact aligned index if exists else closest
    int closest = 0;
    int bestDiff = 1 << 30;
    for (int i = 0; i < _slots.length; i++) {
      final DateTime s = _slots[i];
      if (s.hour == aligned.hour && s.minute == aligned.minute) {
        return i;
      }
      final int diff = s.difference(base).inMinutes.abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        closest = i;
      }
    }
    return closest;
  }

  List<DateTime> _generateSlots(DateTime base) {
    // 24 hours full day, 5-minute steps (or widget.intervalMinutes)
    final int step = widget.intervalMinutes <= 0 ? 5 : widget.intervalMinutes;
    final List<DateTime> slots = <DateTime>[];

    final DateTime start = DateTime(base.year, base.month, base.day, 0, 0);
    final DateTime endExclusive = start.add(const Duration(days: 1));
    DateTime t = start;
    while (t.isBefore(endExclusive)) {
      slots.add(t);
      t = t.add(Duration(minutes: step));
    }
    return slots;
  }

  String _formatTime(BuildContext context, DateTime dt) {
    final TimeOfDay tod = TimeOfDay.fromDateTime(dt);
    final MaterialLocalizations l10n = MaterialLocalizations.of(context);
    return l10n.formatTimeOfDay(tod, alwaysUse24HourFormat: false);
  }

  @override
  Widget build(BuildContext context) {
    // Build columns with 3 rows per column
    final List<List<DateTime>> columns = <List<DateTime>>[];
    for (int i = 0; i < _slots.length; i += 3) {
      columns.add(_slots.sublist(i, (i + 3).clamp(0, _slots.length)));
    }

    final ColorScheme scheme = Theme.of(context).colorScheme;
    // Align current selection to the nearest step boundary (floor) for visual highlighting
    final int step = widget.intervalMinutes <= 0 ? 5 : widget.intervalMinutes;
    final DateTime alignedSelected = DateTime(
      widget.selected.year,
      widget.selected.month,
      widget.selected.day,
      widget.selected.hour,
      (widget.selected.minute ~/ step) * step,
    );

    return SizedBox(
      height: 156, // Increased height to accommodate equal spacing
      child: ListView.separated(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(8),
        itemBuilder: (BuildContext context, int colIdx) {
          final List<DateTime> column = columns[colIdx];
          return SizedBox(
            width: 110,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(column.length, (int rowIdx) {
                final DateTime slot = column[rowIdx];
                final bool isSelected =
                    alignedSelected.hour == slot.hour &&
                    alignedSelected.minute == slot.minute;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: _FilledChip(
                    label: _formatTime(context, slot),
                    isSelected: isSelected,
                    isDisabled: widget.isDisabled,
                    onTap: () => widget.onSelect(slot),
                    scheme: scheme,
                  ),
                );
              }),
            ),
          );
        },
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemCount: columns.length,
      ),
    );
  }
}

class _FilledChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback onTap;
  final ColorScheme scheme;

  const _FilledChip({
    required this.label,
    required this.isSelected,
    required this.isDisabled,
    required this.onTap,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;
    final Color fill = isSelected
        ? scheme.primary
        : appColors.unselectedBackground;
    final Color text = isSelected ? scheme.onPrimary : scheme.onSurface;
    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: isDisabled ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
