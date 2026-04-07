import 'dart:typed_data';

import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/invoice_templates/cubit/invoice_templates_cubit.dart';
import 'package:salon_template/modules/invoice_templates/models/invoice_template.dart';
import 'package:salon_template/modules/invoice_templates/widgets/invoice_container.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';

@RoutePage()
class InvoiceTemplatesView extends StatelessWidget {
  const InvoiceTemplatesView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<InvoiceTemplatesCubit>(
    create: (_) => InvoiceTemplatesCubit()..init(),
    child: BlocConsumer<InvoiceTemplatesCubit, InvoiceTemplatesState>(
      buildWhen:
          (InvoiceTemplatesState previous, InvoiceTemplatesState current) =>
              previous.status != current.status ||
              previous.generationStatus != current.generationStatus ||
              previous.salonInvoiceConfig != current.salonInvoiceConfig,
      listener: (BuildContext context, InvoiceTemplatesState state) {
        if (state.generationStatus == RequestStatus.failure &&
            state.errorMessage != null) {
          context.showErrorSnackBar(message: state.errorMessage!);
        }

        if (state.saveStatus == RequestStatus.success &&
            state.successMessage != null) {
          context.showSuccessSnackBar(message: state.successMessage!);
        }

        if (state.saveStatus == RequestStatus.failure &&
            state.errorMessage != null) {
          context.showErrorSnackBar(message: state.errorMessage!);
        }
      },
      builder: (BuildContext context, InvoiceTemplatesState state) => Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.invoice_templates_title.tr()),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                children: <Widget>[
                  Skeletonizer(
                    enabled:
                        state.status == RequestStatus.loading &&
                        !state.hasExampleTemplate,
                    textBoneBorderRadius:
                        const TextBoneBorderRadius.fromHeightFactor(0.3),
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
                                child: Center(
                                  child: Container(
                                    width: 160,
                                    height: 220,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: kDefaultRadius,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : state.exampleTemplates.map<Widget>((
                              InvoiceTemplate template,
                            ) {
                              final String? templateId = template.id;
                              if (templateId == null) {
                                return const SizedBox.shrink();
                              }

                              final Uint8List? previewBytes =
                                  state.templatePreviews[templateId];
                              if (previewBytes == null) {
                                return const SizedBox.shrink();
                              }

                              final bool isSelected =
                                  state.selectedTemplateFamilyId == templateId;
                              return Center(
                                child: InvoiceContainer(
                                  height: 220,
                                  imageBytes: previewBytes,
                                  secondaryImageBytes:
                                      state.templateMiniPreviews[templateId],
                                  isLoading:
                                      state.generationStatus.isLoading &&
                                      isSelected,
                                  isSelected: isSelected,
                                  onTap: () => isSelected
                                      ? null
                                      : context
                                            .read<InvoiceTemplatesCubit>()
                                            .selectTemplateById(templateId),
                                ),
                              );
                            }).toList(),
                    ),
                  ),
                  // kGap20,
                  // Padding(
                  //   padding: const EdgeInsets.symmetric(horizontal: 14),
                  //   child: GradientElevatedButton(
                  //     onPressed: () =>
                  //         context.appRouter.navigate(const CustomTemplatesRoute()),
                  //     child: Row(
                  //       spacing: 8,
                  //       crossAxisAlignment: CrossAxisAlignment.center,
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       children: <Widget>[
                  //         Text(LocaleKeys.custom_templates_singular.tr()),
                  //         SvgPicture.asset(
                  //           AppStrings.magicWandIcon,
                  //           width: 20,
                  //           height: 20,
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),

            // Save button
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                child:
                    BlocSelector<
                      InvoiceTemplatesCubit,
                      InvoiceTemplatesState,
                      RequestStatus
                    >(
                      selector: (InvoiceTemplatesState state) =>
                          state.saveStatus,
                      builder:
                          (BuildContext context, RequestStatus saveStatus) {
                            final bool isLoading = saveStatus.isLoading;
                            return IndicatorButton(
                              onPressed: () => isLoading
                                  ? null
                                  : context
                                        .read<InvoiceTemplatesCubit>()
                                        .saveSelectedTemplate(),
                              isLoading: isLoading,
                              text: LocaleKeys.save.tr(),
                            );
                          },
                    ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
