import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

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
