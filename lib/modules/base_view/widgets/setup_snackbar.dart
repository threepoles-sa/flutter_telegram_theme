import 'package:auto_size_text/auto_size_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class SetupSnackbar extends StatelessWidget {
  final double progress;
  final VoidCallback onCompleteSetup;
  final VoidCallback onDismiss;

  const SetupSnackbar({
    required this.progress,
    required this.onCompleteSetup,
    required this.onDismiss,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final int progressPercentage = (progress * 100).toInt();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWhiteColor100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: kWhiteColor200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Title
                    Flexible(
                      child: AutoSizeText(
                        LocaleKeys.complete_your_data.tr(),
                        maxLines: 3,
                        style: textTheme.headlineSmall?.copyWith(
                          color: kBlackColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    // Description
                    Flexible(
                      child: AutoSizeText(
                        LocaleKeys.complete_your_data_to_improve_your_experience
                            .tr(),
                        maxLines: 3,
                        style: textTheme.bodyLarge?.copyWith(
                          color: kDarkWhiteColor500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Close button
              IconButton(
                onPressed: onDismiss,
                icon: const Icon(
                  Icons.close,
                  color: kGrayColor500,
                  size: 20,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 32,
                  minHeight: 32,
                ),
              ),

              // Completing data button
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onCompleteSetup,
                child: RichText(
                  text: TextSpan(
                    children: <InlineSpan>[
                      const WidgetSpan(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(end: 8),
                          child: Icon(
                            Icons.edit_outlined,
                            color: kPrimaryColor,
                          ),
                        ),
                      ),
                      TextSpan(
                        text: LocaleKeys.completing.tr(),
                        style: textTheme.titleLarge?.copyWith(
                          color: kPrimaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          kVerticalSpace,

          // Progress bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              // Percentage text
              Text(
                '$progressPercentage%',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              kHorizontalSpace,

              Expanded(
                child: LinearProgressIndicator(
                  backgroundColor: kWhiteColor,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(kPrimaryColor),
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(100),
                  value: progress,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
