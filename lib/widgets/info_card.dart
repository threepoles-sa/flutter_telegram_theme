import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class InfoCard extends StatelessWidget {
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry bodyPadding;
  final EdgeInsetsGeometry titlePadding;
  final Widget title;
  final Widget body;
  final Color titleBackgroundColor;

  const InfoCard({
    required this.title,
    required this.body,
    super.key,
    this.margin,
    this.bodyPadding = const EdgeInsets.all(16.0),
    this.titlePadding =
        const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
    this.titleBackgroundColor = kPrimaryColor100,
  });

  @override
  Widget build(BuildContext context) => Material(
        elevation: 0,
        color: kTransparent,
        child: Container(
          margin: margin,
          decoration: kContainerDecoration,
          child: Column(
            // crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: titlePadding,
                decoration: kContainerDecoration.copyWith(
                  color: titleBackgroundColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(kBorderRadius),
                    topRight: Radius.circular(kBorderRadius),
                  ),
                ),
                width: double.infinity,
                child: DefaultTextStyle(
                  style: context.textTheme.titleMedium ??
                      const TextStyle(
                        color: kBlackColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                  child: title,
                ),
              ),
              Padding(
                padding: bodyPadding,
                child: body,
              ),
            ],
          ),
        ),
      );
}
