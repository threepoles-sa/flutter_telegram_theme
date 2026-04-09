/*
* This file contains the code for generating a PDF invoice for an reservation.
* It includes functions for building the content of the invoice and saving the PDF file.
* The invoice includes information such as salon name, reservation number, specialist name, reservation date and time, services provided, financial information (actual price, discount, total cash and credit, tax, total price), and the name of the reservation creator.
* The generated PDF file can be previewed and downloaded.
*/

import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_isolate/flutter_isolate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/invoice_templates/models/invoice_template.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/invoice_data.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:uuid/uuid.dart';
part './invoice_dynamic_renderer.dart';
part './invoice_isolate_entries.dart';
part './invoice_pdf_renderer.dart';

class _InvoicePdfAssets {
  final Uint8List footerLogoBytes;
  final Uint8List fontBytes;
  final Uint8List fontBoldBytes;
  final Uint8List fontExtraBoldBytes;
  final String? sarIconSvg;

  const _InvoicePdfAssets({
    required this.footerLogoBytes,
    required this.fontBytes,
    required this.fontBoldBytes,
    required this.fontExtraBoldBytes,
    required this.sarIconSvg,
  });
}

Future<void>? _invoiceDateFormattingInitialization;

Future<void> _ensureInvoiceDateFormattingInitialized() =>
    _invoiceDateFormattingInitialization ??= Future.wait<void>(<Future<void>>[
      initializeDateFormatting('en'),
      initializeDateFormatting('ar'),
    ]).then((_) {});

class InvoiceHelper {
  static Future<_InvoicePdfAssets>? _cachedAssets;

  /// Call this during app initialization to pre-load PDF assets and prevent lag on first use
  static Future<void> prefetchAssets() => _loadPdfAssets();

  static Future<_InvoicePdfAssets> _loadPdfAssets() {
    return _cachedAssets ??= _loadPdfAssetsInternal();
  }

  static Future<_InvoicePdfAssets> _loadPdfAssetsInternal() async {
    String? sarIconSvg;
    try {
      sarIconSvg = await rootBundle.loadString(AppStrings.sarIcon);
    } catch (_) {
      sarIconSvg = null;
    }

    final List<dynamic> assets = await Future.wait<dynamic>([
      rootBundle
          .load(AppStrings.shareekTitledLogo)
          .then((ByteData d) => d.buffer.asUint8List()),
      rootBundle
          .load(AppStrings.dinNextRegularFontPath)
          .then((ByteData d) => d.buffer.asUint8List()),
      rootBundle
          .load(AppStrings.dinNextBoldFontPath)
          .then((ByteData d) => d.buffer.asUint8List()),
      rootBundle
          .load(AppStrings.dinNextBoldFontPath)
          .then((ByteData d) => d.buffer.asUint8List()),
    ]);

    // Log loaded asset sizes to help debug heavy payloads
    try {
      logger.i(
        'Loaded PDF assets: footerLogo=${(assets[0] as Uint8List).length} bytes, '
        'font=${(assets[1] as Uint8List).length} bytes, '
        'fontBold=${(assets[2] as Uint8List).length} bytes, '
        'fontExtraBold=${(assets[3] as Uint8List).length} bytes, '
        'sarIconLoaded=${sarIconSvg != null}',
      );
    } catch (_) {
      // ignore logging errors
    }

    return _InvoicePdfAssets(
      footerLogoBytes: assets[0] as Uint8List,
      fontBytes: assets[1] as Uint8List,
      fontBoldBytes: assets[2] as Uint8List,
      fontExtraBoldBytes: assets[3] as Uint8List,
      sarIconSvg: sarIconSvg,
    );
  }

  /// Estimate the approximate byte-size of a payload map to aid debugging.
  static int _estimatePayloadByteSize(Map<String, dynamic> payload) {
    int total = 0;
    payload.forEach((_, dynamic value) {
      if (value == null) return;
      if (value is Uint8List) {
        total += value.length;
      } else if (value is List<int>) {
        total += value.length;
      } else if (value is ByteData) {
        total += value.lengthInBytes;
      } else if (value is String) {
        total += value.length;
      } else {
        try {
          total += jsonEncode(value).length;
        } catch (_) {
          // ignore
        }
      }
    });
    return total;
  }

  final pw.ImageProvider? salonImage;
  final Uint8List? salonImageBytes;
  InvoiceData invoiceData;

  /*
  * Materials
  *
  * 1- Fonts
  * 2- Text style
  * 3- Colors
  * 4- Widgets
  * */

  final pw.Font mainFont;
  final pw.Font mainFontBold;
  final pw.Font mainFontExtraBold;

  final pw.TextStyle textStyle;

  // Optional SVG content for SAR icon
  final String? sarIconSvg;
  final double textSize = 13;

  final PdfColor primaryColor = PdfColor.fromInt(kPrimaryColor.toARGB32());

  final pw.SizedBox verticalSpace = pw.SizedBox(height: 18);
  final pw.SizedBox smallVerticalSpace = pw.SizedBox(height: 8);

  final pw.SizedBox horizontalSpace = pw.SizedBox(width: 18);
  final pw.SizedBox smallHorizontalSpace = pw.SizedBox(width: 8);

