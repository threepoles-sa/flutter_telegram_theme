import 'package:flutter/material.dart';

import '../../constants/app_constants.dart';

class CustomTooltip extends StatelessWidget {
  final String message;
  final Duration? showDuration;
  final Color? backgroundColor;

  const CustomTooltip(
      {super.key,
      required this.message,
      this.showDuration,
      this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      triggerMode: TooltipTriggerMode.tap,
      preferBelow: true,
      showDuration: showDuration,
      margin: const EdgeInsets.symmetric(horizontal: 20,),
      decoration: BoxDecoration(
          color: backgroundColor ?? kPrimaryColorBrighter,
          border: Border.all(color: kCardBorderColor),
          borderRadius: const BorderRadius.all(Radius.circular(10))),
      richMessage:
          TextSpan(style: const TextStyle(color: kBlackColor), text: message),
      child: const Icon(
        Icons.help_outline,
        color: Colors.grey,
      ),
    );
  }
}
