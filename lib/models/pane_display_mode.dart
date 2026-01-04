import 'package:equatable/equatable.dart';

/// Display modes for the split-view pane layout
enum PaneDisplayMode {
  /// Default balanced split (50/50 or custom ratio from dragging)
  balanced,

  /// Master pane expanded to ~88%, detail shows thin slice (~12%)
  masterExpanded,

  /// Detail pane expanded to ~88%, master shows thin slice (~12%)
  detailExpanded,

  /// Master pane full screen (detail hidden)
  masterMaximized,

  /// Detail pane full screen (master hidden)
  detailMaximized,
}

/// Type of pane in the split view
enum PaneType {
  master,
  detail,
}

/// Predefined ratios for pane sizing
class PaneRatios {
  /// Normal balanced mode (adjustable by dragging divider)
  static const double defaultBalanced = 0.5;

  /// Expanded mode: dominant pane takes this ratio (88%)
  /// Based on Samsung Multi Window and OnePlus Open Canvas behavior
  static const double expanded = 0.88;

  /// Slice preview: minimized pane shows this ratio (12%)
  static const double slice = 0.12;

  /// Maximized: one pane takes full screen
  static const double maximized = 1.0;

  /// Minimum ratio when dragging divider (allows down to slice ratio)
  static const double minDragRatio = 0.12;

  /// Maximum ratio when dragging divider (allows up to expanded ratio)
  static const double maxDragRatio = 0.88;
}

/// State model for split view configuration
class SplitViewState extends Equatable {
  /// Current display mode
  final PaneDisplayMode displayMode;

  /// User's custom ratio when in balanced mode (set by dragging)
  final double customBalancedRatio;

  /// Whether a mode transition animation is in progress
  final bool isTransitioning;

  const SplitViewState({
    this.displayMode = PaneDisplayMode.balanced,
    this.customBalancedRatio = PaneRatios.defaultBalanced,
    this.isTransitioning = false,
  });

  /// Calculate the current master pane ratio based on display mode
  double getMasterRatio() {
    switch (displayMode) {
      case PaneDisplayMode.balanced:
        return customBalancedRatio;
      case PaneDisplayMode.masterExpanded:
        return PaneRatios.expanded;
      case PaneDisplayMode.detailExpanded:
        return PaneRatios.slice;
      case PaneDisplayMode.masterMaximized:
        return PaneRatios.maximized;
      case PaneDisplayMode.detailMaximized:
        return 0.0;
    }
  }

  /// Calculate the current detail pane ratio based on display mode
  double getDetailRatio() {
    switch (displayMode) {
      case PaneDisplayMode.balanced:
        return 1.0 - customBalancedRatio;
      case PaneDisplayMode.masterExpanded:
        return PaneRatios.slice;
      case PaneDisplayMode.detailExpanded:
        return PaneRatios.expanded;
      case PaneDisplayMode.masterMaximized:
        return 0.0;
      case PaneDisplayMode.detailMaximized:
        return PaneRatios.maximized;
    }
  }

  /// Check if a pane is currently minimized to a slice
  bool isPaneMinimized(PaneType paneType) {
    if (paneType == PaneType.master) {
      return displayMode == PaneDisplayMode.detailExpanded;
    } else {
      return displayMode == PaneDisplayMode.masterExpanded;
    }
  }

  /// Check if a pane is currently maximized
  bool isPaneMaximized(PaneType paneType) {
    if (paneType == PaneType.master) {
      return displayMode == PaneDisplayMode.masterMaximized;
    } else {
      return displayMode == PaneDisplayMode.detailMaximized;
    }
  }

  SplitViewState copyWith({
    PaneDisplayMode? displayMode,
    double? customBalancedRatio,
    bool? isTransitioning,
  }) =>
      SplitViewState(
        displayMode: displayMode ?? this.displayMode,
        customBalancedRatio: customBalancedRatio ?? this.customBalancedRatio,
        isTransitioning: isTransitioning ?? this.isTransitioning,
      );

  @override
  List<Object?> get props => <Object?>[
        displayMode,
        customBalancedRatio,
        isTransitioning,
      ];
}
