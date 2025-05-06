import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/helper/dialog_helper.dart';
import 'package:salon_template/widgets/custom_rect_tween.dart';

class HeroDialogWidget extends StatelessWidget {
  final Widget child;
  final Widget dialogChild;
  final String tag;
  final String? title;
  final List<Widget>? actions;

  final Function()? onTap;

  const HeroDialogWidget({
    required this.child,
    required this.dialogChild,
    required this.tag,
    this.actions,
    this.title,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Hero(
        tag: tag,
        createRectTween: (Rect? begin, Rect? end) =>
            CustomRectTween(begin: begin, end: end),
        flightShuttleBuilder: kFlightShuttleBuilder,
        child: Material(
          type: MaterialType.transparency,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              onTap?.call();
              DialogHelper.showHeroDialog(
                context,
                tag: tag,
                title: title,
                child: dialogChild,
                actions: actions,
              );
            },
            child: child,
          ),
        ),
      );
}
