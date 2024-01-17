import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

class InfoCard extends StatelessWidget {
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry contentPadding;
  final Widget body;
  final Widget title;

  const InfoCard({
    required this.body,
    required this.title,
    super.key,
    this.margin,
    this.contentPadding = const EdgeInsets.all(16.0),
  });

  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        decoration: kContainerDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: kContainerDecoration.copyWith(
                color: kPrimaryColor100,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(kBorderRadius),
                  topRight: Radius.circular(kBorderRadius),
                ),
              ),
              width: double.infinity,
              child: title,
            ),
            Padding(
              padding: contentPadding,
              child: body,
            ),
          ],
        ),
      );
}
