/*
* This file contains the code for generating a PDF invoice for an appointment.
* It includes functions for building the content of the invoice and saving the PDF file.
* The invoice includes information such as salon name, appointment number, specialist name, appointment date and time, services provided, financial information (actual price, discount, total cash and credit, tax, total price), and the name of the appointment creator.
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
import 'package:salon_template/data/extensions/currency_double.dart';
import 'package:salon_template/data/models/invoice_data.dart';
import 'package:salon_template/data/models/order_filter.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/helper/device_helper.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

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

  final PdfColor primaryColor = PdfColor.fromInt(kPrimaryColor.value);

  final pw.SizedBox verticalSpace = pw.SizedBox(height: 40);
  final pw.SizedBox smallVerticalSpace = pw.SizedBox(height: 10);

  InvoiceHelper._({
    required this.invoiceData,
    required this.mainFont,
    required this.mainFontBold,
    required this.mainFontExtraBold,
    required this.textStyle,
    this.salonImage,
  });

  static Future<InvoiceHelper> init({
    required InvoiceData invoiceData,
    ImageProvider? salonImage,
  }) async {
    final pw.ImageProvider? imageProvider =
        salonImage == null ? null : await flutterImageProvider(salonImage);

    // Load materials
    final pw.Font mainFont = pw.Font.ttf(
      await rootBundle.load(AppStrings.almaraiFontPath),
    );
    final pw.Font mainFontBold = pw.Font.ttf(
      await rootBundle.load(AppStrings.almaraiBoldFontPath),
    );
    final pw.Font mainFontExtraBold = pw.Font.ttf(
      await rootBundle.load(AppStrings.almaraiExtraBoldFontPath),
    );
    final pw.TextStyle textStyle = pw.TextStyle(
      fontFallback: <pw.Font>[
        mainFont,
        mainFontExtraBold,
        mainFontBold,
      ],
      font: mainFont,
      fontSize: 15,
    );

    return InvoiceHelper._(
      salonImage: imageProvider,
      invoiceData: invoiceData,
      mainFont: mainFont,
      mainFontBold: mainFontBold,
      mainFontExtraBold: mainFontExtraBold,
      textStyle: textStyle,
    );
  }

  /// This function is used to build the content of the invoice and save it as a PDF file.
  /// It takes the [context] and the [invoiceData] as parameters.
  /// The [invoiceData] contains the information needed to build the invoice.
  ///
  Future<void> buildPdfAppointmentContent(
    BuildContext context, {
    required InvoiceData invoiceData,
  }) async {
    final pw.TextStyle financialTextStyle = textStyle.copyWith(fontSize: 16);

    final List<String> servicesHeader = <String>[
      'السعر',
      'الخدمة',
      '#',
    ];
    int servicesCounter = 1;
    final List<List<dynamic>> servicesRows = <List<dynamic>>[
      ...invoiceData.appointment.servicesPackage.map(
        (ServicesPackage servicePackage) => <dynamic>[
          servicePackage.price.toString(),
          servicePackage.nameAr,
          (servicesCounter++).toString(),
        ],
      ),
      ...invoiceData.appointment.services.map(
        (Service service) => <dynamic>[
          service.price.toString(),
          service.nameAr,
          (servicesCounter++).toString(),
        ],
      ),
    ];

    /*
    *  Build pdf invoice file
    * */
    final pw.Document pdf = pw.Document();

    final pw.Container horizontalLine = pw.Container(
      color: PdfColor.fromInt(kPrimaryColorBrighter.value),
      height: 10,
      width: double.maxFinite,
    );
    pdf.addPage(
      pw.Page(
        pageTheme: pw.PageTheme(
          theme: pw.ThemeData.withFont(
            base: mainFont,
            fontFallback: textStyle.fontFallback,
            bold: mainFontBold,
          ),
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          orientation: pw.PageOrientation.natural,
        ),
        build: (pw.Context context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisSize: pw.MainAxisSize.max,
            children: <pw.Widget>[
              // Header (Salon name & appointment number)
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: <pw.Widget>[
                  pw.Column(
                    children: <pw.Widget>[
                      pw.Text(
                        'فاتورة رقم',
                        style: textStyle.copyWith(fontSize: 16),
                      ),
                      pw.Text(
                        invoiceData.appointment.appointmentId.toString(),
                        style: textStyle.copyWith(fontSize: 16),
                      ),
                    ],
                  ),
                  pw.Text(
                    invoiceData.salonName,
                    style: textStyle.copyWith(
                      fontSize: 30,
                      font: mainFontExtraBold,
                      fontWeight: pw.FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
              verticalSpace,
              horizontalLine.build(context),
              verticalSpace,

              // Specialist date && appointment time
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 6),
                child: pw.Text(
                  invoiceData.specialist.name,
                  style: textStyle.copyWith(
                    font: mainFontExtraBold,
                    color: primaryColor,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.Row(
                children: <pw.Widget>[
                  pw.Text(
                    ' - ${DateTimeUtilities.formatDate(invoiceData.appointment.finishTime)}',
                    style: textStyle,
                  ),
                  pw.Text(
                    '${DateTimeUtilities.formatDateToTime(date: invoiceData.appointment.finishTime, onlyAr: true)} ',
                    style: textStyle,
                  ),
                ],
              ),
              verticalSpace,

              // Services table
              pw.TableHelper.fromTextArray(
                headers: servicesHeader,
                tableDirection: pw.TextDirection.rtl,
                headerDirection: pw.TextDirection.rtl,
                border: pw.TableBorder.all(color: PdfColors.white),
                headerAlignment: pw.Alignment.centerRight,
                cellAlignment: pw.Alignment.centerRight,
                cellPadding: const pw.EdgeInsets.all(5),
                headerStyle: textStyle.copyWith(
                  font: mainFontExtraBold,
                  fontWeight: pw.FontWeight.bold,
                  color: primaryColor,
                ),
                cellStyle: textStyle,
                data: List<List<String>>.generate(
                  servicesRows.length,
                  (int row) => List<String>.generate(
                    servicesHeader.length,
                    (int col) => servicesRows[row][col],
                  ),
                ),
              ),
              verticalSpace,
              horizontalLine.build(context),
              verticalSpace,

              // Financial information
              pw.Align(
                alignment: pw.Alignment.topLeft,
                child: pw.SizedBox(
                  width: 260,
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.start,
                    children: <pw.Widget>[
                      // Actual price
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.start,
                        mainAxisSize: pw.MainAxisSize.max,
                        children: <pw.Widget>[
                          pw.Expanded(
                            flex: 4,
                            child: pw.Text(
                              'السعر الفعلي: ',
                              style: financialTextStyle,
                            ),
                          ),
                          pw.Expanded(
                            flex: 2,
                            child: pw.Text(
                              invoiceData.appointment.actualPrice.toCurrency,
                              style: financialTextStyle,
                            ),
                          ),
                        ],
                      ),
                      smallVerticalSpace,

                      // Discount
                      if (invoiceData.appointment.discount < 0) ...<pw.Widget>[
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.start,
                          mainAxisSize: pw.MainAxisSize.max,
                          children: <pw.Widget>[
                            pw.Expanded(
                              flex: 4,
                              child: pw.Text(
                                'الخصم: ',
                                style: financialTextStyle,
                              ),
                            ),
                            pw.Expanded(
                              flex: 2,
                              child: pw.Text(
                                (invoiceData.appointment.discount * -1)
                                    .toCurrency,
                                style: financialTextStyle,
                              ),
                            ),
                          ],
                        ),
                        smallVerticalSpace,
                      ],

                      // Total cash and credit
                      if (invoiceData.appointment.paymentMethod ==
                          OrderFilterPaymentMethod
                              .cash_and_credit.name) ...<pw.Widget>[
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.start,
                          mainAxisSize: pw.MainAxisSize.max,
                          children: <pw.Widget>[
                            pw.Expanded(
                              flex: 4,
                              child: pw.Text(
                                'مجموع البطاقة: ',
                                style: financialTextStyle,
                              ),
                            ),
                            pw.Expanded(
                              flex: 2,
                              child: pw.Text(
                                invoiceData
                                    .appointment.totalPriceCredit.toCurrency,
                                style: financialTextStyle,
                              ),
                            ),
                          ],
                        ),
                        smallVerticalSpace,
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.start,
                          mainAxisSize: pw.MainAxisSize.max,
                          children: <pw.Widget>[
                            pw.Expanded(
                              flex: 4,
                              child: pw.Text(
                                'مجموع النقد: ',
                                style: financialTextStyle,
                              ),
                            ),
                            pw.Expanded(
                              flex: 2,
                              child: pw.Text(
                                invoiceData
                                    .appointment.totalPriceCash.toCurrency,
                                style: financialTextStyle,
                              ),
                            ),
                          ],
                        ),
                        smallVerticalSpace,
                      ],

                      // Tax
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.start,
                        mainAxisSize: pw.MainAxisSize.max,
                        children: <pw.Widget>[
                          pw.Expanded(
                            flex: 4,
                            child: pw.Text(
                              'الضريبة : (%${invoiceData.appointment.tax * 100})',
                              style: financialTextStyle,
                            ),
                          ),
                          pw.Expanded(
                            flex: 2,
                            child: pw.Text(
                              (invoiceData.appointment.totalPrice *
                                      invoiceData.appointment.tax)
                                  .toCurrency,
                              style: financialTextStyle,
                            ),
                          ),
                        ],
                      ),
                      smallVerticalSpace,

                      // Total price
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.start,
                        mainAxisSize: pw.MainAxisSize.max,
                        children: <pw.Widget>[
                          pw.Expanded(
                            flex: 4,
                            child: pw.Text(
                              'الإجمالي: ',
                              style: financialTextStyle,
                            ),
                          ),
                          pw.Expanded(
                            flex: 2,
                            child: pw.Text(
                              invoiceData.appointment.totalPrice.toCurrency,
                              style: financialTextStyle,
                            ),
                          ),
                        ],
                      ),
                      smallVerticalSpace,
                    ],
                  ),
                ),
              ),
              verticalSpace,
              horizontalLine.build(context),
              verticalSpace,

              // Name of appointment creator
              pw.Text(
                'أنشئ بواسطة: ${invoiceData.creatorName}',
                style: textStyle,
              ),
            ],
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
            onPressed: () async => DeviceHelper.saveDocumentToLocal(
              fileBytes: pdfByte,
              fileName: 'invoice_${invoiceData.appointment.appointmentId}',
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
            icon: const Icon(
              FontAwesomeIcons.download,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> createCustomInvoice({
    required BuildContext context,
    required Map<String, dynamic> template,
    required InvoiceData invoiceData,
  }) async {
    final pw.Font mainFont = pw.Font.ttf(
      await rootBundle.load(AppStrings.almaraiFontPath),
    );
    final pw.Font mainFontBold = pw.Font.ttf(
      await rootBundle.load(AppStrings.almaraiBoldFontPath),
    );
    final pw.Font mainFontExtraBold = pw.Font.ttf(
      await rootBundle.load(AppStrings.almaraiExtraBoldFontPath),
    );
    final pw.TextStyle textStyle = pw.TextStyle(
      fontFallback: <pw.Font>[
        mainFont,
        mainFontExtraBold,
        mainFontBold,
      ],
      font: mainFont,
      fontSize: 15,
    );

    // The list extracted from the template.
    final List<pw.Widget> pdfContent = <pw.Widget>[];

    // Header PDF widgets list
    (template['header'] as Map<String, dynamic>).forEach(
      (String key, value) {
        pdfContent.add(
          getWidget(
            type: key,
            data: value,
          ),
        );
      },
    );

    // Content PDF widgets list
    (template['content'] as Map<String, dynamic>).forEach(
      (String key, value) {
        pdfContent.add(
          getWidget(
            type: key,
            data: value,
          ),
        );
      },
    );

    // Footer PDF widgets list
    (template['footer'] as Map<String, dynamic>).forEach(
      (String key, value) {
        pdfContent.add(
          getWidget(
            type: key,
            data: value,
          ),
        );
      },
    );

    // Create a PDF document.
    final pw.Document pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageTheme: pw.PageTheme(
          theme: pw.ThemeData.withFont(
            base: mainFont,
            fontFallback: textStyle.fontFallback,
            bold: mainFontBold,
          ),
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          orientation: pw.PageOrientation.natural,
        ),
        build: (pw.Context context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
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
            onPressed: () async => DeviceHelper.saveDocumentToLocal(
              fileBytes: pdfByte,
              fileName: 'invoice_${invoiceData.appointment.appointmentId}',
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
            icon: const Icon(
              FontAwesomeIcons.download,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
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

  pw.Table _getServicesTable(Map<String, dynamic> config) {
    int servicesCounter = 1;

    final List<String> servicesHeader = config.containsKey('header_titles')
        ? <String>[
            config['header_titles']['service_price'] ?? 'السعر',
            config['header_titles']['service_name'] ?? 'الخدمة',
            config['header_titles']['service_counter'] ?? '#',
          ]
        : <String>[
            'السعر',
            'الخدمة',
            '#',
          ];
    final List<List<dynamic>> servicesRows = <List<dynamic>>[
      ...invoiceData.appointment.servicesPackage.map(
        (ServicesPackage servicePackage) => <dynamic>[
          servicePackage.price.toString(),
          servicePackage.nameAr,
          (servicesCounter++).toString(),
        ],
      ),
      ...invoiceData.appointment.services.map(
        (Service service) => <dynamic>[
          service.price.toString(),
          service.nameAr,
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
          _getValue(key: footerRow['service_price']) ??
              footerRow['service_price'],
        );
      } else {
        // Add empty cell, to avoid index out of range error.
        tableRows[tableRows.length - 1].insert(
          0,
          '',
        );
      }

      // Add services type to the footer row.
      if (footerRow.containsKey('service_name')) {
        tableRows[tableRows.length - 1].insert(
          1,
          _getValue(key: footerRow['service_name']) ??
              footerRow['service_name'],
        );
      } else {
        // Add empty cell, to avoid index out of range error.
        tableRows[tableRows.length - 1].insert(
          1,
          '',
        );
      }

      // Add services counter to the footer row.
      if (footerRow.containsKey('service_counter')) {
        tableRows[tableRows.length - 1].insert(
          2,
          _getValue(key: footerRow['service_counter']) ??
              footerRow['service_counter'],
        );
      } else {
        // Add empty cell, to avoid index out of range error.
        tableRows[tableRows.length - 1].insert(
          2,
          '',
        );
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
      headerAlignment: _getAlignment(
        alignment: config['header_alignment'],
      ),
      cellAlignment: _getAlignment(
        alignment: config['cell_alignment'],
      ),
      cellPadding: const pw.EdgeInsets.all(5),
      headerStyle: textStyle.copyWith(
        font: mainFontExtraBold,
        // fontBold: mainFontExtraBold,
        fontSize: config['header_font_size'],
        fontWeight: _getFontWeight(fontWeight: 'header_font_weight'),
        color: config.containsKey('header_text_color')
            ? PdfColor.fromHex(config['header_text_color'])
            : primaryColor,
      ),
      cellStyle: textStyle.copyWith(
        fontWeight: _getFontWeight(fontWeight: 'cell_text_size'),
        fontSize: config['cell_font_size'],
        color: config.containsKey('cell_text_color')
            ? PdfColor.fromHex(config['cell_text_color'])
            : null,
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
  }) {
    switch (type) {
      case 'text':
        return pw.Text(
          _getValue(
                key: data['value'],
              ) ??
              data['value'],
          style: textStyle.copyWith(
            fontSize: data['font_size'],
            color: data.containsKey('color')
                ? PdfColor.fromHex(data['color'])
                : null,
            fontWeight: _getFontWeight(fontWeight: 'font_weight'),
          ),
        );
      case 'services_table':
        return _getServicesTable(data);
      case 'horizontal_line':
        return pw.Container(
          color: data.containsKey('color')
              ? PdfColor.fromHex(data['color'])
              : null,
          height: data['height'] ?? 10,
          width: data['width'] ?? double.maxFinite,
        );
      case 'image':
        return salonImage == null
            ? pw.SizedBox()
            : pw.Image(
                salonImage!,
                height: data['height'],
                width: data['width'],
              );
      case 'column':
        return pw.Column(
          children: List<pw.Widget>.from(
            (data['children'] as List<dynamic>).map(
              (child) => getWidget(
                type: child.entries.first.key,
                data: child.entries.first.value,
              ),
            ),
          ),
        );
      case 'row':
        return pw.Row(
          mainAxisAlignment: data['main_axis_alignment'] == 'start'
              ? pw.MainAxisAlignment.start
              : data['main_axis_alignment'] == 'end'
                  ? pw.MainAxisAlignment.end
                  : data['main_axis_alignment'] == 'center'
                      ? pw.MainAxisAlignment.center
                      : pw.MainAxisAlignment.spaceBetween,
          children: List<pw.Widget>.from(
            (data['children'] as Map<String, dynamic>).entries.map(
                  (MapEntry<String, dynamic> child) => getWidget(
                    type: child.key,
                    data: child.value,
                  ),
                ),
          ),
        );
      case 'container':
        return pw.Container(
          child: getWidget(
            type: (data['child'] as Map<String, dynamic>).keys.first,
            data: (data['child'] as Map<String, dynamic>).values.first,
          ),
        );

      case 'padding':
        return pw.Padding(
          padding: pw.EdgeInsets.all(data['padding']),
          child: getWidget(
            type: (data['child'] as Map<String, dynamic>).keys.first,
            data: (data['child'] as Map<String, dynamic>).values.first,
          ),
        );
      case 'align':
        return pw.Align(
          alignment: pw.Alignment(data['alignmentX'], data['alignmentY']),
          child: getWidget(
            type: (data['child'] as Map<String, dynamic>).keys.first,
            data: (data['child'] as Map<String, dynamic>).values.first,
          ),
        );
      case 'sized_box':
        return pw.SizedBox(
          width: data['width'],
          height: data['height'],
          child: data.containsKey('child')
              ? getWidget(
                  type: (data['child'] as Map<String, dynamic>).keys.first,
                  data: (data['child'] as Map<String, dynamic>).values.first,
                )
              : null,
        );
      case 'expanded':
        return pw.Expanded(
          flex: data['flex'],
          child: getWidget(
            type: (data['child'] as Map<String, dynamic>).keys.first,
            data: (data['child'] as Map<String, dynamic>).values.first,
          ),
        );
      case 'center':
        return pw.Center(
          child: getWidget(
            type: (data['child'] as Map<String, dynamic>).keys.first,
            data: (data['child'] as Map<String, dynamic>).values.first,
          ),
        );
      default:
        // Check if the type key contains a number in the last.
        final RegExp regex = RegExp(r'\d+$');
        final bool containsNumberAtEnd = regex.hasMatch(type);

        if (containsNumberAtEnd) {
          // If is it contains a number at the end, then remove the number and check if the type is valid.
          final String result =
              type.replaceFirstMapped(RegExp(r'\d+$'), (Match match) => '');

          return getWidget(
            type: result,
            data: data,
          );
        } else {
          return pw.Container();
        }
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
  /// - creator_name: The name of the appointment creator.
  /// - appointment_id: The id of the appointment.
  /// - specialist_name: The name of the specialist.
  /// - finish_date: The date of the appointment.
  /// - finish_time: The time of the appointment.
  /// - finish_date_and_time: The date and time of the appointment.
  /// - actual_price: The final price of the appointment.
  /// - discount: The discount of the appointment.
  /// - total_price: The total price of the appointment.
  /// - total_price_cash: The total price of the appointment paid in cash.
  /// - total_price_credit: The total price of the appointment paid by credit card.
  /// - tax: The tax of the appointment.
  /// - tax_percentage: The tax percentage of the appointment.
  /// - payment_method: The payment method of the appointment.
  ///
  /// The function is used to retrieve the values of the invoice template. If the key is not found, it returns null.
  ///
  String? _getValue({
    required String key,
  }) {
    switch (key) {
      case 'salon_name':
        return invoiceData.salonName;
      case 'creator_name':
        return invoiceData.creatorName;
      case 'appointment_id':
        return invoiceData.appointment.appointmentId.toString();
      case 'specialist_name':
        return invoiceData.specialist.name;
      case 'finish_date':
        return DateTimeUtilities.formatDate(invoiceData.appointment.finishTime);
      case 'finish_time':
        return DateTimeUtilities.formatDateToTime(
          date: invoiceData.appointment.finishTime,
          onlyAr: true,
        );

      case 'finish_date_and_time':
        return DateTimeUtilities.formatDateWithTime(
          date: invoiceData.appointment.finishTime,
          onlyAr: true,
        );
      case 'actual_price':
        return invoiceData.appointment.actualPrice.toCurrency;
      case 'discount':
        return invoiceData.appointment.discount.toCurrency;
      case 'total_price':
        return invoiceData.appointment.totalPrice.toCurrency;
      case 'total_price_cash':
        return invoiceData.appointment.totalPriceCash.toCurrency;
      case 'total_price_credit':
        return invoiceData.appointment.totalPriceCredit.toCurrency;
      case 'tax':
        return invoiceData.appointment.tax.toCurrency;
      case 'tax_percentage':
        return (invoiceData.appointment.tax * 100).toString();
      case 'payment_method':
        return invoiceData.appointment.paymentMethod;
      default:
        return null;
    }
  }

  /// Returns [Alignment] based on the given [alignment] string.
  /// The [alignment] is the name of the alignment.
  ///
  pw.Alignment _getAlignment({
    required String? alignment,
  }) {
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
  pw.FontWeight _getFontWeight({
    required String? fontWeight,
  }) {
    switch (fontWeight) {
      case 'bold':
        return pw.FontWeight.bold;
      case 'normal':
        return pw.FontWeight.normal;
      default:
        return pw.FontWeight.normal;
    }
  }
}