  // Translations map moved to class level
  static const Map<String, Map<String, String>>
  translations = <String, Map<String, String>>{
    'service_price': <String, String>{'en': 'Price', 'ar': 'السعر'},
    'service_name': <String, String>{'en': 'Service', 'ar': 'الخدمة'},
    'service_counter': <String, String>{'en': '#', 'ar': '#'},
    'date_time': <String, String>{'en': 'Date & Time', 'ar': 'التاريخ والوقت'},
    'invoice_number': <String, String>{
      'en': 'Invoice Number',
      'ar': 'فاتورة رقم',
    },
    'actual_price': <String, String>{
      'en': 'Actual Price',
      'ar': 'السعر الفعلي',
    },
    'discount': <String, String>{'en': 'Discount', 'ar': 'الخصم'},
    'total_credit': <String, String>{
      'en': 'Total Credit',
      'ar': 'مجموع البطاقة',
    },
    'total_cash': <String, String>{'en': 'Total Cash', 'ar': 'مجموع النقد'},
    'tax': <String, String>{'en': 'Tax', 'ar': 'الضريبة'},
    'total_price': <String, String>{'en': 'Total Price', 'ar': 'الإجمالي'},
    'created_by': <String, String>{'en': 'Specialist', 'ar': 'الأخصائي'},
    'payment_method': <String, String>{
      'en': 'Payment Method',
      'ar': 'طريقة الدفع',
    },
    'cash': <String, String>{'en': 'Cash', 'ar': 'نقدي'},
    'credit_card': <String, String>{'en': 'Credit Card', 'ar': 'بطاقة ائتمان'},
    'credit_card_cash': <String, String>{
      'en': 'Credit Card & Cash',
      'ar': 'بطاقة ائتمان ونقدي',
    },
  };

  InvoiceHelper._({
    required this.invoiceData,
    required this.mainFont,
    required this.mainFontBold,
    required this.mainFontExtraBold,
    required this.textStyle,
    this.salonImage,
    this.salonImageBytes,
    this.sarIconSvg,
  });

  static Future<InvoiceHelper> init({
    required InvoiceData invoiceData,
    ImageProvider? salonImage,
  }) async {
    // Load cached PDF assets and resolve the salon image concurrently.
    // flutterImageProvider and _loadImageBytes work on the same source but
    // produce different representations; both are I/O-bound and independent.
    final bool assetsCachedBefore = _cachedAssets != null;
    logger.i(
      'InvoiceHelper.init start: reservation=${invoiceData.reservation.id} salonImageProvided=${salonImage != null} assetsCachedBefore=$assetsCachedBefore',
    );
    final (
      _InvoicePdfAssets assets,
      pw.ImageProvider? imageProvider,
      Uint8List? salonBytes,
    ) = await (
      _loadPdfAssets(),
      salonImage == null
          ? Future<pw.ImageProvider?>.value(null)
          : flutterImageProvider(salonImage),
      salonImage == null
          ? Future<Uint8List?>.value(null)
          : _loadImageBytes(salonImage),
    ).wait;

    // Build pw.Font from the already-loaded bytes (zero-copy sublist view).
    final pw.Font mainFont = pw.Font.ttf(
      ByteData.sublistView(assets.fontBytes),
    );
    final pw.Font mainFontBold = pw.Font.ttf(
      ByteData.sublistView(assets.fontBoldBytes),
    );
    final pw.Font mainFontExtraBold = pw.Font.ttf(
      ByteData.sublistView(assets.fontExtraBoldBytes),
    );
    final pw.TextStyle textStyle = pw.TextStyle(
      fontFallback: <pw.Font>[mainFont, mainFontExtraBold, mainFontBold],
      font: mainFont,
      fontSize: 6,
    );

    try {
      logger.i(
        'InvoiceHelper.init fonts built: main=${assets.fontBytes.length} bold=${assets.fontBoldBytes.length} extra=${assets.fontExtraBoldBytes.length} salonBytes=${salonBytes?.length ?? 0}',
      );
    } catch (_) {}

    return InvoiceHelper._(
      salonImage: imageProvider,
      salonImageBytes: salonBytes,
      invoiceData: invoiceData,
      mainFont: mainFont,
      mainFontBold: mainFontBold,
      mainFontExtraBold: mainFontExtraBold,
      textStyle: textStyle,
      sarIconSvg: assets.sarIconSvg,
    );
  }

  String translate(String key, String language) =>
      translations[key]?[language] ?? key;

  static Map<String, dynamic> buildReservationInvoicePayload(
    InvoiceData invoiceData,
  ) => <String, dynamic>{
    'salonName': invoiceData.salonName,
    'creatorName': invoiceData.creatorName,
    'currency': invoiceData.currency,
    'reservationId': invoiceData.reservation.id.toString(),
    'reservationDate': invoiceData.reservation.startTime.formatDate(),
    'reservationTime': invoiceData.reservation.startTime.formatDateToTime(),
    'subtotal': invoiceData.reservation.totalPrice,
    'discount': invoiceData.reservation.discount,
    'tax': invoiceData.reservation.tax,
    'totalAmount': invoiceData.reservation.totalPrice,
    'cashAmount': invoiceData.reservation.totalPriceCash,
    'cardAmount': invoiceData.reservation.totalPriceCredit,
    'services': <Map<String, dynamic>>[
      ...invoiceData.servicesPackages.map(
        (ServicesPackage pkg) => <String, dynamic>{
          'name': pkg.name,
          'price': pkg.price,
          'discount': 0.0,
        },
      ),
      ...invoiceData.services.map(
        (Service svc) => <String, dynamic>{
          'name': svc.name,
          'price': svc.price,
          'discount': 0.0,
        },
      ),
    ],
  };

