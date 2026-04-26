import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_text_styles.dart';

class AiRatingSummaryCard extends StatelessWidget {
  const AiRatingSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    final AppTextStyles textStyles = context.appTextStyles;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFFFAF8C),
            Color(0xFF923ED4),
            Color(0xFFAFD3CE),
          ],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                SvgPicture.asset(
                  'assets/images/icons/ai.svg',
                  width: 24,
                  height: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        "ratings_summary_title".tr(),
                        style: textStyles.labelLarge.copyWith(
                          color: colors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "ai_summary_subtitle".tr(),
                        style: textStyles.bodySmall.copyWith(
                          color: colors.onSurfaceTertiary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'تجربة العملاء مع الصالون كانت رائعة، حيث واجهو سهولة في الحجز والأسعار كانت مناسبة ومدة الخدمة والخدمات مناسبة ورائعة',
              style: textStyles.bodyLarge.copyWith(
                color: colors.onSurface,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
