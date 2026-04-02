import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_strings.dart';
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
import 'package:sharik_app_core/data/translations/locale_keys.g.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';

part 'invoice_templates_state.dart';

class InvoiceTemplatesCubit extends Cubit<InvoiceTemplatesState> {
  final AppearanceRepository _appearanceRepository = AppearanceRepository();
  final AppServices _appServices = GetIt.I<AppServices>();
  late final Salon? salon = _appServices.salon;

  static final List<String> _templatesAssetPaths = InvoiceTemplateType.values
      .map((InvoiceTemplateType type) => type.assetPath)
      .toList(growable: false);

  InvoiceTemplatesCubit() : super(const InvoiceTemplatesState());

  Future<void> init() async {
    emit(state.copyWith(status: RequestStatus.loading));

    try {
      loadSelectedTemplate();
      final InvoiceData invoiceData = _buildDummyInvoiceData();
      final InvoiceHelper helper = await InvoiceHelper.init(
        invoiceData: invoiceData,
        salonImage: const AssetImage(AppStrings.appLogo),
      );

      final List<InvoiceTemplate> templates = <InvoiceTemplate>[];
      final Map<String, Uint8List> previews = <String, Uint8List>{};

      await Future.wait(
        _templatesAssetPaths.map((String assetPath) async {
          final String rawTemplate = await rootBundle.loadString(assetPath);
          final InvoiceTemplate template = InvoiceTemplate.fromJson(
            jsonDecode(rawTemplate) as Map<String, dynamic>,
          );
          final Uint8List pdfBytes = await helper.buildPdfReservationInvoice(
            invoiceData: invoiceData,
            template: template,
          );
          final Uint8List? previewImageBytes =
              await InvoiceHelper.rasterizeFirstPage(pdfBytes, dpi: 96);

          templates.add(template);
          final String? templateId = template.id;
          if (previewImageBytes != null && templateId != null) {
            previews[templateId] = previewImageBytes;
          }
        }),
      );

      final InvoiceTemplate firstTemplate = templates.first;
      final Uint8List? firstPreview = previews[firstTemplate.id];

      emit(
        state.copyWith(
          status: RequestStatus.success,
          exampleTemplates: templates,
          templatePreviews: previews,
          exampleInvoiceData: invoiceData,
          exampleTemplateAssetPath: _templatesAssetPaths.first,
          examplePdfBytes: null,
          examplePreviewImageBytes: firstPreview,
          clearErrorMessage: true,
        ),
      );
    } catch (error) {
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
          (AppearanceSettings settings) => emit(
            state.copyWith(
              appearanceSettings: settings,
              selectedTemplateId:
                  settings.invoiceTemplateId ??
                  InvoiceTemplateType.invoiceTemplate.id,
              clearErrorMessage: true,
            ),
          ),
        );
      });

  Future<Either<String, void>> saveSelectedTemplate() async {
    if (state.saveStatus.isLoading) {
      return const Left<String, void>('Save operation is already in progress.');
    }

    final AppearanceSettings? currentSettings = state.appearanceSettings
        ?.copyWith(invoiceTemplateId: state.selectedTemplateId);

    if (currentSettings == null || state.selectedTemplateId == null) {
      return Left<String, void>(LocaleKeys.error_happened.tr());
    }

    emit(
      state.copyWith(
        saveStatus: RequestStatus.loading,
        clearErrorMessage: true,
      ),
    );

    final Either<ApiException, AppearanceSettings> result =
        await _appearanceRepository.replaceAppearanceSettings(
          attributes: <SalonAttribute>[
            SalonAttribute(
              attributeName: SalonAttribute.invoiceTemplateIdKey,
              attributeValue: state.selectedTemplateId ?? '',
            ),
          ],
        );

    return result.fold(
      (ApiException failure) {
        emit(
          state.copyWith(
            saveStatus: RequestStatus.failure,
            errorMessage: failure.toString(),
          ),
        );
        return Left<String, void>(failure.toString());
      },
      (AppearanceSettings settings) {
        emit(
          state.copyWith(
            appearanceSettings: settings,
            saveStatus: RequestStatus.success,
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
          errorMessage: 'Invoice template example is not ready yet.',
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
          selectedTemplateId: template.id,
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

  void selectTemplateById(String? templateId) =>
      emit(state.copyWith(selectedTemplateId: templateId));

  InvoiceData _buildDummyInvoiceData() {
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
      createdBy: 'demo-specialist',
      status: ElementStatus.completed,
    );

    return InvoiceData(
      salonName: 'صالون شريك التجريبي',
      salonLogo: AppStrings.appLogo,
      creatorName: 'أخصائية تجريبية',
      currency: 'SAR',
      reservation: reservation,
      user: User(name: 'أخصائية تجريبية'),
    );
  }
}
