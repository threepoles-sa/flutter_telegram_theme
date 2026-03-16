import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/invoice_templates/cubit/invoice_templates_cubit.dart';
import 'package:salon_template/modules/invoice_templates/widgets/gradient_elevated_button.dart';
import 'package:salon_template/modules/invoice_templates/widgets/invoice_container.dart';
import 'package:salon_template/routes/app_router.dart';

@RoutePage()
class InvoiceTemplatesView extends StatelessWidget {
  const InvoiceTemplatesView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<InvoiceTemplatesCubit>(
    create: (_) => InvoiceTemplatesCubit()..init(),
    child: Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.invoice_templates_title.tr()),
        leading: NavigationHelper.buildBackButton(context),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 160 / 220,
            children: <Widget>[
              const InvoiceContainer(
                url:
                    'https://cdn.create.microsoft.com/uploadedfiles/uploads/3d7d2a70-f417-44a3-bb1e-4e2041c7e590-simple-blue-timesheet-invoice-modern-simple-basic-0-1.webp',
              ),
              const InvoiceContainer(
                url:
                    'https://cdn.create.microsoft.com/uploadedfiles/uploads/3d7d2a70-f417-44a3-bb1e-4e2041c7e590-simple-blue-timesheet-invoice-modern-simple-basic-0-1.webp',
              ),
              const InvoiceContainer(
                url:
                    'https://cdn.create.microsoft.com/uploadedfiles/uploads/3d7d2a70-f417-44a3-bb1e-4e2041c7e590-simple-blue-timesheet-invoice-modern-simple-basic-0-1.webp',
              ),
            ],
          ),
          kGap20,

          GradientElevatedButton(
            onPressed: () =>
                context.appRouter.navigate(const CustomTemplatesRoute()),
            child: Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(LocaleKeys.custom_templates_singular.tr()),
                SvgPicture.asset(
                  AppStrings.magicWandIcon,
                  width: 20,
                  height: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
