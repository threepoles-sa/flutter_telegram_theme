import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

/// A custom page transitions builder that provides animated transitions between routes.
///
/// This class extends the [PageTransitionsBuilder] class and overrides the [buildTransitions] method
/// to define the desired transition animation. It uses a [FadeTransition] combined with a [SharedAxisTransition]
/// to create a smooth and visually appealing transition effect.
///
/// The [transitionType] property determines the type of shared axis transition to use. If not specified,
/// the default transition type is [SharedAxisTransitionType.horizontal].
/// ```
class AppTransitions extends PageTransitionsBuilder {
  SharedAxisTransitionType? transitionType;

  AppTransitions({this.transitionType});

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      FadeTransition(
        opacity: animation,
        child: SharedAxisTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          transitionType: transitionType ?? SharedAxisTransitionType.horizontal,
          child: child,
        ),
      );
}
