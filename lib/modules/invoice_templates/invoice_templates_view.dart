import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/invoice_templates/cubit/invoice_templates_cubit.dart';
import 'package:salon_template/modules/invoice_templates/widgets/gradient_elevated_button.dart';
import 'package:salon_template/modules/invoice_templates/widgets/invoice_container.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';

@RoutePage()
class InvoiceTemplatesView extends StatelessWidget {
  const InvoiceTemplatesView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<InvoiceTemplatesCubit>(
    create: (_) => InvoiceTemplatesCubit()..init(),
    child: BlocConsumer<InvoiceTemplatesCubit, InvoiceTemplatesState>(
      listener: (BuildContext context, InvoiceTemplatesState state) {
        if (state.generationStatus == RequestStatus.failure &&
            state.errorMessage != null) {
          context.showErrorSnackBar(message: state.errorMessage!);
        }
      },
      builder: (BuildContext context, InvoiceTemplatesState state) => Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.invoice_templates_title.tr()),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: <Widget>[
            Skeletonizer(
              enabled:
                  state.status == RequestStatus.loading &&
                  !state.hasExampleTemplate,
              textBoneBorderRadius: const TextBoneBorderRadius.fromHeightFactor(
                0.3,
              ),
              child: ResponsiveGridList(
                listViewBuilderOptions: kStaticListViewOptionsRGL,
                minItemWidth: 160,
                maxItemsPerRow: 2,
                horizontalGridMargin: 14,
                verticalGridMargin: 14,
                horizontalGridSpacing: 22,
                verticalGridSpacing: 22,
                children:
                    state.status == RequestStatus.loading &&
                        !state.hasExampleTemplate
                    ? List<Widget>.generate(
                        4,
                        (int index) => Skeleton.shade(
                          child: Container(
                            width: 160,
                            height: 220,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: kDefaultRadius,
                            ),
                          ),
                        ),
                      )
                    : <Widget>[
                        if (state.selectedTemplate != null)
                          InvoiceContainer(
                            width: 160,
                            height: 220,
                            imageBytes: state.examplePreviewImageBytes,
                            isLoading:
                                state.generationStatus == RequestStatus.loading,
                            isSelected:
                                state.selectedTemplate?.id ==
                                state.selectedTemplateId,
                            onTap: () {
                              context
                                  .read<InvoiceTemplatesCubit>()
                                  .selectTemplateById(
                                    state.selectedTemplate?.id,
                                  );
                              context
                                  .read<InvoiceTemplatesCubit>()
                                  .generateExampleInvoice(context);
                            },
                          ),
                        ...state.exampleTemplateUrls.map(
                          (String url) => SizedBox(
                            width: 160,
                            height: 220,
                            child: Skeleton.keep(
                              child: InvoiceContainer(
                                url: url,
                                isSelected:
                                    state.selectedTemplate?.id ==
                                    (state.selectedTemplate?.id ?? ''),
                              ),
                            ),
                          ),
                        ),
                      ],
              ),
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
    ),
  );
}
