/*
* This file contains the code for generating a PDF invoice for an reservation.
* It includes functions for building the content of the invoice and saving the PDF file.
* The invoice includes information such as salon name, reservation number, specialist name, reservation date and time, services provided, financial information (actual price, discount, total cash and credit, tax, total price), and the name of the reservation creator.
* The generated PDF file can be previewed and downloaded.
*/

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/invoice_data.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';

class InvoiceHelper {
  final pw.ImageProvider? salonImage;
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
    this.sarIconSvg,
  });

  static Future<InvoiceHelper> init({
    required InvoiceData invoiceData,
    ImageProvider? salonImage,
  }) async {
    final pw.ImageProvider? imageProvider = salonImage == null
        ? null
        : await flutterImageProvider(salonImage);

    // Load materials
    final pw.Font mainFont = pw.Font.ttf(
      await rootBundle.load(AppStrings.dinNextRegularFontPath),
    );
    final pw.Font mainFontBold = pw.Font.ttf(
      await rootBundle.load(AppStrings.dinNextBoldFontPath),
    );
    final pw.Font mainFontExtraBold = pw.Font.ttf(
      await rootBundle.load(AppStrings.dinNextBoldFontPath),
    );
    final pw.TextStyle textStyle = pw.TextStyle(
      fontFallback: <pw.Font>[mainFont, mainFontExtraBold, mainFontBold],
      font: mainFont,
      fontSize: 6,
    );

    // Try to load SAR icon SVG (optional)
    String? sarSvg;
    try {
      sarSvg = await rootBundle.loadString(AppStrings.sarIcon);
    } catch (_) {
      sarSvg = null;
    }

    return InvoiceHelper._(
      salonImage: imageProvider,
      invoiceData: invoiceData,
      mainFont: mainFont,
      mainFontBold: mainFontBold,
      mainFontExtraBold: mainFontExtraBold,
      textStyle: textStyle,
      sarIconSvg: sarSvg,
    );
  }

  String translate(String key, String language) =>
      translations[key]?[language] ?? key;

  /// Generates a PDF invoice matching the blade template design (invoice.blade.php)
  /// Always outputs in Arabic to match the blade template
  Future<Uint8List> buildPdfReservationInvoice(
    BuildContext context, {
    required InvoiceData invoiceData,
    bool printDirectly = false,
  }) async {
    final Uint8List salonImageBytes = await rootBundle
        .load(AppStrings.shareekTitledLogo)
        .then((ByteData data) => data.buffer.asUint8List());
    // Colors matching blade template
    final PdfColor salonNameColor = PdfColor.fromHex('#064e3b');
    final PdfColor tableHeaderBg = PdfColor.fromHex('#d0e4e1');
    final PdfColor footerColor = PdfColor.fromHex('#59a096');
    final PdfColor textColor = PdfColor.fromInt(kBlackColor.toARGB32());
    final PdfColor mutedColor = PdfColor.fromHex('#6b7280');
    final PdfColor borderColor = PdfColor.fromHex('#e5e7eb');
    final pw.EdgeInsets cellPadding = const pw.EdgeInsets.symmetric(
      vertical: 12,
      horizontal: 8,
    );
    // Text styles
    final pw.TextStyle normalText = textStyle.copyWith(
      fontSize: 13,
      color: textColor,
    );
    final pw.TextStyle boldText = normalText.copyWith(
      font: mainFontBold,
      fontWeight: pw.FontWeight.bold,
      color: textColor,
    );
    final pw.TextStyle mutedText = normalText.copyWith(
      color: mutedColor,
      fontSize: 12,
    );
    final pw.TextStyle headerText = boldText.copyWith(fontSize: 22);

    // Calculate totals matching blade logic
    final double subtotal = invoiceData.reservation.totalPrice;
    final double discount = invoiceData.reservation.discount;
    final double taxAmount = subtotal * invoiceData.reservation.tax;
    final double totalBeforeTax = subtotal - taxAmount;
    final double taxPercent = invoiceData.reservation.tax * 100;
    final double totalAmount = invoiceData.reservation.totalPrice;
    final double cashAmount = invoiceData.reservation.totalPriceCash;
    final double cardAmount = invoiceData.reservation.totalPriceCredit;

    // Build services list
    final List<Map<String, dynamic>> services = <Map<String, dynamic>>[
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
    ];

    final pw.Document pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          theme: pw.ThemeData.withFont(
            base: mainFont,
            fontFallback: textStyle.fontFallback,
            bold: mainFontBold,
          ),
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          orientation: pw.PageOrientation.portrait,
          margin: const pw.EdgeInsets.all(30),
        ),
        build: (pw.Context context) => <pw.Widget>[
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: <pw.Widget>[
                // Header section
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: <pw.Widget>[
                    pw.Spacer(),

                    // Left side: Salon info
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: <pw.Widget>[
                          if (salonImage != null)
                            pw.Image(
                              salonImage!,
                              height: 100,
                              fit: pw.BoxFit.contain,
                            ),
                          if (salonImage != null) pw.SizedBox(height: 8),
                          pw.Text(
                            invoiceData.salonName,
                            style: boldText.copyWith(
                              fontSize: 20,
                              color: salonNameColor,
                            ),
                            textAlign: pw.TextAlign.center,
                          ),
                          if (invoiceData.salonName.isNotEmpty)
                            pw.SizedBox(height: 4),
                          // Could add salon address here if available
                        ],
                      ),
                    ),

                    // Right side: Invoice number and date
                    pw.Expanded(
                      child: pw.Align(
                        alignment: pw.AlignmentDirectional.centerEnd,
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: <pw.Widget>[
                            pw.Text(
                              'فاتورة رقم ${invoiceData.reservation.id}',
                              style: headerText,
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              invoiceData.reservation.startTime.formatDate() +
                                  ' ' +
                                  invoiceData.reservation.startTime
                                      .formatDateToTime(),
                              style: mutedText,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 18),

                // Items table
                pw.Table(
                  border: pw.TableBorder(
                    bottom: pw.BorderSide(color: borderColor),
                    horizontalInside: pw.BorderSide(color: borderColor),
                  ),
                  columnWidths: <int, pw.TableColumnWidth>{
                    0: const pw.FlexColumnWidth(3),
                    1: const pw.FlexColumnWidth(1),
                  },
                  children: <pw.TableRow>[
                    // Header row
                    pw.TableRow(
                      decoration: pw.BoxDecoration(color: tableHeaderBg),
                      children: <pw.Widget>[
                        pw.Padding(
                          padding: cellPadding,
                          child: pw.Text(
                            'السعر',
                            style: boldText,
                            textAlign: pw.TextAlign.left,
                          ),
                        ),
                        pw.Padding(
                          padding: cellPadding,
                          child: pw.Text('الخدمة', style: boldText),
                        ),
                      ],
                    ),

                    // Service rows
                    ...services.map(
                      (Map<String, dynamic> item) => pw.TableRow(
                        children: <pw.Widget>[
                          pw.Padding(
                            padding: cellPadding,
                            child: _getMoneyText(
                              amount: (item['price'] as double),
                              currency: invoiceData.currency,
                              color: textColor,
                            ),
                          ),
                          pw.Padding(
                            padding: cellPadding,
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: <pw.Widget>[
                                pw.Text(
                                  item['name'] as String,
                                  style: boldText.copyWith(fontSize: 12),
                                ),
                                if ((item['discount'] as double) > 0)
                                  pw.Row(
                                    children: <pw.Widget>[
                                      pw.Text(
                                        'الخصم: ',
                                        style: mutedText.copyWith(fontSize: 11),
                                      ),
                                      _getMoneyText(
                                        amount: (item['discount'] as double),
                                        currency: invoiceData.currency,
                                        color: mutedColor,
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 18),

                // Summary section
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.start,
                  children: <pw.Widget>[
                    pw.Container(
                      width: 360,
                      child: pw.Column(
                        children: <pw.Widget>[
                          _buildSummaryRow(
                            'المجموع',
                            subtotal,
                            invoiceData.currency,
                            normalText,
                            boldText,
                            padding: cellPadding,
                          ),
                          _buildSummaryRow(
                            'الخصم',
                            discount,
                            invoiceData.currency,
                            normalText,
                            boldText,
                            padding: cellPadding,
                          ),
                          _buildSummaryRow(
                            'الإجمالي قبل الضريبة',
                            totalBeforeTax,
                            invoiceData.currency,
                            normalText,
                            boldText,
                            padding: cellPadding,
                          ),
                          if (taxAmount > 0)
                            _buildSummaryRow(
                              'الضريبة (${taxPercent.toStringAsFixed(0)}%)',
                              taxAmount,
                              invoiceData.currency,
                              normalText,
                              boldText,
                              padding: cellPadding,
                            ),
                          if (cashAmount > 0)
                            _buildSummaryRow(
                              'المدفوع نقداً',
                              cashAmount,
                              invoiceData.currency,
                              normalText,
                              boldText,
                              padding: cellPadding,
                            ),
                          if (cardAmount > 0)
                            _buildSummaryRow(
                              'المدفوع بالبطاقة',
                              cardAmount,
                              invoiceData.currency,
                              normalText,
                              boldText,
                              padding: cellPadding,
                            ),
                          pw.SizedBox(height: 4),
                          pw.Container(
                            padding: cellPadding,
                            decoration: pw.BoxDecoration(
                              border: pw.Border(
                                top: pw.BorderSide(color: textColor, width: 2),
                              ),
                            ),
                            child: pw.Row(
                              mainAxisAlignment:
                                  pw.MainAxisAlignment.spaceBetween,
                              children: <pw.Widget>[
                                pw.Text('الإجمالي', style: boldText),
                                _getMoneyText(
                                  amount: totalAmount,
                                  currency: invoiceData.currency,
                                  color: textColor,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 18),

                // Meta info
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: <pw.Widget>[
                    pw.Spacer(),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: <pw.Widget>[
                        pw.Text(
                          'الأخصائي: ${invoiceData.creatorName}',
                          style: normalText,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        footer: (pw.Context context) => context.pageNumber == context.pagesCount
            ? pw.Center(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: <pw.Widget>[
                    pw.Text(
                      'شكراً لزيارتكم.',
                      style: boldText.copyWith(
                        fontSize: 16,
                        color: footerColor,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 30),
                    pw.Text(
                      'مدعوم بواسطة',
                      style: normalText.copyWith(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 8),

                    pw.Image(
                      pw.MemoryImage(salonImageBytes),
                      height: 64,
                      fit: pw.BoxFit.contain,
                    ),
                  ],
                ),
              )
            : pw.SizedBox(),
      ),
    );

    final Uint8List pdfBytes = await pdf.save();

    if (printDirectly) {
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        format: PdfPageFormat.a4,
      );
    }

    return pdfBytes;
  }

  /// Helper method to build a summary row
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
    required Map<String, dynamic> template,
    required InvoiceData invoiceData,
  }) async {
    try {
      // Use the class-level `translate` method
      final pw.Font mainFont = await _loadFont(AppStrings.almaraiFontPath);
      final pw.Font mainFontBold = await _loadFont(
        AppStrings.almaraiBoldFontPath,
      );
      final pw.Font mainFontExtraBold = await _loadFont(
        AppStrings.almaraiExtraBoldFontPath,
      );

      final pw.TextStyle textStyle = pw.TextStyle(
        fontFallback: <pw.Font>[mainFont, mainFontExtraBold, mainFontBold],
        font: mainFont,
        fontSize: textSize,
      );

      final Map<String, dynamic> settings =
          template['settings'] ?? <String, dynamic>{};
      final String language = settings['language'] ?? 'ar';

      final List<pw.Widget> pdfContent = <pw.Widget>[];
      _buildTemplateSection(template['header'], pdfContent, language);
      _buildTemplateSection(template['content'], pdfContent, language);
      _buildTemplateSection(template['footer'], pdfContent, language);

      // Create PDF document
      final pw.Document pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          pageTheme: pw.PageTheme(
            theme: pw.ThemeData.withFont(
              base: mainFont,
              fontFallback: textStyle.fontFallback,
              bold: mainFontBold,
            ),
            pageFormat: PdfPageFormat.roll57,
            textDirection: language == 'ar'
                ? pw.TextDirection.rtl
                : pw.TextDirection.ltr,
            orientation: pw.PageOrientation.natural,
          ),
          build: (pw.Context context) => pw.Directionality(
            textDirection: language == 'ar'
                ? pw.TextDirection.rtl
                : pw.TextDirection.ltr,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              mainAxisSize: pw.MainAxisSize.max,
              children: pdfContent,
            ),
          ),
        ),
      );

      final Uint8List pdfByte = await pdf.save();

      if (!context.mounted) {
        return;
      }

      context.appRouter.pushWidget(
        PdfPreview(
          build: (PdfPageFormat format) => pdfByte,
          canChangePageFormat: false,
          canDebug: false,
          canChangeOrientation: false,
          actions: <Widget>[
            IconButton(
              icon: const Icon(FontAwesomeIcons.download, color: Colors.white),
              onPressed: () async => DeviceHelper.saveDocumentToLocal(
                fileBytes: pdfByte,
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
    } catch (error, stackTrace) {
      logger.e(
        'Error generating custom invoice: $error',
        stackTrace: stackTrace,
      );
      CustomSnackBar.error(
        context,
        message: LocaleKeys.error_occurred_while_generating_invoice.tr(),
      );
    }
  }

  Future<pw.Font> _loadFont(String path) async =>
      pw.Font.ttf(await rootBundle.load(path));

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
        return invoiceData.reservation.paidPrice.toCurrency;
      case 'discount':
        return invoiceData.reservation.discount.toCurrency;
      case 'total_price':
        return invoiceData.reservation.totalPrice.toCurrency;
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
