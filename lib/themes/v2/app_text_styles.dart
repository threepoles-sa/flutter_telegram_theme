import 'package:flutter/material.dart';
import 'package:salon_template/themes/v2/app_typo.dart';

@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({
    required this.title,
    required this.subTitle,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
    required this.button,
    required this.caption,
    // Semantic Refinement
    required this.headlineSmall,
    required this.titleMedium,
  });

  final TextStyle title;
  final TextStyle subTitle;
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle bodySmall;
  final TextStyle labelLarge;
  final TextStyle labelMedium;
  final TextStyle labelSmall;
  final TextStyle button;
  final TextStyle caption;

  // ===== Semantic Text Styles =====
  /// Small headline style
  final TextStyle headlineSmall;

  /// Medium title style
  final TextStyle titleMedium;

  @override
  AppTextStyles copyWith({
    TextStyle? title,
    TextStyle? subTitle,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? labelSmall,
    TextStyle? button,
    TextStyle? caption,
    TextStyle? headlineSmall,
    TextStyle? titleMedium,
  }) =>
      AppTextStyles(
        title: title ?? this.title,
        subTitle: subTitle ?? this.subTitle,
        bodyLarge: bodyLarge ?? this.bodyLarge,
        bodyMedium: bodyMedium ?? this.bodyMedium,
        bodySmall: bodySmall ?? this.bodySmall,
        labelLarge: labelLarge ?? this.labelLarge,
        labelMedium: labelMedium ?? this.labelMedium,
        labelSmall: labelSmall ?? this.labelSmall,
        button: button ?? this.button,
        caption: caption ?? this.caption,
        headlineSmall: headlineSmall ?? this.headlineSmall,
        titleMedium: titleMedium ?? this.titleMedium,
      );

  @override
  AppTextStyles lerp(ThemeExtension<AppTextStyles>? other, double t) {
    if (other is! AppTextStyles) {
      return this;
    }
    return AppTextStyles(
      title: TextStyle.lerp(title, other.title, t)!,
      subTitle: TextStyle.lerp(subTitle, other.subTitle, t)!,
      bodyLarge: TextStyle.lerp(bodyLarge, other.bodyLarge, t)!,
      bodyMedium: TextStyle.lerp(bodyMedium, other.bodyMedium, t)!,
      bodySmall: TextStyle.lerp(bodySmall, other.bodySmall, t)!,
      labelLarge: TextStyle.lerp(labelLarge, other.labelLarge, t)!,
      labelMedium: TextStyle.lerp(labelMedium, other.labelMedium, t)!,
      labelSmall: TextStyle.lerp(labelSmall, other.labelSmall, t)!,
      button: TextStyle.lerp(button, other.button, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
      headlineSmall: TextStyle.lerp(headlineSmall, other.headlineSmall, t)!,
      titleMedium: TextStyle.lerp(titleMedium, other.titleMedium, t)!,
    );
  }

  static AppTextStyles light = AppTextStyles(
    title: AppTypo.w700_24.copyWith(fontFamily: AppTypo.defaultFont),
    subTitle: AppTypo.w500_18.copyWith(fontFamily: AppTypo.defaultFont),
    bodyLarge: AppTypo.w400_16.copyWith(fontFamily: AppTypo.defaultFont),
    bodyMedium: AppTypo.w400_14.copyWith(fontFamily: AppTypo.defaultFont),
    bodySmall: AppTypo.w400_12.copyWith(fontFamily: AppTypo.defaultFont),
    labelLarge: AppTypo.w500_14.copyWith(fontFamily: AppTypo.defaultFont),
    labelMedium: AppTypo.w500_12.copyWith(fontFamily: AppTypo.defaultFont),
    labelSmall: AppTypo.w500_10.copyWith(fontFamily: AppTypo.defaultFont),
    button: AppTypo.w700_16.copyWith(fontFamily: AppTypo.defaultFont),
    caption: AppTypo.w400_12.copyWith(fontFamily: AppTypo.defaultFont),
    // Semantic Refinement
    headlineSmall: AppTypo.w400_20.copyWith(fontFamily: AppTypo.defaultFont),
    titleMedium: AppTypo.w500_16.copyWith(fontFamily: AppTypo.defaultFont),
  );

  static AppTextStyles dark = AppTextStyles(
    title: AppTypo.w700_24.copyWith(fontFamily: AppTypo.defaultFont),
    subTitle: AppTypo.w500_18.copyWith(fontFamily: AppTypo.defaultFont),
    bodyLarge: AppTypo.w400_16.copyWith(fontFamily: AppTypo.defaultFont),
    bodyMedium: AppTypo.w400_14.copyWith(fontFamily: AppTypo.defaultFont),
    bodySmall: AppTypo.w400_12.copyWith(fontFamily: AppTypo.defaultFont),
    labelLarge: AppTypo.w500_14.copyWith(fontFamily: AppTypo.defaultFont),
    labelMedium: AppTypo.w500_12.copyWith(fontFamily: AppTypo.defaultFont),
    labelSmall: AppTypo.w500_10.copyWith(fontFamily: AppTypo.defaultFont),
    button: AppTypo.w700_16.copyWith(fontFamily: AppTypo.defaultFont),
    caption: AppTypo.w400_12.copyWith(fontFamily: AppTypo.defaultFont),
    // Semantic Refinement
    headlineSmall: AppTypo.w400_20.copyWith(fontFamily: AppTypo.defaultFont),
    titleMedium: AppTypo.w500_16.copyWith(fontFamily: AppTypo.defaultFont),
  );
}
