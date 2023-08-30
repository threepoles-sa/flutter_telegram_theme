import 'package:flutter/cupertino.dart';

extension ScrollControllerExtension on ScrollController {
  void animateToLast() {
    if (hasClients) {
      animateTo(
        position.maxScrollExtent,
        duration: const Duration(seconds: 2),
        curve: Curves.fastOutSlowIn,
      );
    }
  }
}
