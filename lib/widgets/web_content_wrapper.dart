import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';

const double kWebMaxWidth = 600;

/// Provides the constrained size from [webMax] to descendant widgets.
/// Use [WebMaxSize.of(context)] to access the size.
class WebMaxSize extends InheritedWidget {
  const WebMaxSize({
    required this.size,
    required super.child,
    super.key,
  });

  final Size size;

  /// Returns the constrained size from the nearest [webMax] ancestor.
  /// Returns null if not inside a [webMax] wrapper.
  static Size? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<WebMaxSize>()?.size;
  }

  /// Returns the constrained size from the nearest [webMax] ancestor.
  /// Throws if not inside a [webMax] wrapper.
  static Size of(BuildContext context) {
    final Size? size = maybeOf(context);
    assert(size != null, 'No WebMaxSize found in context');
    return size!;
  }

  @override
  bool updateShouldNotify(WebMaxSize oldWidget) => size != oldWidget.size;
}

extension WebMaxExtension on Widget {
  Widget webMax({double maxWidth = kWebMaxWidth}) =>
      _WebMaxWrapper(maxWidth: maxWidth, child: this);
}

class _WebMaxWrapper extends StatelessWidget {
  const _WebMaxWrapper({required this.child, this.maxWidth = kWebMaxWidth});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    if (!context.isLargerThanTablet) {
      return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return WebMaxSize(
            size: Size(constraints.maxWidth, constraints.maxHeight),
            child: child,
          );
        },
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return WebMaxSize(
              size: Size(constraints.maxWidth, constraints.maxHeight),
              child: child,
            );
          },
        ),
      ),
    );
  }
}

