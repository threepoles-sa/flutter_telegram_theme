import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/helper/invoice_helper/invoice_helper.dart';
import 'package:salon_template/modules/invoice_templates/models/invoice_template.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/invoice_data.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';

part 'invoice_templates_state.dart';

class InvoiceTemplatesCubit extends Cubit<InvoiceTemplatesState> {
  static const String _a4TemplateAssetPath =
      'assets/templates/invoice_template_a4.json';

  InvoiceTemplatesCubit() : super(const InvoiceTemplatesState());

  Future<void> init() async {
    emit(state.copyWith(status: RequestStatus.loading));

    try {
      final String rawTemplate = await rootBundle.loadString(
        _a4TemplateAssetPath,
      );
      final InvoiceTemplate template = InvoiceTemplate.fromJson(
        jsonDecode(rawTemplate) as Map<String, dynamic>,
      );
      final InvoiceData invoiceData = _buildDummyInvoiceData();
      final InvoiceHelper helper = await InvoiceHelper.init(
        invoiceData: invoiceData,
        salonImage: const AssetImage(AppStrings.appLogo),
      );
      final Uint8List pdfBytes = await helper.buildPdfReservationInvoice(
        invoiceData: invoiceData,
        template: template,
      );
      final Uint8List? previewImageBytes =
          await InvoiceHelper.rasterizeFirstPage(pdfBytes, dpi: 96);

      emit(
        state.copyWith(
          status: RequestStatus.success,
          exampleTemplates: <InvoiceTemplate>[template],
          exampleInvoiceData: invoiceData,
          exampleTemplateAssetPath: _a4TemplateAssetPath,
          examplePdfBytes: pdfBytes,
          examplePreviewImageBytes: previewImageBytes,
          selectedTemplateId: template.id,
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

  Future<void> generateExampleInvoice(BuildContext context) async {
    final InvoiceTemplate? template = state.selectedTemplate;
    final InvoiceData? invoiceData = state.exampleInvoiceData;
    if (template == null || invoiceData == null) {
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
      final InvoiceHelper helper = await InvoiceHelper.init(
        invoiceData: invoiceData,
        salonImage: const AssetImage(AppStrings.appLogo),
      );
      final Uint8List pdfBytes =
          state.examplePdfBytes ??
          await helper.buildPdfReservationInvoice(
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

  void selectTemplateById(String? templateId) {
    // Allow nullable clear selection.
    emit(state.copyWith(selectedTemplateId: templateId));
  }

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
      time: 60,
    );
    final Service careService = Service(
      id: 'svc-care',
      name: 'عناية بالشعر',
      price: 120,
      orderCount: 1,
      time: 45,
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
      id: 'INV-2026-001',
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
