import 'package:flutter/material.dart';

class HeavyScrollPhysics extends ScrollPhysics {
  final double resistanceFactor;

  const HeavyScrollPhysics({
    super.parent,
    this.resistanceFactor = 0.6, // 0.5 = half speed, 0.25 = quarter speed
  });

  @override
  HeavyScrollPhysics applyTo(ScrollPhysics? ancestor) => HeavyScrollPhysics(
    parent: buildParent(ancestor),
    resistanceFactor: resistanceFactor,
  );

  // Reduce scroll distance by applying resistance
  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) =>
      offset * resistanceFactor;

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if (velocity.abs() < toleranceFor(position).velocity) return null;

    const double friction = 0.02; // Higher = more resistance
    final double drag = -friction * velocity.sign;

    return ClampingScrollSimulation(
      position: position.pixels,
      velocity: velocity * resistanceFactor, // Reduce initial velocity
      friction: friction,
    );
  }
}
