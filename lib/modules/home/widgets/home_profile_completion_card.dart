import 'package:flutter/material.dart';
import 'package:salon_template/widgets/compact_setup_card.dart';

class HomeProfileCompletionCard extends StatelessWidget {
  final double progress;
  final String? badgeText;
  final VoidCallback? onEdit;
  final bool isSpecialistsCompleted;
  final bool isServicesCompleted;
  final bool isWorkingHoursCompleted;

  const HomeProfileCompletionCard({
    this.progress = 0.8,
    this.badgeText,
    this.onEdit,
    this.isSpecialistsCompleted = false,
    this.isServicesCompleted = false,
    this.isWorkingHoursCompleted = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) => CompactSetupCard(
    progress: progress,
    badgeText: badgeText,
    onTap: onEdit,
    showLabelsBelow: false,
    margin: EdgeInsets.zero,
    isSpecialistsCompleted: isSpecialistsCompleted,
    isServicesCompleted: isServicesCompleted,
    isWorkingHoursCompleted: isWorkingHoursCompleted,
    showSegmentsRow: true,
  );
}
