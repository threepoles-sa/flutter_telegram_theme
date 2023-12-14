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
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

final class InvoiceHelper {
  /// This function is used to build the content of the invoice and save it as a PDF file.
  /// It takes the [context] and the [invoiceData] as parameters.
  /// The [invoiceData] contains the information needed to build the invoice.
  ///
  static Future<void> buildPdfAppointmentContent(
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
}
