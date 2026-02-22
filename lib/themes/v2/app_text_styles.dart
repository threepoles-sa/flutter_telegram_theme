import 'package:flutter/material.dart';
import 'package:salon_template/themes/v2/app_typo.dart';

@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({required this.title, required this.subTitle});

  final TextStyle title;
  final TextStyle subTitle;

  @override
  AppTextStyles copyWith({TextStyle? title, TextStyle? subTitle}) =>
      AppTextStyles(
        title: title ?? this.title,
        subTitle: subTitle ?? this.subTitle,
      );

  @override
  AppTextStyles lerp(ThemeExtension<AppTextStyles>? other, double t) {
    if (other is! AppTextStyles) {
      return this;
    }
    return AppTextStyles(
      title: TextStyle.lerp(title, other.title, t)!,
      subTitle: TextStyle.lerp(subTitle, other.subTitle, t)!,
    );
  }

  static AppTextStyles light = AppTextStyles(
    title: AppTypo.w700_24.copyWith(fontFamily: AppTypo.defaultFont),
    subTitle: AppTypo.w500_18.copyWith(fontFamily: AppTypo.defaultFont),
  );

  static AppTextStyles dark = AppTextStyles(
    title: AppTypo.w700_24.copyWith(fontFamily: AppTypo.defaultFont),
    subTitle: AppTypo.w500_18.copyWith(fontFamily: AppTypo.defaultFont),
  );
}
