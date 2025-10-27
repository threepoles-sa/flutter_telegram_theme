import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class OnboardingControls extends StatelessWidget {
  final int currentPage;
  final int pageCount;
  final VoidCallback onBackPressed;
  final VoidCallback onNextPressed;

  const OnboardingControls({
    required this.currentPage,
    required this.pageCount,
    required this.onBackPressed,
    required this.onNextPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLastPage = currentPage == pageCount - 1;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            pageCount,
            (int index) => AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              margin: const EdgeInsets.symmetric(horizontal: 6),
              height: 10,
              width: currentPage == index ? 30 : 10,
              decoration: BoxDecoration(
                color: currentPage == index ? kDarkGreenColor : kLightGrayColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: currentPage == index
                    ? <BoxShadow>[
                        BoxShadow(
                          color: kDarkGreenColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : <BoxShadow>[],
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        Row(
          children: <Widget>[
            Expanded(
              child: ElevatedButton(
                style: kElevatedOutlinedButtonTheme,
                onPressed: currentPage > 0 ? onBackPressed : null,
                child: Text(LocaleKeys.back.tr()),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: ElevatedButton(
                onPressed: onNextPressed,
                child: Text(
                  isLastPage ? LocaleKeys.start_now.tr() : LocaleKeys.next.tr(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
