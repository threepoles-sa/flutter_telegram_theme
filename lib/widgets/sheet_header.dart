import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class SheetHeader extends StatelessWidget {
  final String title;
  final Function()? onCancel;
  final String? cancelText;
  final EdgeInsetsGeometry actionPadding;

  const SheetHeader({
    required this.title,
    super.key,
    this.onCancel,
    this.cancelText,
    this.actionPadding = kSheetPadding,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.zero,
        child: Column(
          children: <Widget>[
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 13),
                child: Container(
                  decoration: kContainerCircleDecoration.copyWith(
                    color: kLightGrayColor,
                  ),
                  height: 5,
                  width: 50,
                ),
              ),
            ),
            Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 8.0, horizontal: 15.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      softWrap: false,
                      style: context.textTheme.headlineSmall,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: onCancel ??
                        () {
                          Navigator.pop(context);
                        },
                    child: Text(
                      cancelText ?? LocaleKeys.cancel.tr(),
                      softWrap: false,
                      style: kTextButtonStyle,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
