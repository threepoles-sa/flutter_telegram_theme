import 'package:flutter/cupertino.dart';

extension ScrollControllerExtension on ScrollController {
  void animateToLast({Duration duration = const Duration(seconds: 2)}) {
    if (hasClients) {
      animateTo(
        position.maxScrollExtent,
        duration: duration,
        curve: Curves.fastOutSlowIn,
      );
    }
  }
}
