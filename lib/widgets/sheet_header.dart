import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class SheetHeader extends StatelessWidget {
  final String? title;
  final Widget? titleWidget;
  final Widget? prefixWidget;
  final Function()? onCancel;
  final String? cancelText;
  final EdgeInsetsGeometry actionPadding;

  const SheetHeader({
    this.title,
    this.titleWidget,
    this.prefixWidget,
    super.key,
    this.onCancel,
    this.cancelText,
    this.actionPadding = kSheetPadding,
  }) : assert(
         title != null || titleWidget != null,
         'Either title or titleWidget must be provided',
       );

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.zero,
    child: Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          child: Row(
            spacing: 16,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              if (prefixWidget != null) prefixWidget!,
              Expanded(
                child: titleWidget != null
                    ? DefaultTextStyle(
                        style:
                            context.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            ) ??
                            const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        child: titleWidget!,
                      )
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          title ?? '',
                          softWrap: false,
                          style: context.appTextStyles.subTitle.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
              ),

              GestureDetector(
                onTap: onCancel ?? () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: kContainerCircleDecoration.copyWith(
                    color: context.appColors.onSurfaceTertiary,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    color: context.appColors.surface,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
