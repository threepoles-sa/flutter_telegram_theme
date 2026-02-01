import 'package:flutter/material.dart';
import 'package:salon_template/widgets/compact_setup_card.dart';

class HomeProfileCompletionCard extends StatelessWidget {
  final double progress;
  final String? badgeText;
  final VoidCallback? onEdit;

  const HomeProfileCompletionCard({
    this.progress = 0.8,
    this.badgeText,
    this.onEdit,
    super.key,
  });

  @override
  Widget build(BuildContext context) => CompactSetupCard(
    progress: progress,
    badgeText: badgeText,
    onTap: onEdit,
    showLabelsBelow: false,
    margin: EdgeInsets.zero,
  );
}