  static Future<Uint8List?> _loadImageBytes(ImageProvider imageProvider) async {
    final Completer<Uint8List?> completer = Completer<Uint8List?>();
    final ImageStream stream = imageProvider.resolve(
      const ImageConfiguration(),
    );

    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (ImageInfo info, bool syncCall) async {
        final ByteData? data = await info.image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        stream.removeListener(listener);
        completer.complete(data?.buffer.asUint8List());
      },
      onError: (Object error, StackTrace? stackTrace) {
        stream.removeListener(listener);
        completer.complete(null);
      },
    );

    stream.addListener(listener);
    return completer.future;
  }

  static Future<Uint8List?> _loadImageBytesFromSource(String source) async {
    if (source.isEmpty) {
      return null;
    }

    final Uri? uri = Uri.tryParse(source);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      try {
        final ByteData data = await NetworkAssetBundle(
          uri,
        ).load(source).timeout(const Duration(seconds: 15));
        return data.buffer.asUint8List();
      } catch (_) {
        return null;
      }
    }

    try {
      final ByteData data = await rootBundle.load(source);
      return data.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List?> _resolveTemplateLogoBytes(InvoiceTemplate template) async {
    final String? logoSource = template.settings.logoImage;
    if (logoSource == null || logoSource.isEmpty) {
      return null;
    }

    return _loadImageBytesFromSource(logoSource);
  }

  Future<Uint8List?> _resolveTemplateFooterLogoBytes(
    InvoiceTemplate template,
  ) async {
    final String? logoSource = template.settings.footerLogoImage;
    if (logoSource == null || logoSource.isEmpty) {
      return null;
    }

    return _loadImageBytesFromSource(logoSource);
  }

  static Map<String, dynamic> _buildDynamicTemplatePayload({
    required InvoiceData invoiceData,
    required InvoiceTemplate template,
    required _InvoicePdfAssets assets,
    Uint8List? salonImageBytes,
    Uint8List? footerLogoBytes,
    String? sarIconSvg,
  }) => <String, dynamic>{
    'template_json': jsonEncode(template.toJson()),
    'salon_name': invoiceData.salonName,
    'creator_name': invoiceData.creatorName,
    'currency': invoiceData.currency,
    'reservation_id': invoiceData.reservation.id.toString(),
    'reservation_start_time': invoiceData.reservation.startTime
        .toIso8601String(),
    'reservation_finish_time': invoiceData.reservation.finishTime
        .toIso8601String(),
    'reservation_time_created': invoiceData.reservation.timeCreated
        .toIso8601String(),
    'total_price_credit': invoiceData.reservation.totalPriceCredit,
    'total_price_cash': invoiceData.reservation.totalPriceCash,
    'total_tax': invoiceData.reservation.totalTax,
    'payment_method': invoiceData.reservation.paymentMethod.name,
    'total_price': invoiceData.reservation.totalPrice,
    'actual_price': invoiceData.reservation.actualPrice,
    'discount': invoiceData.reservation.discount,
    'tax': invoiceData.reservation.tax,
    'created_by': invoiceData.reservation.createdBy,
    'status': invoiceData.reservation.status.name,
    'services': invoiceData.services
        .map(
          (Service service) => <String, dynamic>{
            'name': service.name,
            'price': service.price,
          },
        )
        .toList(growable: false),
    'services_packages': invoiceData.servicesPackages
        .map(
          (ServicesPackage package) => <String, dynamic>{
            'name': package.name,
            'price': package.price,
          },
        )
        .toList(growable: false),
    'font_bytes': assets.fontBytes,
    'font_bold_bytes': assets.fontBoldBytes,
    'font_extra_bold_bytes': assets.fontExtraBoldBytes,
    'sar_icon_svg': assets.sarIconSvg ?? sarIconSvg,
    if (salonImageBytes != null) 'salon_image_bytes': salonImageBytes,
    if (footerLogoBytes != null) 'footer_logo_bytes': footerLogoBytes,
  };

  /// Generates a PDF invoice matching the blade template design (invoice.blade.php)
  /// Always outputs in Arabic to match the blade template
  Future<Uint8List> buildPdfReservationInvoice({
    required InvoiceData invoiceData,
    InvoiceTemplate? template,
    bool printDirectly = false,
  }) async {
    logger.i(
      'buildPdfReservationInvoice start: reservation=${invoiceData.reservation.id} template=${template?.id ?? 'none'} printDirectly=$printDirectly',
    );
    if (template != null) {
      // Resolve both logo sources concurrently — they are independent fetches.
      final (
        Uint8List? templateLogoBytes,
        Uint8List? templateFooterLogoBytes,
      ) = await (
        _resolveTemplateLogoBytes(template),
        _resolveTemplateFooterLogoBytes(template),
      ).wait;
      final Uint8List? effectiveSalonImageBytes =
          salonImageBytes ?? templateLogoBytes;

      Uint8List pdfBytes;
      if (kIsWeb) {
        pdfBytes = await _buildDynamicTemplatePdfBytes(
          invoiceData: invoiceData,
          template: template,
          salonImageBytes: effectiveSalonImageBytes,
          footerLogoBytes: templateFooterLogoBytes,
        );
      } else {
        final _InvoicePdfAssets assets = await _loadPdfAssets();
        final Map<String, dynamic> payload = _buildDynamicTemplatePayload(
          invoiceData: invoiceData,
          template: template,
          assets: assets,
          salonImageBytes: effectiveSalonImageBytes,
          footerLogoBytes: templateFooterLogoBytes,
          sarIconSvg: sarIconSvg,
        );

        final int payloadSize = _estimatePayloadByteSize(payload);
        logger.i(
          'Prepared dynamic template payload (template=${template.id}) size=${payloadSize} bytes',
        );

        try {
          pdfBytes = await _buildReservationInvoiceInIsolate(payload);
        } catch (error, stackTrace) {
          logger.w(
            'Falling back to main isolate dynamic template PDF generation: '
            '$error',
            stackTrace: stackTrace,
          );
          pdfBytes = await _buildDynamicTemplatePdfBytes(
            invoiceData: invoiceData,
            template: template,
            salonImageBytes: effectiveSalonImageBytes,
            footerLogoBytes: templateFooterLogoBytes,
          );
        }
      }

      logger.i(
        'buildPdfReservationInvoice finished (template=${template.id}) output=${pdfBytes.length} bytes',
      );

      if (printDirectly) {
        await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => pdfBytes,
          format: template.settings.pageFormat.pdfPageFormat,
        );
      }

      return pdfBytes;
    }

    final _InvoicePdfAssets assets = await _loadPdfAssets();

    final Map<String, dynamic> payload = <String, dynamic>{
      ...buildReservationInvoicePayload(invoiceData),
      'salonImageBytes': salonImageBytes,
      'footerLogoBytes': assets.footerLogoBytes,
      'sarIconSvg': assets.sarIconSvg ?? sarIconSvg,
      'fontBytes': assets.fontBytes,
      'fontBoldBytes': assets.fontBoldBytes,
      'fontExtraBoldBytes': assets.fontExtraBoldBytes,
    };

    Uint8List pdfBytes;
    if (kIsWeb) {
      pdfBytes = await _buildReservationInvoicePdfBytes(payload);
    } else {
      final int payloadSize = _estimatePayloadByteSize(payload);
      logger.i('Prepared static A4 payload size=${payloadSize} bytes');
      try {
        pdfBytes = await _buildReservationInvoiceInIsolate(payload);
      } catch (error, stackTrace) {
        logger.w(
          'Falling back to main isolate PDF generation: $error',
          stackTrace: stackTrace,
        );
        pdfBytes = await _buildReservationInvoicePdfBytes(payload);
      }
      logger.i(
        'buildPdfReservationInvoice finished (A4) output=${pdfBytes.length} bytes',
      );
    }

    if (printDirectly) {
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        format: PdfPageFormat.a4,
      );
    }

    return pdfBytes;
  }

  static Future<Uint8List> _buildReservationInvoiceInIsolate(
    Map<String, dynamic> payload,
  ) async {
    final ReceivePort port = ReceivePort('InvoicePdfPort-${const Uuid().v4()}');
    FlutterIsolate? isolate;
    final int payloadSize = _estimatePayloadByteSize(payload);
    final String reservationId =
        (payload['reservation_id'] ?? payload['reservationId'] ?? '')
            .toString();
    logger.i(
      'Spawning FlutterIsolate for invoice (reservation=$reservationId, payloadBytes=$payloadSize)',
    );
    final Stopwatch sw = Stopwatch()..start();
    try {
      final Map<String, dynamic> message = <String, dynamic>{
        ...payload,
        'sendPort': port.sendPort,
      };
      isolate = await FlutterIsolate.spawn(
        _reservationInvoiceIsolateEntry,
        message,
      );
      final dynamic result = await port.first.timeout(
        const Duration(seconds: 90),
        onTimeout: () => <String, String>{
          'error': 'Invoice PDF generation timed out',
        },
      );
      sw.stop();
      if (result is Uint8List) {
        logger.i(
          'Isolate finished (reservation=$reservationId) in ${sw.elapsedMilliseconds}ms, outputBytes=${result.length}',
        );
        return result;
      }
      if (result is Map && result['error'] != null) {
        logger.e(
          'Isolate returned error for reservation=$reservationId: ${result['error']}',
        );
        throw Exception(result['error']);
      }
      logger.e(
        'Isolate returned unexpected result for reservation=$reservationId: $result',
      );
      throw Exception('Failed to generate invoice PDF in isolate');
    } finally {
      try {
        port.close();
      } catch (_) {}
      try {
        isolate?.kill();
      } catch (e, st) {
        logger.w('Failed to kill isolate: $e', error: e, stackTrace: st);
      }
    }
  }

  static Future<Uint8List> buildPdfReservationInvoiceInFlutterIsolate({
    required Map<String, dynamic> payload,
    String? salonLogoUrl,
  }) async {
    // Ensure assets are loaded and attach raw bytes to the payload to avoid any rootBundle calls
    final _InvoicePdfAssets assets = await _loadPdfAssets();

    payload['footerLogoBytes'] = assets.footerLogoBytes;
    payload['fontBytes'] = assets.fontBytes;
    payload['fontBoldBytes'] = assets.fontBoldBytes;
    payload['fontExtraBoldBytes'] = assets.fontExtraBoldBytes;
    payload['sarIconSvg'] = assets.sarIconSvg;

    final ReceivePort port = ReceivePort(
      'InvoicePdfGenerationPort-${const Uuid().v4()}',
    );
    FlutterIsolate? isolate;
    final int payloadSize = _estimatePayloadByteSize(payload);
    logger.i(
      'Spawning FlutterIsolate (from payload entry) payloadBytes=$payloadSize salonLogoUrl=${salonLogoUrl ?? 'none'}',
    );
    final Stopwatch sw = Stopwatch()..start();
    try {
      final Map<String, dynamic> message = <String, dynamic>{
        'sendPort': port.sendPort,
        'payload': payload,
        'salonLogoUrl': salonLogoUrl,
      };
      isolate = await FlutterIsolate.spawn(
        _reservationInvoiceFromPayloadIsolateEntry,
        message,
      );
      final dynamic result = await port.first.timeout(
        const Duration(seconds: 90),
        onTimeout: () => <String, String>{
          'error': 'Invoice PDF generation timed out',
        },
      );
      sw.stop();
      if (result is Uint8List) {
        logger.i(
          'Payload isolate finished in ${sw.elapsedMilliseconds}ms outputBytes=${result.length}',
        );
        return result;
      }
      if (result is Map && result['error'] != null) {
        logger.e('Payload isolate returned error: ${result['error']}');
        throw Exception(result['error']);
      }
      logger.e('Payload isolate returned unexpected result: $result');
      throw Exception('Failed to generate invoice PDF in isolate');
    } finally {
      try {
        port.close();
      } catch (_) {}
      try {
        isolate?.kill();
      } catch (e, st) {
        logger.w(
          'Failed to kill payload isolate: $e',
          error: e,
          stackTrace: st,
        );
      }
    }
  }

  static Future<Uint8List?> rasterizeFirstPage(
    Uint8List pdfBytes, {
    double dpi = 72,
  }) async {
    logger.i('rasterizeFirstPage start: pdfBytes=${pdfBytes.length} dpi=$dpi');
    try {
      await for (final PdfRaster page in Printing.raster(
        pdfBytes,
        pages: const <int>[0],
        dpi: dpi,
      )) {
        final Uint8List png = await page.toPng();
        logger.i('rasterizeFirstPage produced pngBytes=${png.length}');
        return png;
      }
    } catch (e, st) {
      logger.w('rasterizeFirstPage failed: $e', error: e, stackTrace: st);
    }

    return null;
  }

  /// Helper method to build a summary row
  // ignore: unused_element
  pw.Widget _buildSummaryRow(
    String label,
    double amount,
    String currency,
    pw.TextStyle normalStyle,
    pw.TextStyle boldStyle, {
    pw.EdgeInsets? padding,
  }) => pw.Container(
    padding: padding ?? const pw.EdgeInsets.symmetric(vertical: 4),
    decoration: pw.BoxDecoration(
      border: pw.Border(
        bottom: pw.BorderSide(color: PdfColor.fromHex('#e5e7eb')),
      ),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: <pw.Widget>[
        pw.Text(label, style: normalStyle),
        _getMoneyText(
          amount: amount,
          currency: currency,
          color: normalStyle.color,
        ),
      ],
    ),
  );

  Future<void> createCustomInvoice({
    required BuildContext context,
    required InvoiceTemplate template,
    required InvoiceData invoiceData,
  }) async {
    try {
      final Uint8List pdfByte = await buildPdfReservationInvoice(
        invoiceData: invoiceData,
        template: template,
      );

      if (!context.mounted) {
        return;
      }

      showGeneratedInvoicePreview(
        context: context,
        pdfBytes: pdfByte,
        invoiceData: invoiceData,
      );
    } catch (error, stackTrace) {
      logger.e(
        'Error generating custom invoice: $error',
        stackTrace: stackTrace,
      );
      if (context.mounted) {
        CustomSnackBar.error(
          context,
          message: LocaleKeys.error_occurred_while_generating_invoice.tr(),
        );
      }
    }
  }

  void showGeneratedInvoicePreview({
    required BuildContext context,
    required Uint8List pdfBytes,
    required InvoiceData invoiceData,
  }) {
    if (!context.mounted) {
      return;
    }

    context.appRouter.pushWidget(
      PdfPreview(
        build: (PdfPageFormat format) => pdfBytes,
        canChangePageFormat: false,
        canDebug: false,
        canChangeOrientation: false,
        actions: <Widget>[
          IconButton(
            icon: const Icon(FontAwesomeIcons.download, color: Colors.white),
            onPressed: () async => DeviceHelper.saveDocumentToLocal(
              fileBytes: pdfBytes,
              fileName: 'invoice_${invoiceData.reservation.id}',
              onSuccess: () {
                CustomSnackBar.successful(
                  context,
                  message: LocaleKeys.file_saved_successfully.tr(),
                );
              },
              onError: () {
                CustomSnackBar.error(
                  context,
                  message: LocaleKeys.error_occurred_while_saving_file.tr(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> createCustomInvoiceFromJson({
    required BuildContext context,
    required Map<String, dynamic> templateJson,
    required InvoiceData invoiceData,
  }) => createCustomInvoice(
    context: context,
    template: InvoiceTemplate.fromJson(templateJson),
    invoiceData: invoiceData,
  );

  // ignore: unused_element
  Future<pw.Font> _loadFont(String path) async =>
      pw.Font.ttf(await rootBundle.load(path));

  // ignore: unused_element
  void _buildTemplateSection(
    Map<String, dynamic>? section,
    List<pw.Widget> pdfContent,
    String language,
  ) {
    if (section == null) {
      return;
    }

    section.forEach((String key, value) {
      final pw.Widget widget = getWidget(
        type: key,
        data: value,
        language: language,
      );

      pdfContent.add(widget);
    });
  }

  /// This function is used to build the content of the invoice and save it as a PDF file.
  /// [config] is a map that contains the configuration of the invoice.
  /// [config] contains the following keys:
  /// - boarder_width: The width of the border of the table.
  /// - border_color: The color of the border of the table.
  /// - header_alignment: The alignment of the header titles.
  /// - header_font_size: The font size of the header titles.
  /// - header_font_weight: The font weight of the header titles.
  /// - header_text_color: The color of the header titles.
  /// - cell_alignment: The alignment of the cell titles.
  /// - cell_font_size: The font size of the cell titles.
  /// - cell_font_weight: The font weight of the cell titles.
  /// - cell_text_color: The color of the cell titles.
  /// - header_titles: is the map that contains the titles of the header.
  ///   - service_price: The title of the service price column.
  ///   - service_name: The title of the service name column.
  ///   - service_counter: The title of the service counter column.
  ///

  pw.Table _getServicesTable({
    required Map<String, dynamic> config,
    required String language,
  }) {
    int servicesCounter = 1;

    final List<String> servicesHeader = config.containsKey('header_titles')
        ? <String>[
            config['header_titles']['service_price'] ?? 'السعر',
            config['header_titles']['service_name'] ?? 'الخدمة',
            config['header_titles']['service_counter'] ?? '#',
          ]
        : <String>['السعر', 'الخدمة', '#'];
    final List<List<dynamic>> servicesRows = <List<dynamic>>[
      ...invoiceData.servicesPackages.map(
        (ServicesPackage servicePackage) => <dynamic>[
          servicePackage.price.toString(),
          servicePackage.name,
          (servicesCounter++).toString(),
        ],
      ),
      ...invoiceData.services.map(
        (Service service) => <dynamic>[
          service.price.toString(),
          service.name,
          (servicesCounter++).toString(),
        ],
      ),
    ];

    // Generate the rows of the table.
    final List<List<String>> tableRows = List<List<String>>.generate(
      servicesRows.length,
      (int row) => List<String>.generate(
        servicesHeader.length,
        (int col) => servicesRows[row][col],
      ),
    );

    // Add footer row. if is it exists in the config.
    if (config.containsKey('footer_row') && config['footer_row'] != null) {
      final Map<String, dynamic> footerRow = config['footer_row'];
      tableRows.add(<String>[]);

      // Add services counter to the footer row.
      if (footerRow.containsKey('service_price')) {
        tableRows[tableRows.length - 1].insert(
          0,
          _getValue(key: footerRow['service_price'], language: language) ??
              footerRow['service_price'],
        );
      } else {
        // Add empty cell, to avoid index out of range error.
        tableRows[tableRows.length - 1].insert(0, '');
      }

      // Add services type to the footer row.
      if (footerRow.containsKey('service_name')) {
        tableRows[tableRows.length - 1].insert(
          1,
          _getValue(key: footerRow['service_name'], language: language) ??
              footerRow['service_name'],
        );
      } else {
        // Add empty cell, to avoid index out of range error.
        tableRows[tableRows.length - 1].insert(1, '');
      }

      // Add services counter to the footer row.
      if (footerRow.containsKey('service_counter')) {
        tableRows[tableRows.length - 1].insert(
          2,
          _getValue(key: footerRow['service_counter'], language: language) ??
              footerRow['service_counter'],
        );
      } else {
        // Add empty cell, to avoid index out of range error.
        tableRows[tableRows.length - 1].insert(2, '');
      }
    }

    // Services table
    return pw.TableHelper.fromTextArray(
      headers: servicesHeader,
      tableDirection: pw.TextDirection.rtl,
      headerDirection: pw.TextDirection.rtl,
      border: pw.TableBorder.all(
        color: config.containsKey('border_color')
            ? PdfColor.fromHex(config['border_color'])
            : PdfColors.white,
        width: config['border_width'] ?? 1,
      ),
      headerAlignment: _getAlignment(alignment: config['header_alignment']),
      cellAlignment: _getAlignment(alignment: config['cell_alignment']),
      cellPadding: const pw.EdgeInsets.all(5),
      headerStyle: textStyle.copyWith(
        font: mainFontExtraBold,
        // fontBold: mainFontExtraBold,
        fontSize: config['header_font_size'] ?? textSize,
        fontWeight: _getFontWeight(fontWeight: 'header_font_weight'),
        color: config.containsKey('header_text_color')
            ? PdfColor.fromHex(config['header_text_color'])
            : PdfColor.fromInt(kBlackColor.toARGB32()),
      ),
      cellStyle: textStyle.copyWith(
        fontWeight: _getFontWeight(fontWeight: 'cell_text_size'),
        fontSize: config['cell_font_size'] ?? textSize,
        color: config.containsKey('cell_text_color')
            ? PdfColor.fromHex(config['cell_text_color'])
            : PdfColor.fromInt(kBlackColor.toARGB32()),
      ),
      data: tableRows,
    );
  }

  /// Returns a [pw.Widget] based on the given [type] of widget.
  /// The [type] is the name of the widget.
  /// The [data] is the data of the widget.
  ///
  pw.Widget getWidget({
    required String type,
    required Map<String, dynamic> data,
    required String language,
  }) {
    switch (type) {
      case 'text':
        return pw.Text(
          translate(data['value'], language),
          style: textStyle.copyWith(
            fontSize: data['font_size'],
            color: data.containsKey('color')
                ? PdfColor.fromHex(data['color'])
                : null,
            fontWeight: _getFontWeight(fontWeight: data['font_weight']),
          ),
        );
      case 'text_value':
        return pw.Text(
          _getValue(key: data['value'], language: language) ??
              translate(data['value'], language),
          style: textStyle.copyWith(
            fontSize: data['font_size'],
            color: data.containsKey('color')
                ? PdfColor.fromHex(data['color'])
                : null,
            fontWeight: _getFontWeight(fontWeight: data['font_weight']),
          ),
        );

      case 'services_table':
        return _getServicesTable(config: data, language: language);
      case 'image':
        return salonImage == null
            ? pw.SizedBox()
            : pw.Image(
                salonImage!,
                height: data['height'] ?? 100, // Default height
                width: data['width'] ?? 100, // Default width
              );
      case 'column':
        return pw.Column(
          children: List<pw.Widget>.from(
            (data['children'] as List<dynamic>).map(
              (child) => getWidget(
                type: child.entries.first.key,
                data: child.entries.first.value,
                language: language,
              ),
            ),
          ),
        );
      case 'row':
        return pw.Row(
          mainAxisAlignment: _getMainAxisAlignment(data['main_axis_alignment']),
          children: List<pw.Widget>.from(
            (data['children'] as List<dynamic>).map(
              (child) => getWidget(
                type: child.entries.first.key,
                data: child.entries.first.value,
                language: language,
              ),
            ),
          ),
        );
      case 'container':
        return pw.Container(
          child: getWidget(
            type: (data['child'] as Map<String, dynamic>).keys.first,
            data: (data['child'] as Map<String, dynamic>).values.first,
            language: language,
          ),
        );
      case 'padding':
        return pw.Padding(
          padding: pw.EdgeInsets.all(data['padding'] ?? 0), // Default padding
          child: getWidget(
            type: (data['child'] as Map<String, dynamic>).keys.first,
            data: (data['child'] as Map<String, dynamic>).values.first,
            language: language,
          ),
        );
      case 'align':
        return pw.Align(
          alignment: _getAlignment(alignment: data['alignment']),
          child: getWidget(
            type: (data['child'] as Map<String, dynamic>).keys.first,
            data: (data['child'] as Map<String, dynamic>).values.first,
            language: language,
          ),
        );
      case 'sized_box':
        return pw.SizedBox(
          width: data['width'] ?? 0, // Default width
          height: data['height'] ?? 0, // Default height
          child: data.containsKey('child')
              ? getWidget(
                  type: (data['child'] as Map<String, dynamic>).keys.first,
                  data: (data['child'] as Map<String, dynamic>).values.first,
                  language: language,
                )
              : null,
        );
      case 'expanded':
        return pw.Expanded(
          flex: data['flex'] ?? 1, // Default flex
          child: getWidget(
            type: (data['child'] as Map<String, dynamic>).keys.first,
            data: (data['child'] as Map<String, dynamic>).values.first,
            language: language,
          ),
        );
      case 'center':
        return pw.Center(
          child: getWidget(
            type: (data['child'] as Map<String, dynamic>).keys.first,
            data: (data['child'] as Map<String, dynamic>).values.first,
            language: language,
          ),
        );
      case 'vertical_space':
        return pw.SizedBox(height: data['height'] ?? 18); // Default height
      case 'horizontal_space':
        return pw.SizedBox(width: data['width'] ?? 18); // Default width
      case 'horizontal_line':
        return pw.Container(
          color: data.containsKey('color')
              ? PdfColor.fromHex(data['color'])
              : PdfColors.black, // Default color
          height: data['height'] ?? 4, // Default height
          width: double.maxFinite,
        );
      case 'financial_row':
        final PdfColor? valueFontColor = data.containsKey('value_font_color')
            ? PdfColor.fromHex(data['value_font_color'])
            : null;
        return pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.start,
          mainAxisSize: pw.MainAxisSize.max,
          children: <pw.Widget>[
            pw.Expanded(
              flex: 4,
              child: pw.Text(
                translate(data['label'], language),
                style: textStyle.copyWith(
                  fontSize: data['font_size'] ?? textSize,
                  color: data.containsKey('label_font_color')
                      ? PdfColor.fromHex(data['label_font_color'])
                      : null,
                  fontWeight: _getFontWeight(fontWeight: 'label_font_weight'),
                ),
              ),
            ),
            pw.Expanded(
              flex: 2,
              child: _getMoneyText(
                amount:
                    double.tryParse(
                      _getValue(key: data['amount'], language: language) ?? '0',
                    ) ??
                    0,
                currency: _getValue(key: 'currency', language: language) ?? '',
                color: valueFontColor,
              ),
            ),
          ],
        );
      case 'spacer':
        return pw.Spacer();
      default:
        // Handle cases where the type contains a number at the end
        final RegExp regex = RegExp(r'\d+$');
        if (regex.hasMatch(type)) {
          final String result = type.replaceFirstMapped(
            regex,
            (Match match) => '',
          );
          return getWidget(type: result, data: data, language: language);
        }
        return pw.Container();
    }
  }

  pw.MainAxisAlignment _getMainAxisAlignment(String? alignment) {
    switch (alignment) {
      case 'start':
        return pw.MainAxisAlignment.start;
      case 'end':
        return pw.MainAxisAlignment.end;
      case 'center':
        return pw.MainAxisAlignment.center;
      case 'spaceBetween':
        return pw.MainAxisAlignment.spaceBetween;
      case 'spaceAround':
        return pw.MainAxisAlignment.spaceAround;
      case 'spaceEvenly':
        return pw.MainAxisAlignment.spaceEvenly;
      default:
        return pw.MainAxisAlignment.start; // Default alignment
    }
  }

  /// This function is used to retrieve the value of a key from the [InvoiceData] object.
  /// It takes the [key] and the [invoiceData] as parameters.
  /// The [key] is the name of the value to be retrieved.
  /// The [invoiceData] is the [InvoiceData] object that contains the values.
  /// The function returns the value of the given key.
  /// If the key is not found, it returns null.
  /// The function is used to retrieve the values of the invoice template.
  /// The invoice template is a JSON file that contains the structure of the invoice.
  ///
  /// Available keys:
  /// - salon_name: The name of the salon.
  /// - creator_name: The name of the reservation creator.
  /// - reservation_id: The id of the reservation.
  /// - specialist_name: The name of the specialist.
  /// - start_date: The date of the reservation.
  /// - start_time: The time of the reservation.
  /// - start_date_and_time: The date and time of the reservation.
  /// - actual_price: The final price of the reservation.
  /// - discount: The discount of the reservation.
  /// - total_price: The total price of the reservation.
  /// - total_price_cash: The total price of the reservation paid in cash.
  /// - total_price_credit: The total price of the reservation paid by credit card.
  /// - tax: The tax of the reservation.
  /// - tax_percentage: The tax percentage of the reservation.
  /// - payment_method: The payment method of the reservation.
  ///
  /// The function is used to retrieve the values of the invoice template. If the key is not found, it returns null.
  ///
  String? _getValue({required String key, required String language}) {
    switch (key) {
      case 'salon_name':
        return invoiceData.salonName;
      // case 'creator_name':
      //   return invoiceData.creatorName;
      case 'reservation_id':
        return invoiceData.reservation.id.toString();
      case 'specialist_name':
        return invoiceData.creatorName;
      case 'start_date':
        return invoiceData.reservation.startTime.formatDate();
      case 'start_time':
        return invoiceData.reservation.startTime.formatTime();
      case 'start_date_and_time':
        return '${invoiceData.reservation.startTime.formatDate()} - ${invoiceData.reservation.startTime.formatTime()}';
      case 'actual_price':
        return invoiceData.reservation.actualPrice?.toCurrency ?? '';
      case 'discount':
        return invoiceData.reservation.discount.toCurrency;
      case 'total_price':
        return invoiceData.reservation.totalPrice?.toCurrency ?? '';
      case 'total_price_cash':
        return invoiceData.reservation.totalPriceCash.toCurrency;
      case 'total_price_credit':
        return invoiceData.reservation.totalPriceCredit.toCurrency;
      case 'tax':
        return invoiceData.reservation.tax.toCurrency;
      case 'tax_percentage':
        return (invoiceData.reservation.tax * 100).toString();
      case 'payment_method':
        // return invoiceData.reservation.paymentMethod.name.tr();
        return translate(
          invoiceData.reservation.paymentMethod.isCash
              ? 'cash'
              : invoiceData.reservation.paymentMethod.isCredit
              ? 'credit'
              : 'credit_and_cash',
          language,
        );
      case 'currency':
        return invoiceData.currency;
      default:
        return null;
    }
  }

  /// Returns [Alignment] based on the given [alignment] string.
  /// The [alignment] is the name of the alignment.
  ///
  pw.Alignment _getAlignment({required String? alignment}) {
    switch (alignment) {
      case 'top_left':
        return pw.Alignment.topLeft;
      case 'top_center':
        return pw.Alignment.topCenter;
      case 'top_right':
        return pw.Alignment.topRight;
      case 'center_left':
        return pw.Alignment.centerLeft;
      case 'center':
        return pw.Alignment.center;
      case 'center_right':
        return pw.Alignment.centerRight;
      case 'bottom_left':
        return pw.Alignment.bottomLeft;
      case 'bottom_center':
        return pw.Alignment.bottomCenter;
      case 'bottom_right':
        return pw.Alignment.bottomRight;

      default:
        return pw.Alignment.centerRight;
    }
  }

  /// Returns [FontWeight] based on the given [fontWeight] string.
  pw.FontWeight _getFontWeight({required String? fontWeight}) {
    switch (fontWeight) {
      case 'bold':
        return pw.FontWeight.bold;
      case 'normal':
        return pw.FontWeight.normal;
      default:
        return pw.FontWeight.normal;
    }
  }

  /// Returns a [pw.Widget] that displays the amount and currency.
  ///
  /// - [amount] is the amount to be displayed.
  /// - [currency] is the currency to be displayed.
  ///
  pw.Widget _getMoneyText({
    required double amount,
    required String currency,
    PdfColor? color,
  }) => pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.end,
    children: <pw.Widget>[
      pw.Text(
        amount.toCurrency,
        style: textStyle.copyWith(
          fontSize: textSize,
          fontWeight: pw.FontWeight.bold,
          color: color ?? primaryColor,
        ),
      ),
      pw.SizedBox(width: 2),
      // If SAR and SVG available, render icon; otherwise render currency text
      if (currency.toUpperCase() == 'SAR' && sarIconSvg != null)
        pw.Container(
          width: 18,
          height: 12,
          child: pw.SvgImage(svg: sarIconSvg!),
        )
      else
        pw.Text(
          currency,
          style: textStyle.copyWith(
            fontSize: textSize,
            fontWeight: pw.FontWeight.bold,
            color: color,
          ),
        ),
    ],
  );
}
