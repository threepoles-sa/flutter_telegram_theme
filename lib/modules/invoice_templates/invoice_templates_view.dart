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
import 'package:responsive_grid_list/responsive_grid_list.dart';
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
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: <Widget>[
            ResponsiveGridList(
              listViewBuilderOptions: kStaticListViewOptionsRGL,
              minItemWidth: 160,
              maxItemsPerRow: 2,
              horizontalGridMargin: 14,
              verticalGridMargin: 14,
              horizontalGridSpacing: 22,
              verticalGridSpacing: 22,
              children: const <Widget>[
                SizedBox(
                  width: 160,
                  height: 220,
                  child: InvoiceContainer(
                    url:
                        'https://www.invoicetemple.com/img/invoicetemplates/icon/templates/img4.webp',
                  ),
                ),
                SizedBox(
                  width: 160,
                  height: 220,
                  child: InvoiceContainer(
                    url:
                        'https://docelf.com/images/itemized_invoice_template.png',
                  ),
                ),
                SizedBox(
                  width: 160,
                  height: 220,
                  child: InvoiceContainer(
                    url:
                        'https://img.pikbest.com/templates/20240922/modern-corporate-business-invoice-template-design_10875101.jpg!w700wp',
                  ),
                ),
              ],
            ),
            kGap20,

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: GradientElevatedButton(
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
            ),
          ],
        ),
      ),
    );
}
