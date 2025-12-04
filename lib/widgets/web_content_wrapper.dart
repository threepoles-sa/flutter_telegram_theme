import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';

const double kWebMaxWidth = 600;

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
      return child;
    }

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
