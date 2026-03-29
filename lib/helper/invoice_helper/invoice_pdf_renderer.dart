part of 'invoice_helper.dart';

/// Renders the legacy hardcoded A4 invoice PDF from a flat payload map.
///
/// Dispatches to [_buildDynamicTemplatePdfBytesFromPayload] when the payload
/// contains a `template_json` key (dynamic template path); otherwise renders
/// the built-in Arabic A4 layout that mirrors the blade template design.
Future<Uint8List> _buildReservationInvoicePdfBytes(
  Map<String, dynamic> payload,
) async {
  // Dispatch to the dynamic template renderer when a template is provided.
  if (payload.containsKey('template_json')) {
    return _buildDynamicTemplatePdfBytesFromPayload(payload);
  }

  // Type-safe helpers for reading payload
  Uint8List _toUint8List(Object? value, String key) {
    if (value is Uint8List) return value;
    if (value is List<int>) return Uint8List.fromList(value);
    if (value is ByteData) return value.buffer.asUint8List();
    throw ArgumentError('Expected $key to be Uint8List / List<int> / ByteData');
  }

  String _toString(Object? value, String key) {
    if (value == null) throw ArgumentError('Missing required key: $key');
    return value is String ? value : value.toString();
  }

  double _toDouble(Object? value, String key) {
    if (value is num) return value.toDouble();
    if (value is String) {
      final double? parsed = double.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw ArgumentError('Expected $key to be a number');
  }

  final Uint8List fontBytes = _toUint8List(payload['fontBytes'], 'fontBytes');
  final Uint8List fontBoldBytes = _toUint8List(
    payload['fontBoldBytes'],
    'fontBoldBytes',
  );
  final Uint8List fontExtraBoldBytes = _toUint8List(
    payload['fontExtraBoldBytes'],
    'fontExtraBoldBytes',
  );
  final Uint8List footerLogoBytes = _toUint8List(
    payload['footerLogoBytes'],
    'footerLogoBytes',
  );
  final Uint8List? salonImageBytes =
      payload.containsKey('salonImageBytes') &&
          payload['salonImageBytes'] != null
      ? _toUint8List(payload['salonImageBytes'], 'salonImageBytes')
      : null;
  final String? sarIconSvg = payload['sarIconSvg'] as String?;

  final pw.Font mainFont = pw.Font.ttf(ByteData.sublistView(fontBytes));
  final pw.Font mainFontBold = pw.Font.ttf(ByteData.sublistView(fontBoldBytes));
  final pw.Font mainFontExtraBold = pw.Font.ttf(
    ByteData.sublistView(fontExtraBoldBytes),
  );
  final pw.TextStyle baseTextStyle = pw.TextStyle(
    fontFallback: <pw.Font>[mainFont, mainFontExtraBold, mainFontBold],
    font: mainFont,
    fontSize: 6,
  );

  final String salonName = _toString(payload['salonName'], 'salonName');
  final String creatorName = _toString(payload['creatorName'], 'creatorName');
  final String currency = _toString(payload['currency'], 'currency');
  final String reservationId = _toString(
    payload['reservationId'],
    'reservationId',
  );
  final String reservationDate = _toString(
    payload['reservationDate'],
    'reservationDate',
  );
  final String reservationTime = _toString(
    payload['reservationTime'],
    'reservationTime',
  );
  final double subtotal = _toDouble(payload['subtotal'], 'subtotal');
  final double discount = _toDouble(payload['discount'], 'discount');
  final double tax = _toDouble(payload['tax'], 'tax');
  final double totalAmount = _toDouble(payload['totalAmount'], 'totalAmount');
  final double cashAmount = _toDouble(payload['cashAmount'], 'cashAmount');
  final double cardAmount = _toDouble(payload['cardAmount'], 'cardAmount');
  final double taxAmount = subtotal * tax;
  final double totalBeforeTax = subtotal - taxAmount;
  final double taxPercent = tax * 100;

  final List<Map<String, dynamic>> services =
      (payload['services'] as List<dynamic>)
          .map((dynamic item) => Map<String, dynamic>.from(item as Map))
          .toList();

  final pw.ImageProvider? salonImage = salonImageBytes == null
      ? null
      : pw.MemoryImage(salonImageBytes);

  // Colors matching blade template
  final PdfColor salonNameColor = PdfColor.fromHex('#064e3b');
  final PdfColor tableHeaderBg = PdfColor.fromHex('#d0e4e1');
  final PdfColor footerColor = PdfColor.fromHex('#59a096');
  final PdfColor textColor = PdfColor.fromInt(kBlackColor.toARGB32());
  final PdfColor mutedColor = PdfColor.fromHex('#6b7280');
  final PdfColor borderColor = PdfColor.fromHex('#e5e7eb');
  final PdfColor primaryColor = PdfColor.fromInt(kPrimaryColor.toARGB32());
  final pw.EdgeInsets cellPadding = const pw.EdgeInsets.symmetric(
    vertical: 12,
    horizontal: 8,
  );

  // Text styles
  final pw.TextStyle normalText = baseTextStyle.copyWith(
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

  pw.Widget buildMoneyText({
    required double amount,
    required String currency,
    PdfColor? color,
  }) => pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.end,
    children: <pw.Widget>[
      pw.Text(
        amount.toCurrency,
        style: baseTextStyle.copyWith(
          fontSize: 13,
          fontWeight: pw.FontWeight.bold,
          color: color ?? primaryColor,
        ),
      ),
      pw.SizedBox(width: 2),
      if (currency.toUpperCase() == 'SAR' && sarIconSvg != null)
        pw.Container(width: 18, height: 12, child: pw.SvgImage(svg: sarIconSvg))
      else
        pw.Text(
          currency,
          style: baseTextStyle.copyWith(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: color,
          ),
        ),
    ],
  );

  pw.Widget buildSummaryRow(
    String label,
    double amount, {
    required pw.TextStyle normalStyle,
    required pw.TextStyle boldStyle,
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
        buildMoneyText(
          amount: amount,
          currency: currency,
          color: normalStyle.color,
        ),
      ],
    ),
  );

  final pw.Document pdf = pw.Document();

  pdf.addPage(
    pw.MultiPage(
      pageTheme: pw.PageTheme(
        theme: pw.ThemeData.withFont(
          base: mainFont,
          fontFallback: baseTextStyle.fontFallback,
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
                            salonImage,
                            height: 100,
                            fit: pw.BoxFit.contain,
                          ),
                        if (salonImage != null) pw.SizedBox(height: 8),
                        pw.Text(
                          salonName,
                          style: boldText.copyWith(
                            fontSize: 20,
                            color: salonNameColor,
                          ),
                          textAlign: pw.TextAlign.center,
                        ),
                        if (salonName.isNotEmpty) pw.SizedBox(height: 4),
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
                            'فاتورة رقم $reservationId',
                            style: headerText,
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            '$reservationDate $reservationTime',
                            style: mutedText,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 18),

              // Items table header
              pw.Container(
                decoration: pw.BoxDecoration(
                  color: tableHeaderBg,
                  border: pw.Border.all(color: borderColor),
                ),
                child: pw.Padding(
                  padding: cellPadding,
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: <pw.Widget>[
                      pw.Expanded(
                        flex: 3,
                        child: pw.Text('الخدمة', style: boldText),
                      ),
                      pw.SizedBox(width: 16),
                      pw.Expanded(
                        flex: 1,
                        child: pw.Text(
                          'السعر',
                          style: boldText,
                          textAlign: pw.TextAlign.left,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Service rows (individual widgets that can break across pages)
              ...services.map(
                (Map<String, dynamic> item) => pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border(
                      left: pw.BorderSide(color: borderColor),
                      right: pw.BorderSide(color: borderColor),
                      bottom: pw.BorderSide(color: borderColor),
                    ),
                  ),
                  child: pw.Padding(
                    padding: cellPadding,
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: <pw.Widget>[
                        pw.Expanded(
                          flex: 3,
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: <pw.Widget>[
                              pw.Text(
                                item['name'] as String,
                                style: boldText.copyWith(fontSize: 12),
                              ),
                              if ((item['discount'] as num).toDouble() >
                                  0) ...<pw.Widget>[
                                pw.SizedBox(height: 4),
                                pw.Row(
                                  children: <pw.Widget>[
                                    pw.Text(
                                      'الخصم: ',
                                      style: mutedText.copyWith(fontSize: 11),
                                    ),
                                    buildMoneyText(
                                      amount: (item['discount'] as num)
                                          .toDouble(),
                                      currency: currency,
                                      color: mutedColor,
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        pw.SizedBox(width: 16),
                        pw.Expanded(
                          flex: 1,
                          child: pw.Align(
                            alignment: pw.Alignment.centerLeft,
                            child: buildMoneyText(
                              amount: (item['price'] as num).toDouble(),
                              currency: currency,
                              color: textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              pw.SizedBox(height: 24),

              pw.SizedBox(height: 24),

              // Summary section - compact and right-aligned
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Container(
                  width: 300,
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: borderColor),
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Column(
                    children: <pw.Widget>[
                      buildSummaryRow(
                        'المجموع',
                        subtotal,
                        normalStyle: normalText,
                        boldStyle: boldText,
                        padding: const pw.EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                      ),
                      if (discount > 0)
                        buildSummaryRow(
                          'الخصم',
                          discount,
                          normalStyle: normalText.copyWith(color: mutedColor),
                          boldStyle: boldText.copyWith(color: mutedColor),
                          padding: const pw.EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 12,
                          ),
                        ),
                      buildSummaryRow(
                        'الإجمالي قبل الضريبة',
                        totalBeforeTax,
                        normalStyle: normalText,
                        boldStyle: boldText,
                        padding: const pw.EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                      ),
                      if (taxAmount > 0)
                        buildSummaryRow(
                          'الضريبة (${taxPercent.toStringAsFixed(0)}%)',
                          taxAmount,
                          normalStyle: normalText,
                          boldStyle: boldText,
                          padding: const pw.EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 12,
                          ),
                        ),

                      // Cash
                      if (cashAmount > 0)
                        buildSummaryRow(
                          'نقدي',
                          cashAmount,
                          normalStyle: normalText,
                          boldStyle: boldText,
                          padding: const pw.EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 12,
                          ),
                        ),

                      // Card
                      if (cardAmount > 0)
                        buildSummaryRow(
                          'بطاقة ائتمان',
                          cardAmount,
                          normalStyle: normalText,
                          boldStyle: boldText,
                          padding: const pw.EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 12,
                          ),
                        ),

                      pw.Container(
                        decoration: pw.BoxDecoration(
                          color: tableHeaderBg,
                          border: pw.Border(
                            top: pw.BorderSide(color: borderColor, width: 1.5),
                          ),
                        ),
                        padding: const pw.EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 12,
                        ),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: <pw.Widget>[
                            pw.Text(
                              'الإجمالي',
                              style: boldText.copyWith(fontSize: 14),
                            ),
                            buildMoneyText(
                              amount: totalAmount,
                              currency: currency,
                              color: textColor,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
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
                      pw.Text('الأخصائي: $creatorName', style: normalText),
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
                    style: boldText.copyWith(fontSize: 16, color: footerColor),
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
                    pw.MemoryImage(footerLogoBytes),
                    height: 64,
                    fit: pw.BoxFit.contain,
                  ),
                ],
              ),
            )
          : pw.SizedBox(),
    ),
  );

  return pdf.save();
}
