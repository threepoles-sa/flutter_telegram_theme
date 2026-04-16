import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/custom_templates/cubit/custom_templates_cubit.dart';

@RoutePage()
class CustomTemplatesView extends StatelessWidget {
  const CustomTemplatesView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<CustomTemplatesCubit>(
    create: (_) => CustomTemplatesCubit()..init(),
    child: Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.custom_templates_title.tr()),
        leading: NavigationHelper.buildBackButton(context),
      ),
      body: const Center(child: Text('Coming soon')),
    ),
  );
}
