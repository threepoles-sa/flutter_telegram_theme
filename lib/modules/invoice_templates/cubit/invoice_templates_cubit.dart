import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/invoice_template_type.dart';
import 'package:salon_template/data/repositories/appearance_repository.dart';
import 'package:salon_template/helper/invoice_helper/invoice_helper.dart';
import 'package:salon_template/modules/appearance/model/appearance_settings.dart';
import 'package:salon_template/modules/appearance/model/salon_attribute.dart';
import 'package:salon_template/modules/invoice_templates/models/invoice_template.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/invoice_data.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/global.dart';

part 'invoice_templates_state.dart';

class InvoiceTemplatesCubit extends Cubit<InvoiceTemplatesState> {
  final AppearanceRepository _appearanceRepository = AppearanceRepository();
  final AppServices _appServices = GetIt.I<AppServices>();
  late final Salon? salon = _appServices.salon;

  static const List<InvoiceTemplateType> _templateFamilies =
      InvoiceTemplateType.familyVariants;

  InvoiceTemplatesCubit() : super(const InvoiceTemplatesState());

  Future<void> init() async {
    emit(state.copyWith(status: RequestStatus.loading));

    try {
      loadSelectedTemplate();
      final InvoiceData invoiceData = _buildPreviewInvoiceData();
      final InvoiceHelper helper = await InvoiceHelper.init(
        invoiceData: invoiceData,
        salonImage: _buildSalonImageProvider(),
      );

      final List<InvoiceTemplate> templates = <InvoiceTemplate>[];
      final Map<String, Uint8List> previews = <String, Uint8List>{};
      final Map<String, Uint8List> miniPreviews = <String, Uint8List>{};

      for (final InvoiceTemplateType templateType in _templateFamilies) {
        final InvoiceTemplate template = await _loadTemplate(
          templateType.familyAssetPath,
        );
        final InvoiceTemplate miniTemplate = await _loadTemplate(
          templateType.familyMiniAssetPath,
        );

        // final List<Uint8List> pdfBytes =
        //     await Future.wait<Uint8List>(<Future<Uint8List>>[
        //       helper.buildPdfReservationInvoice(
        //         invoiceData: invoiceData,
        //         template: template,
        //       ),
        //       helper.buildPdfReservationInvoice(
        //         invoiceData: invoiceData,
        //         template: miniTemplate,
        //       ),
        //     ]);

        final Uint8List first = await helper.buildPdfReservationInvoice(
          invoiceData: invoiceData,
          template: template,
        );
        final Uint8List second = await helper.buildPdfReservationInvoice(
          invoiceData: invoiceData,
          template: miniTemplate,
        );

        final List<Uint8List?> previewBytes =
            await Future.wait<Uint8List?>(<Future<Uint8List?>>[
              InvoiceHelper.rasterizeFirstPage(first, dpi: 96),
              InvoiceHelper.rasterizeFirstPage(second, dpi: 96),
            ]);

        logger.i(
          'Generated preview for template ${template.id} (${templateType.familyId})',
        );

        templates.add(template);
        final String? templateId = template.id;
        if (templateId != null) {
          final Uint8List? previewImageBytes = previewBytes[0];
          final Uint8List? miniPreviewImageBytes = previewBytes[1];
          if (previewImageBytes != null) {
            previews[templateId] = previewImageBytes;
          }
          if (miniPreviewImageBytes != null) {
            miniPreviews[templateId] = miniPreviewImageBytes;
          }
        }
      }

      final InvoiceTemplate firstTemplate = templates.first;
      final Uint8List? firstPreview = previews[firstTemplate.id];

      emit(
        state.copyWith(
          status: RequestStatus.success,
          exampleTemplates: templates,
          templatePreviews: previews,
          templateMiniPreviews: miniPreviews,
          exampleInvoiceData: invoiceData,
          exampleTemplateAssetPath: _templateFamilies.first.familyAssetPath,
          examplePdfBytes: null,
          examplePreviewImageBytes: firstPreview,
          clearErrorMessage: true,
        ),
      );
    } catch (error, stackTrace) {
      logger.e(
        'Error initializing invoice templates',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> loadSelectedTemplate() async => _appearanceRepository
      .getAppearanceSettings()
      .then((Either<ApiException, AppearanceSettings> result) {
        result.fold(
          (ApiException failure) => emit(
            state.copyWith(
              generationStatus: RequestStatus.failure,
              errorMessage: failure.toString(),
            ),
          ),
          (AppearanceSettings settings) {
            final String selectedId =
                settings.invoiceTemplate?.attributeValue ??
                InvoiceTemplateType.invoiceTemplate.id;

            final SalonAttribute invoiceAttr =
                settings.invoiceTemplate ??
                SalonAttribute(
                  attributeName: SalonAttribute.invoiceTemplateIdKey,
                  attributeValue: selectedId,
                );

            logger.i(
              'Loaded selected invoice template: ${invoiceAttr.id} with value: ${invoiceAttr.attributeValue}',
            );

            emit(
              state.copyWith(
                salonInvoiceConfig: invoiceAttr,
                clearErrorMessage: true,
              ),
            );
          },
        );
      });

  Future<Either<String, void>> saveSelectedTemplate() async {
    if (state.saveStatus.isLoading) {
      return const Left<String, void>('Save operation is already in progress.');
    }

    emit(
      state.copyWith(
        saveStatus: RequestStatus.loading,
        clearErrorMessage: true,
      ),
    );

    final Either<ApiException, void> result = await _appearanceRepository
        .updateSalonAttribute(
          attribute: state.salonInvoiceConfig?.copyWith(
            attributeName: SalonAttribute.invoiceTemplateIdKey,
            attributeValue: state.selectedTemplate?.id ?? '',
          ),
        );

    return result.fold(
      (ApiException failure) async {
        // Fallback send a create request if the attribute was not found (e.g. 422 Unprocessable Entity)
        if (failure.statusNumber == 422) {
          final Either<ApiException, SalonAttribute> createResult =
              await _appearanceRepository.createSalonAttribute(
                name: SalonAttribute.invoiceTemplateIdKey,
                value: state.selectedTemplate?.id ?? '',
              );

          return createResult.fold(
            (ApiException createFailure) {
              emit(
                state.copyWith(
                  saveStatus: RequestStatus.failure,
                  errorMessage: createFailure.toString(),
                ),
              );
              return Left<String, void>(createFailure.toString());
            },
            (SalonAttribute createdAttribute) {
              final String selectedId =
                  state.selectedTemplate?.id ??
                  InvoiceTemplateType.invoiceTemplate.id;
              final SalonAttribute invoiceAttr = createdAttribute.copyWith(
                attributeName: SalonAttribute.invoiceTemplateIdKey,
                attributeValue: selectedId,
              );

              emit(
                state.copyWith(
                  salonInvoiceConfig: invoiceAttr,
                  saveStatus: RequestStatus.success,
                  successMessage: 'invoice_templates.saved_success'.tr(),
                ),
              );
              return const Right<String, void>(null);
            },
          );
        }

        emit(
          state.copyWith(
            saveStatus: RequestStatus.failure,
            errorMessage: failure.toString(),
          ),
        );
        return Left<String, void>(failure.toString());
      },
      (_) {
        final String selectedId =
            state.selectedTemplate?.id ??
            InvoiceTemplateType.invoiceTemplate.id;
        final SalonAttribute invoiceAttr = SalonAttribute(
          attributeName: SalonAttribute.invoiceTemplateIdKey,
          attributeValue: selectedId,
        );

        emit(
          state.copyWith(
            salonInvoiceConfig: invoiceAttr,
            saveStatus: RequestStatus.success,
            successMessage: 'invoice_templates.saved_success'.tr(),
          ),
        );
        return const Right<String, void>(null);
      },
    );
  }

  Future<void> generateExampleInvoice(
    BuildContext context,
    InvoiceTemplate template,
  ) async {
    final InvoiceData? invoiceData = state.exampleInvoiceData;
    if (invoiceData == null) {
      emit(
        state.copyWith(
          generationStatus: RequestStatus.failure,
          errorMessage: 'invoice_templates.example_not_ready'.tr(),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        generationStatus: RequestStatus.loading,
        clearErrorMessage: true,
      ),
    );

    try {
      final String? salonLogoUrl = salon?.imagePath;

      final InvoiceHelper helper = await InvoiceHelper.init(
        invoiceData: invoiceData,
        salonImage: salonLogoUrl != null && salonLogoUrl.isNotEmpty
            ? CachedNetworkImageProvider(salonLogoUrl)
            : const AssetImage(AppStrings.appLogo),
      );
      final Uint8List pdfBytes = await helper.buildPdfReservationInvoice(
        invoiceData: invoiceData,
        template: template,
      );

      if (!context.mounted) {
        return;
      }

      helper.showGeneratedInvoicePreview(
        context: context,
        pdfBytes: pdfBytes,
        invoiceData: invoiceData,
      );

      if (isClosed) {
        return;
      }

      emit(
        state.copyWith(
          generationStatus: RequestStatus.success,
          examplePdfBytes: pdfBytes,
          salonInvoiceConfig: SalonAttribute(
            attributeName: SalonAttribute.invoiceTemplateIdKey,
            attributeValue:
                template.id ??
                state.salonInvoiceConfig?.attributeValue ??
                InvoiceTemplateType.invoiceTemplate.id,
          ),
        ),
      );
    } catch (error) {
      if (isClosed) {
        return;
      }

      emit(
        state.copyWith(
          generationStatus: RequestStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void selectTemplateById(String? templateId) => emit(
    state.copyWith(
      salonInvoiceConfig:
          state.salonInvoiceConfig?.copyWith(
            attributeName: SalonAttribute.invoiceTemplateIdKey,
            attributeValue: templateId ?? '',
          ) ??
          SalonAttribute(
            attributeName: SalonAttribute.invoiceTemplateIdKey,
            attributeValue: templateId ?? '',
          ),
    ),
  );

  Future<InvoiceTemplate> _loadTemplate(String assetPath) async {
    final String rawTemplate = await rootBundle.loadString(assetPath);
    return InvoiceTemplate.fromJson(
      jsonDecode(rawTemplate) as Map<String, dynamic>,
    );
  }

  ImageProvider<Object> _buildSalonImageProvider() {
    final String? salonLogoUrl = salon?.imagePath;
    if (salonLogoUrl != null && salonLogoUrl.isNotEmpty) {
      return CachedNetworkImageProvider(salonLogoUrl);
    }

    return const AssetImage(AppStrings.appLogo);
  }

  InvoiceData _buildPreviewInvoiceData() {
    final DateTime startTime = DateTime.now().copyWith(
      hour: 15,
      minute: 30,
      second: 0,
      millisecond: 0,
      microsecond: 0,
    );
    final DateTime finishTime = startTime.add(const Duration(hours: 2));

    final Service haircutService = Service(
      id: 'svc-haircut',
      name: 'قص وتصفيف',
      price: 170,
      orderCount: 1,
      duration: Duration(minutes: 60),
    );
    final Service careService = Service(
      id: 'svc-care',
      name: 'عناية بالشعر',
      price: 120,
      orderCount: 1,
      duration: Duration(minutes: 45),
    );
    final ServicesPackage bridalPackage = ServicesPackage(
      id: 'pkg-bridal',
      name: 'باقة العناية',
      price: 250,
      orderCount: 1,
      services: <Service>[haircutService, careService],
      actualPrice: 290,
      discountAmount: 40,
    );

    final Reservation reservation = Reservation(
      id: '1234',
      totalPriceCredit: 200,
      totalPriceCash: 220,
      totalTax: 63,
      startTime: startTime,
      finishTime: finishTime,
      services: <Service>[haircutService],
      servicesPackage: <ServicesPackage>[bridalPackage],
      timeCreated: startTime.subtract(const Duration(days: 1)),
      paymentMethod: PaymentMethod.cash_and_credit,
      totalPrice: 420,
      actualPrice: 450,
      discount: 30,
      tax: 0.15,
      createdBy: _appServices.user?.id ?? _appServices.user?.name ?? 'preview',
      status: ElementStatus.completed,
    );

    final String salonName = salon?.name.trim().isNotEmpty == true
        ? salon!.name
        : 'صالون شريك';
    final String creatorName = _appServices.user?.name.trim().isNotEmpty == true
        ? _appServices.user!.name
        : 'أخصائية شريك';
    final String salonLogo = salon?.imagePath?.trim().isNotEmpty == true
        ? salon!.imagePath!
        : AppStrings.appLogo;

    return InvoiceData(
      salonName: salonName,
      salonLogo: salonLogo,
      creatorName: creatorName,
      currency: 'SAR',
      reservation: reservation,
      user: _appServices.user ?? User(name: creatorName),
    );
  }
}
