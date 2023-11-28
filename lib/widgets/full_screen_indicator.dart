import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class FullScreenIndicator extends StatelessWidget {
  const FullScreenIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final Size size = context.mediaQuery.size;
    return Container(
      width: size.width,
      height: size.height,
      decoration: const BoxDecoration(
        color: Color(0x4D353535),
      ),
      child: Center(
        child: Container(
          decoration: const BoxDecoration(
            color: kPrimaryColor,
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          padding: const EdgeInsets.all(kDefaultPadding),
          child: const CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
