import 'package:flutter/material.dart';

import '../../constants/app_constants.dart';


class EmptyDataIndicator extends StatelessWidget {
  final String message;
  const EmptyDataIndicator({super.key, this.message = ''});

  @override
  Widget build(BuildContext context) {
    return Center(
        child: Text(
      message,
      style: const TextStyle(color: kBlackColor, fontSize: 16),
    ));
  }
}
