/*
* This file contains the code for generating a PDF invoice for an appointment.
* It includes functions for building the content of the invoice and saving the PDF file.
* The invoice includes information such as salon name, appointment number, specialist name, appointment date and time, services provided, financial information (actual price, discount, total cash and credit, tax, total price), and the name of the appointment creator.
* The generated PDF file can be previewed and downloaded.
*/
import 'dart:io' as io;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:path_provider/path_provider.dart';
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
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class InvoiceHelper {
  final pw.ImageProvider salonImage;

  InvoiceHelper._(this.salonImage);

  static Future<InvoiceHelper> init({required ImageProvider salonImage}) async {
    final pw.ImageProvider imageProvider =
        await flutterImageProvider(salonImage);

    return InvoiceHelper._(imageProvider);
  }

  /// This function is used to build the content of the invoice and save it as a PDF file.
  /// It takes the [context] and the [invoiceData] as parameters.
  /// The [invoiceData] contains the information needed to build the invoice.
  ///
  Future<void> buildPdfAppointmentContent(
    BuildContext context, {
    required InvoiceData invoiceData,
  }) async {
    /*
    * Firstly create the body of invoice page
    * */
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
    * Secondly build pdf invoice file
    * */
    final pw.Document pdf = pw.Document();
    final PdfColor primaryColor = PdfColor.fromInt(kPrimaryColor.value);
    final pw.SizedBox verticalSpace = pw.SizedBox(height: 40);
    final pw.SizedBox smallVerticalSpace = pw.SizedBox(height: 10);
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
            onPressed: () async {
              final List<io.Directory>? directory =
                  await getExternalStorageDirectories(
                type: StorageDirectory.documents,
              );
              final String filePath =
                  '${directory?.first.path}/invoice_${invoiceData.appointment.appointmentId}.pdf';

              final io.File file = io.File(filePath);
              await file
                  .writeAsBytes(
                    pdfByte,
                    flush: true,
                    mode: io.FileMode.writeOnly,
                  )
                  .then(
                    (io.File value) => CustomSnackBar.successful(
                      context,
                      message: LocaleKeys.file_saved_successfully.tr(),
                    ),
                  );
            },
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
    final PdfColor primaryColor = PdfColor.fromInt(kPrimaryColor.value);
    final pw.SizedBox verticalSpace = pw.SizedBox(height: 40);
    final pw.SizedBox smallVerticalSpace = pw.SizedBox(height: 10);
    final pw.Container horizontalLine = pw.Container(
      color: PdfColor.fromInt(kPrimaryColorBrighter.value),
      height: 10,
      width: double.maxFinite,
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

    // Header PDF widgets list
    final List<pw.Widget> headerWidgets = <pw.Widget>[];
    (template['header'] as Map<String, dynamic>).forEach(
      (String key, value) {
        logger.i(key);
        headerWidgets.add(
          getWidget(type: key, data: value, invoiceData: invoiceData),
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
            children: <pw.Widget>[...headerWidgets],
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
            onPressed: () async {
              final List<io.Directory>? directory =
                  await getExternalStorageDirectories(
                type: StorageDirectory.documents,
              );
              final String filePath =
                  '${directory?.first.path}/invoice_${invoiceData.appointment.appointmentId}.pdf';

              final io.File file = io.File(filePath);
              await file
                  .writeAsBytes(
                    pdfByte,
                    flush: true,
                    mode: io.FileMode.writeOnly,
                  )
                  .then(
                    (io.File value) => CustomSnackBar.successful(
                      context,
                      message: LocaleKeys.file_saved_successfully.tr(),
                    ),
                  );
            },
            icon: const Icon(
              FontAwesomeIcons.download,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget getWidget({
    required String type,
    required Map<String, dynamic> data,
    required InvoiceData invoiceData,
  }) {
    switch (type) {
      case 'text':
        return pw.Text(
          getValue(key: data['value'], invoiceData: invoiceData) ??
              data['value'],
        );
      case 'image':
        return pw.Image(
          salonImage,
        );
      case 'column':
        return pw.Column(
          children: List<pw.Widget>.from(
            (data['children'] as List<dynamic>).map(
              (child) => getWidget(
                type: child.entries.first.key,
                data: child.entries.first.value,
                invoiceData: invoiceData,
              ),
            ),
          ),
        );
      case 'row':
        return pw.Row(
          children: List<pw.Widget>.from(
            (data['children'] as List<dynamic>).map(
              (child) => getWidget(
                type: child.entries.first.key,
                data: child.entries.first.value,
                invoiceData: invoiceData,
              ),
            ),
          ),
        );
      case 'container':
        return pw.Container(
          child: getWidget(
            type: 'text',
            data: data['child'],
            invoiceData: invoiceData,
          ),
        );
      case 'stack':
        return pw.Stack(
          children: List<pw.Widget>.from(
            (data['children'] as List<dynamic>).map(
              (child) => getWidget(
                type: 'text',
                data: child,
                invoiceData: invoiceData,
              ),
            ),
          ),
        );
      case 'table':
        return pw.Table(
          children: List<pw.TableRow>.from(
            data['children'].map(
              (child) => pw.TableRow(
                children: List<pw.Widget>.from(
                  child['children'].map(
                    (child) => getWidget(
                      type: 'text',
                      data: child,
                      invoiceData: invoiceData,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      case 'directionality':
        return pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: getWidget(
            type: 'text',
            data: data['child'],
            invoiceData: invoiceData,
          ),
        );
      case 'padding':
        return pw.Padding(
          padding: pw.EdgeInsets.all(data['padding']),
          child: getWidget(
            type: 'text',
            data: data['child'],
            invoiceData: invoiceData,
          ),
        );
      case 'align':
        return pw.Align(
          alignment: pw.Alignment(data['alignmentX'], data['alignmentY']),
          child: getWidget(
            type: 'text',
            data: data['child'],
            invoiceData: invoiceData,
          ),
        );
      case 'sizedBox':
        return pw.SizedBox(
          width: data['width'],
          height: data['height'],
          child: getWidget(
            type: 'text',
            data: data['child'],
            invoiceData: invoiceData,
          ),
        );
      case 'expanded':
        return pw.Expanded(
          flex: data['flex'],
          child: getWidget(
            type: 'text',
            data: data['child'],
            invoiceData: invoiceData,
          ),
        );
      case 'fittedBox':
        return pw.FittedBox(
          child: getWidget(
            type: 'text',
            data: data['child'],
            invoiceData: invoiceData,
          ),
        );
      case 'center':
        return pw.Center(
          child: getWidget(
            type: 'text',
            data: data['child'],
            invoiceData: invoiceData,
          ),
        );
      case 'listView':
        return pw.ListView(
          children: List<pw.Widget>.from(
            data['children'].map(
              (child) => getWidget(
                type: 'text',
                data: child,
                invoiceData: invoiceData,
              ),
            ),
          ),
        );
      // case 'tableRow':
//   return pw.TableRow(
//     children: List<pw.Widget>.from(
//       data['children'].map(
//             (child) =>  getWidget(type: 'text',data: child, invoiceData: invoiceData),
//       ),
//     ),
//   );
// case 'tableCell':
//   return pw.Container(
//     child: getWidget(type: 'text',data: data['child'], invoiceData: invoiceData),
//   );
// case 'page':
//   return pw.Page(
//     build: (pw.Context context) =>
//         pw.Center(
//           child: pw.Container(
//             child: getWidget(type: 'text',data: data['child'], invoiceData: invoiceData),
//           ),
//         ),
//   );
// case 'pageTheme':
//   return pw.PageTheme(
//     theme: pw.ThemeData(
//       defaultTextStyle: pw.TextStyle(
//         fontSize: 20,
//         font: pw.Font.ttf(
//           io.File(AppStrings.almaraiFontPath).readAsBytesSync(),
//         ),
//         fontBold: pw.Font.ttf(
//           io.File(AppStrings.almaraiBoldFontPath).readAsBytesSync(),
//         ),
//         fontItalic: pw.Font.ttf(
//           io.File(AppStrings.almaraiFontPath).readAsBytesSync(),
//         ),
//         fontBoldItalic: pw.Font.ttf(
//           io.File(AppStrings.almaraiBoldFontPath).readAsBytesSync(),
//         ),
//       ),
//     ),
//     child: getWidget(type: 'text',data: data['child'], invoiceData: invoiceData),
//   );
// case 'pageBreak':
//   return pw.PageBreak();
// case 'pageBreakBefore':
//   return pw.PageBreak.before;
// case 'pageBreakAfter':
//   return pw.PageBreak.after;
// case 'pageBreakBeforeAndAfter':
//   return pw.PageBreak.beforeAndAfter;
// case 'pageBreakReset':
//   return pw.PageBreak.reset;
// case 'pageBreakAvoid':
//   return pw.PageBreak.avoid;
// case 'pageBreakAlways':
//
      default:
        return pw.Container();
    }

// Function to generate a PDF from a Flutter widget
// Future<void> generatePDF() async {
//   final pdf = pw.Document();
//
//   // Your Flutter widget goes here
//   final widget = ElevatedButton(
//       onPressed: () {},
//       child: const Text('hello')); // Replace with your widget
//
//   // Create a PDF page
//   pdf.addPage(
//     pw.Page(
//       build: (pw.Context context) => pw.Center(
//         child: pw.Container(
//           child: // Convert your widget to a PDF-compatible representation
//               // using flutterPdfWidget package or custom logic
//               // For simple cases, you can use pw.Widget.fromKey to convert
//               // the widget to PDF
//               pw.Widget.draw(
//             widget,
//             context: context,
//           ),
//         ),
//       ),
//     ),
//   );
//
//   // Save the PDF to a file
//   final output = await getTemporaryDirectory();
//   final file = File('${output.path}/example.pdf');
//   await file.writeAsBytes(await pdf.save());
//   print('PDF generated at: ${file.path}');
// }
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
  /// - logo_url: The url of the salon logo.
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
  static String? getValue({
    required String key,
    required InvoiceData invoiceData,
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
      // case 'finish_date_and_time':
      //   return DateTimeUtilities.formatDateToTime(
      //     date: invoiceData.appointment.finishTime,
      //     onlyAr: true,
      //   );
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
}
