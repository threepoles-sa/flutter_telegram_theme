import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class ReservationCalendarLegend extends StatefulWidget {
  final VoidCallback? onDismiss;

  const ReservationCalendarLegend({super.key, this.onDismiss});

  @override
  State<ReservationCalendarLegend> createState() =>
      _ReservationCalendarLegendState();
}

class _ReservationCalendarLegendState extends State<ReservationCalendarLegend>
    with SingleTickerProviderStateMixin {
  bool _isDismissed = false;
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  final GlobalKey _legendKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation =
        Tween<Offset>(begin: Offset.zero, end: const Offset(0, -1)).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeInOut,
          ),
        );
    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _dismiss() {
    _animationController.forward().then((_) {
      if (mounted) {
        setState(() {
          _isDismissed = true;
        });
        widget.onDismiss?.call();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isDismissed) return const SizedBox.shrink();

    final TextTheme textTheme = context.textTheme;

    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: SizeTransition(
        sizeFactor: CurvedAnimation(
          parent: Tween<double>(
            begin: 1.0,
            end: 0.0,
          ).animate(_animationController),
          curve: Curves.easeInOut,
        ),
        axisAlignment: -1.0,
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Container(
              key: _legendKey,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.appColors.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: context.appColors.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Title
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.info_outline,
                        size: 20,
                        color: context.appColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        LocaleKeys.legend.tr(),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: _dismiss,
                        child: const Icon(Icons.close, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Legend items
                  Center(
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: <Widget>[
                        _LegendItem(
                          color: kBlueColor,
                          label: LocaleKeys.coming_up.tr(),
                          icon: Icons.access_time,
                        ),
                        _LegendItem(
                          color: kRedColor,
                          label: LocaleKeys.late.tr(),
                          icon: Icons.warning_amber_rounded,
                        ),
                        _LegendItem(
                          color: kGreenColor,
                          label: LocaleKeys.completed.tr(),
                          icon: Icons.check_circle,
                        ),
                        _LegendItem(
                          color: kRed300,
                          label: LocaleKeys.cancelled.tr(),
                          icon: Icons.cancel,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final IconData icon;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        // const SizedBox(width: 6),
        // Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(color: context.appColors.onSurfaceTertiary),
        ),
      ],
    );
  }
}
