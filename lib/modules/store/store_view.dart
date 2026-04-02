import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

@RoutePage()
class StoreView extends StatelessWidget {
  const StoreView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final ThemeData theme = context.appTheme;

    return Container(
      decoration: linearGradientDecoration(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.the_store.tr()),
        ),
        body: Padding(
          padding: kScaffoldPadding,
          child: Center(
            child: Text(
              LocaleKeys.coming_soon.tr(),
              style: textTheme.headlineLarge?.copyWith(
                color: kDarkWhiteColor500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
