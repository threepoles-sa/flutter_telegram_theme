part of 'invoice_helper.dart';

/// Fallback dynamic template renderer that loads fonts from asset bundle.
/// Used on web and as a fallback when the FlutterIsolate path fails.
Future<Uint8List> _buildDynamicTemplatePdfBytes({
  required InvoiceData invoiceData,
  required InvoiceTemplate template,
  Uint8List? salonImageBytes,
  Uint8List? footerLogoBytes,
}) async {
  final pw.Font mainFont = pw.Font.ttf(
    await rootBundle.load(AppStrings.dinNextRegularFontPath),
  );
  final pw.Font mainFontBold = pw.Font.ttf(
    await rootBundle.load(AppStrings.dinNextBoldFontPath),
  );
  final pw.Font mainFontExtraBold = pw.Font.ttf(
    await rootBundle.load(AppStrings.dinNextBoldFontPath),
  );

  String? sarSvg;
  try {
    sarSvg = await rootBundle.loadString(AppStrings.sarIcon);
  } catch (_) {
    sarSvg = null;
  }

  final _DynamicInvoiceTemplateRenderer renderer =
      _DynamicInvoiceTemplateRenderer(
        invoiceData: invoiceData,
        template: template,
        salonImage: salonImageBytes == null
            ? null
            : pw.MemoryImage(salonImageBytes),
        footerLogo: footerLogoBytes == null
            ? null
            : pw.MemoryImage(footerLogoBytes),
        sarIconSvg: sarSvg,
        mainFont: mainFont,
        mainFontBold: mainFontBold,
        mainFontExtraBold: mainFontExtraBold,
      );

  return renderer.build();
}

/// Renders a PDF from an [InvoiceTemplate] definition and [InvoiceData].
///
/// This renderer is used both on the main thread (web / fallback) and inside
/// a [FlutterIsolate] (non-web). All data and assets must therefore be passed
/// in as plain in-memory objects — no [rootBundle] calls are made here.
class _DynamicInvoiceTemplateRenderer {
  const _DynamicInvoiceTemplateRenderer({
    required this.invoiceData,
    required this.template,
    required this.mainFont,
    required this.mainFontBold,
    required this.mainFontExtraBold,
    this.salonImage,
    this.footerLogo,
    this.sarIconSvg,
  });

  final InvoiceData invoiceData;
  final InvoiceTemplate template;
  final pw.Font mainFont;
  final pw.Font mainFontBold;
  final pw.Font mainFontExtraBold;
  final pw.ImageProvider? salonImage;
  final pw.ImageProvider? footerLogo;
  final String? sarIconSvg;

  pw.TextStyle get textStyle => pw.TextStyle(
    fontFallback: <pw.Font>[mainFont, mainFontExtraBold, mainFontBold],
    font: mainFont,
    fontSize: 13,
  );

  String get language => template.settings.language;

  PdfColor get primaryColor =>
      PdfColor.fromInt(template.settings.primaryColor.toARGB32());

  PdfColor get salonNameColor => PdfColor.fromHex('#064e3b');

  PdfColor get tableHeaderBg => PdfColor.fromHex('#d0e4e1');

  PdfColor get footerColor => PdfColor.fromHex('#59a096');

  PdfColor get textColor => PdfColor.fromInt(kBlackColor.toARGB32());

  PdfColor get mutedColor => PdfColor.fromHex('#6b7280');

  PdfColor get borderColor => PdfColor.fromHex('#e5e7eb');

  pw.EdgeInsets get cellPadding =>
      const pw.EdgeInsets.symmetric(vertical: 12, horizontal: 8);

  double get subtotal => (invoiceData.reservation.totalPrice ?? 0).toDouble();

  double get discount => invoiceData.reservation.discount.toDouble();

  double get taxRate => invoiceData.reservation.tax.toDouble();

  double get taxAmount => subtotal * taxRate;

  double get totalBeforeTax => subtotal - taxAmount;

  double get totalAmount =>
      (invoiceData.reservation.totalPrice ?? 0).toDouble();

  double get cashAmount => invoiceData.reservation.totalPriceCash.toDouble();

  double get cardAmount => invoiceData.reservation.totalPriceCredit.toDouble();

  double get taxPercent => taxRate * 100;

  pw.TextStyle get normalText =>
      textStyle.copyWith(fontSize: 13, color: textColor);

  pw.TextStyle get boldText => normalText.copyWith(
    font: mainFontBold,
    fontWeight: pw.FontWeight.bold,
    color: textColor,
  );

  pw.TextStyle get mutedText =>
      normalText.copyWith(color: mutedColor, fontSize: 12);

  pw.TextStyle get headerText => boldText.copyWith(fontSize: 22);

  Future<Uint8List> build() async {
    final pw.Document pdf = pw.Document();
    final List<pw.Widget> bodyContent = <pw.Widget>[
      ..._buildSection(template.header),
      ..._buildSection(template.content),
    ];

    final pw.PageTheme pageTheme = pw.PageTheme(
      theme: pw.ThemeData.withFont(
        base: mainFont,
        fontFallback: textStyle.fontFallback,
        bold: mainFontBold,
      ),
      pageFormat: template.settings.pageFormat.pdfPageFormat,
      textDirection: language == 'ar'
          ? pw.TextDirection.rtl
          : pw.TextDirection.ltr,
      orientation: template.settings.pageFormat == InvoiceTemplatePageFormat.a4
          ? pw.PageOrientation.portrait
          : pw.PageOrientation.natural,
      margin: pw.EdgeInsets.all(
        template.settings.pageFormat == InvoiceTemplatePageFormat.a4 ? 30 : 20,
      ),
    );

    if (template.settings.pageFormat == InvoiceTemplatePageFormat.a4) {
      pdf.addPage(
        pw.MultiPage(
          pageTheme: pageTheme,
          build: (pw.Context context) => bodyContent,
          footer: (pw.Context context) {
            if (template.footer.isEmpty ||
                context.pageNumber != context.pagesCount) {
              return pw.SizedBox();
            }

            return pw.Center(
              child: pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: _buildSection(template.footer),
              ),
            );
          },
        ),
      );
    } else {
      final List<pw.Widget> fullContent = <pw.Widget>[
        ...bodyContent,
        ..._buildSection(template.footer),
      ];

      pdf.addPage(
        pw.Page(
          pageTheme: pageTheme,
          build: (pw.Context context) => pw.Directionality(
            textDirection: language == 'ar'
                ? pw.TextDirection.rtl
                : pw.TextDirection.ltr,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              mainAxisSize: pw.MainAxisSize.min,
              children: fullContent,
            ),
          ),
        ),
      );
    }

    return pdf.save();
  }

  List<pw.Widget> _buildSection(List<InvoiceTemplateNode> nodes) =>
      nodes.map(_buildWidget).toList(growable: false);

  pw.Widget _buildWidget(InvoiceTemplateNode node) {
    final Map<String, dynamic> data = node.data;

    switch (node.type) {
      case 'reservation_header':
        return _buildReservationHeader(data);
      case 'text':
        return pw.Text(
          _translate(data['value'] as String? ?? ''),
          style: (data['font_weight'] == 'bold' ? boldText : normalText)
              .copyWith(
                fontSize: _asDouble(data['font_size']) ?? 13,
                color: _pdfColor(data['color']),
              ),
          textAlign: _getTextAlign(data['text_align'] as String?),
        );
      case 'text_value':
        return pw.Text(
          _resolveTextValue(data['value']),
          style: (data['font_weight'] == 'bold' ? boldText : normalText)
              .copyWith(
                fontSize: _asDouble(data['font_size']) ?? 13,
                color: _pdfColor(data['color']),
              ),
          textAlign: _getTextAlign(data['text_align'] as String?),
        );
      case 'reservation_items_section':
        return _buildReservationItemsSection(data);
      case 'services_table':
        return _buildServicesTable(data);
      case 'image':
        final String source = (data['source'] as String? ?? 'salon_logo')
            .trim();
        final pw.ImageProvider? imageProvider = switch (source) {
          'footer_logo' => footerLogo,
          'template_logo' => salonImage,
          _ => salonImage,
        };

        return imageProvider == null
            ? pw.SizedBox()
            : pw.Image(
                imageProvider,
                height: _asDouble(data['height']) ?? 100,
                width: _asDouble(data['width']),
                fit: pw.BoxFit.contain,
              );
      case 'column':
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: node.children.map(_buildWidget).toList(growable: false),
        );
      case 'row':
        return pw.Row(
          mainAxisAlignment: _getMainAxisAlignment(
            data['main_axis_alignment'] as String?,
          ),
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: node.children.map(_buildWidget).toList(growable: false),
        );
      case 'container':
        return pw.Container(
          width: _asDouble(data['width']),
          height: _asDouble(data['height']),
          alignment: data['alignment'] == null
              ? null
              : _getAlignment(data['alignment'] as String?),
          padding: _edgeInsets(data['padding']),
          color: _pdfColor(data['color']),
          child: node.child == null ? null : _buildWidget(node.child!),
        );
      case 'padding':
        return pw.Padding(
          padding: _edgeInsets(data['padding']) ?? pw.EdgeInsets.zero,
          child: node.child == null ? pw.SizedBox() : _buildWidget(node.child!),
        );
      case 'align':
        return pw.Align(
          alignment: _getAlignment(data['alignment'] as String?),
          child: node.child == null ? pw.SizedBox() : _buildWidget(node.child!),
        );
      case 'sized_box':
        return pw.SizedBox(
          width: _asDouble(data['width']) ?? 0,
          height: _asDouble(data['height']) ?? 0,
          child: node.child == null ? null : _buildWidget(node.child!),
        );
      case 'expanded':
        return pw.Expanded(
          flex: _asInt(data['flex']) ?? 1,
          child: node.child == null ? pw.SizedBox() : _buildWidget(node.child!),
        );
      case 'center':
        return pw.Center(
          child: node.child == null ? pw.SizedBox() : _buildWidget(node.child!),
        );
      case 'vertical_space':
        return pw.SizedBox(height: _asDouble(data['height']) ?? 18);
      case 'horizontal_space':
        return pw.SizedBox(width: _asDouble(data['width']) ?? 18);
      case 'horizontal_line':
        return pw.Container(
          color: _pdfColor(data['color']) ?? primaryColor,
          height: _asDouble(data['height']) ?? 1,
          width: double.maxFinite,
        );
      case 'financial_row':
        final PdfColor valueFontColor =
            _pdfColor(data['value_font_color']) ?? primaryColor;
        return pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.start,
          mainAxisSize: pw.MainAxisSize.max,
          children: <pw.Widget>[
            pw.Expanded(
              flex: 4,
              child: pw.Text(
                _translate(data['label'] as String? ?? ''),
                style: textStyle.copyWith(
                  fontSize: _asDouble(data['font_size']) ?? 13,
                  color: _pdfColor(data['label_font_color']),
                  fontWeight: _getFontWeight(
                    data['label_font_weight'] as String?,
                  ),
                ),
              ),
            ),
            pw.Expanded(
              flex: 2,
              child: _buildMoneyText(
                amount: _resolveAmountValue(data['amount']),
                currency: _resolveTextValue(data['currency'] ?? 'currency'),
                color: valueFontColor,
              ),
            ),
          ],
        );
      case 'reservation_summary_section':
        return _buildReservationSummarySection(data);
      case 'reservation_meta_section':
        return _buildReservationMetaSection(data);
      case 'spacer':
        return pw.Spacer();
      default:
        return pw.Container();
    }
  }

  pw.Widget _buildReservationHeader(Map<String, dynamic> data) => pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    crossAxisAlignment: pw.CrossAxisAlignment.center,
    children: <pw.Widget>[
      pw.Spacer(),
      pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: <pw.Widget>[
            if (salonImage != null)
              pw.Image(
                salonImage!,
                height: _asDouble(data['logo_height']) ?? 100,
                width: _asDouble(data['logo_width']),
                fit: pw.BoxFit.contain,
              ),
            if (salonImage != null)
              pw.SizedBox(height: _asDouble(data['logo_spacing']) ?? 8),
            pw.Text(
              invoiceData.salonName,
              style: boldText.copyWith(
                fontSize: _asDouble(data['salon_name_font_size']) ?? 20,
                color: _pdfColor(data['salon_name_color']) ?? salonNameColor,
              ),
              textAlign: pw.TextAlign.center,
            ),
            if (invoiceData.salonName.isNotEmpty)
              pw.SizedBox(height: _asDouble(data['salon_name_spacing']) ?? 4),
          ],
        ),
      ),
      pw.Expanded(
        child: pw.Align(
          alignment: pw.AlignmentDirectional.centerEnd,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Text(
                '${_translate('invoice_number')} ${invoiceData.reservation.id}',
                style: headerText.copyWith(
                  fontSize: _asDouble(data['title_font_size']) ?? 22,
                  color: _pdfColor(data['title_color']) ?? textColor,
                ),
              ),
              pw.SizedBox(height: _asDouble(data['title_spacing']) ?? 4),
              pw.Text(
                '${invoiceData.reservation.startTime.formatDate()} ${invoiceData.reservation.startTime.formatTime()}',
                style: mutedText.copyWith(
                  fontSize: _asDouble(data['subtitle_font_size']) ?? 12,
                  color: _pdfColor(data['subtitle_color']) ?? mutedColor,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  pw.Widget _buildReservationItemsSection(Map<String, dynamic> data) {
    final List<Map<String, dynamic>> lineItems = <Map<String, dynamic>>[
      ...invoiceData.servicesPackages.map(
        (ServicesPackage servicePackage) => <String, dynamic>{
          'name': servicePackage.name,
          'price': servicePackage.price,
          'discount': 0.0,
        },
      ),
      ...invoiceData.services.map(
        (Service service) => <String, dynamic>{
          'name': service.name,
          'price': service.price,
          'discount': 0.0,
        },
      ),
    ];

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: <pw.Widget>[
        pw.Container(
          decoration: pw.BoxDecoration(
            color: _pdfColor(data['header_background_color']) ?? tableHeaderBg,
            border: pw.Border.all(
              color: _pdfColor(data['border_color']) ?? borderColor,
            ),
          ),
          child: pw.Padding(
            padding: cellPadding,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: <pw.Widget>[
                pw.Expanded(
                  flex: 3,
                  child: pw.Text(
                    _resolveTextValue(
                      data['service_name_label'] ?? 'service_name',
                    ),
                    style: boldText.copyWith(
                      fontSize: _asDouble(data['header_font_size']) ?? 13,
                    ),
                  ),
                ),
                pw.SizedBox(width: _asDouble(data['column_spacing']) ?? 16),
                pw.Expanded(
                  flex: 1,
                  child: pw.Text(
                    _resolveTextValue(
                      data['service_price_label'] ?? 'service_price',
                    ),
                    style: boldText.copyWith(
                      fontSize: _asDouble(data['header_font_size']) ?? 13,
                    ),
                    textAlign: pw.TextAlign.left,
                  ),
                ),
              ],
            ),
          ),
        ),
        ...lineItems.map(
          (Map<String, dynamic> item) => pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border(
                left: pw.BorderSide(
                  color: _pdfColor(data['border_color']) ?? borderColor,
                  width: _asDouble(data['row_border_width']) ?? 1.0,
                ),
                right: pw.BorderSide(
                  color: _pdfColor(data['border_color']) ?? borderColor,
                  width: _asDouble(data['row_border_width']) ?? 1.0,
                ),
                bottom: pw.BorderSide(
                  color: _pdfColor(data['border_color']) ?? borderColor,
                  width: _asDouble(data['row_border_width']) ?? 1.0,
                ),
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
                          style: boldText.copyWith(
                            fontSize: _asDouble(data['row_font_size']) ?? 12,
                          ),
                        ),
                        if (((item['discount'] as num?) ?? 0).toDouble() >
                            0) ...<pw.Widget>[
                          pw.SizedBox(height: 4),
                          pw.Row(
                            children: <pw.Widget>[
                              pw.Text(
                                '${_resolveTextValue(data['discount_label'] ?? 'discount')}: ',
                                style: mutedText.copyWith(fontSize: 11),
                              ),
                              _buildMoneyText(
                                amount: ((item['discount'] as num?) ?? 0)
                                    .toDouble(),
                                currency: invoiceData.currency,
                                color: mutedColor,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  pw.SizedBox(width: _asDouble(data['column_spacing']) ?? 16),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Align(
                      alignment: pw.Alignment.centerLeft,
                      child: _buildMoneyText(
                        amount: ((item['price'] as num?) ?? 0).toDouble(),
                        currency: invoiceData.currency,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildReservationSummarySection(
    Map<String, dynamic> data,
  ) => pw.Align(
    alignment: pw.Alignment.centerRight,
    child: pw.Container(
      width: _asDouble(data['width']) ?? 300,
      decoration: pw.BoxDecoration(
        border: pw.Border.all(
          color: _pdfColor(data['border_color']) ?? borderColor,
        ),
        borderRadius: pw.BorderRadius.circular(
          _asDouble(data['border_radius']) ?? 4,
        ),
      ),
      child: pw.Column(
        children: <pw.Widget>[
          _buildInvoiceSummaryRow(
            _resolveTextValue(data['subtotal_label'] ?? 'المجموع'),
            subtotal,
          ),
          if (discount > 0)
            _buildInvoiceSummaryRow(
              _resolveTextValue(data['discount_label'] ?? 'discount'),
              discount,
              labelColor: _pdfColor(data['discount_label_color']) ?? mutedColor,
              valueColor: _pdfColor(data['discount_value_color']) ?? mutedColor,
            ),
          _buildInvoiceSummaryRow(
            _resolveTextValue(
              data['total_before_tax_label'] ?? 'الإجمالي قبل الضريبة',
            ),
            totalBeforeTax,
          ),
          if (taxAmount > 0)
            _buildInvoiceSummaryRow(
              '${_resolveTextValue(data['tax_label'] ?? 'الضريبة')} (${taxPercent.toStringAsFixed(0)}%)',
              taxAmount,
            ),
          if (cashAmount > 0)
            _buildInvoiceSummaryRow(
              _resolveTextValue(data['cash_label'] ?? 'cash'),
              cashAmount,
            ),
          if (cardAmount > 0)
            _buildInvoiceSummaryRow(
              _resolveTextValue(data['card_label'] ?? 'credit_card'),
              cardAmount,
            ),
          pw.Container(
            decoration: pw.BoxDecoration(
              color: _pdfColor(data['total_background_color']) ?? tableHeaderBg,
              border: pw.Border(
                top: pw.BorderSide(
                  color: _pdfColor(data['border_color']) ?? borderColor,
                  width: 1.5,
                ),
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
                  _resolveTextValue(data['total_label'] ?? 'total_price'),
                  style: boldText.copyWith(
                    fontSize: _asDouble(data['total_font_size']) ?? 14,
                  ),
                ),
                _buildMoneyText(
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
  );

  pw.Widget _buildInvoiceSummaryRow(
    String label,
    double amount, {
    PdfColor? labelColor,
    PdfColor? valueColor,
  }) => pw.Container(
    padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 12),
    decoration: pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: borderColor)),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: <pw.Widget>[
        pw.Text(
          label,
          style: normalText.copyWith(color: labelColor ?? textColor),
        ),
        _buildMoneyText(
          amount: amount,
          currency: invoiceData.currency,
          color: valueColor ?? labelColor ?? textColor,
        ),
      ],
    ),
  );

  pw.Widget _buildReservationMetaSection(Map<String, dynamic> data) => pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: <pw.Widget>[
      pw.Spacer(),
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: <pw.Widget>[
          pw.Text(
            '${_resolveTextValue(data['specialist_label'] ?? 'created_by')}: ${invoiceData.creatorName}',
            style: (data['font_weight'] == 'bold' ? boldText : normalText)
                .copyWith(
                  fontSize: _asDouble(data['font_size']) ?? 13,
                  color: _pdfColor(data['color']) ?? textColor,
                ),
          ),
        ],
      ),
    ],
  );

  pw.Table _buildServicesTable(Map<String, dynamic> config) {
    int servicesCounter = 1;
    final Map<String, dynamic> headers = Map<String, dynamic>.from(
      config['header_titles'] as Map? ?? const <String, dynamic>{},
    );

    final List<String> servicesHeader = <String>[
      _resolveTextValue(headers['service_price'] ?? 'service_price'),
      _resolveTextValue(headers['service_name'] ?? 'service_name'),
      _resolveTextValue(headers['service_counter'] ?? 'service_counter'),
    ];

    final List<List<String>> tableRows = <List<String>>[
      ...invoiceData.servicesPackages.map(
        (ServicesPackage servicePackage) => <String>[
          servicePackage.price.toString(),
          servicePackage.name,
          (servicesCounter++).toString(),
        ],
      ),
      ...invoiceData.services.map(
        (Service service) => <String>[
          service.price.toString(),
          service.name,
          (servicesCounter++).toString(),
        ],
      ),
    ];

    final Map<String, dynamic>? footerRow = config['footer_row'] is Map
        ? Map<String, dynamic>.from(config['footer_row'] as Map)
        : null;
    if (footerRow != null) {
      tableRows.add(<String>[
        _resolveTextValue(footerRow['service_price'] ?? ''),
        _resolveTextValue(footerRow['service_name'] ?? ''),
        _resolveTextValue(footerRow['service_counter'] ?? ''),
      ]);
    }

    return pw.TableHelper.fromTextArray(
      headers: servicesHeader,
      tableDirection: language == 'ar'
          ? pw.TextDirection.rtl
          : pw.TextDirection.ltr,
      headerDirection: language == 'ar'
          ? pw.TextDirection.rtl
          : pw.TextDirection.ltr,
      border: pw.TableBorder.all(
        color: _pdfColor(config['border_color']) ?? PdfColors.white,
        width: _asDouble(config['border_width']) ?? 1,
      ),
      headerAlignment: _getAlignment(config['header_alignment'] as String?),
      cellAlignment: _getAlignment(config['cell_alignment'] as String?),
      cellPadding: const pw.EdgeInsets.all(5),
      headerStyle: textStyle.copyWith(
        font: mainFontExtraBold,
        fontSize: _asDouble(config['header_font_size']) ?? 13,
        fontWeight: _getFontWeight(config['header_font_weight'] as String?),
        color: _pdfColor(config['header_text_color']) ?? primaryColor,
      ),
      cellStyle: textStyle.copyWith(
        fontSize: _asDouble(config['cell_font_size']) ?? 13,
        fontWeight: _getFontWeight(config['cell_font_weight'] as String?),
        color: _pdfColor(config['cell_text_color']),
      ),
      data: tableRows,
    );
  }

  String _translate(String key) =>
      InvoiceHelper.translations[key]?[language] ?? key;

  String _resolveTextValue(dynamic rawValue) {
    if (rawValue == null) {
      return '';
    }

    if (rawValue is num) {
      return rawValue.toString();
    }

    final String key = rawValue.toString();
    return _getValue(key) ?? _translate(key);
  }

  double _resolveAmountValue(dynamic rawValue) {
    if (rawValue is num) {
      return rawValue.toDouble();
    }

    final String resolved = _resolveTextValue(rawValue);
    return double.tryParse(resolved.replaceAll(',', '')) ?? 0;
  }

  String? _getValue(String key) {
    switch (key) {
      case 'salon_name':
        return invoiceData.salonName;
      case 'creator_name':
      case 'specialist_name':
        return invoiceData.creatorName;
      case 'reservation_id':
        return invoiceData.reservation.id.toString();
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
      case 'subtotal':
        return invoiceData.reservation.totalPrice?.toCurrency ?? '';
      case 'tax_amount':
        return (((invoiceData.reservation.totalPrice ?? 0) *
                invoiceData.reservation.tax))
            .toCurrency;
      case 'total_before_tax':
        return ((invoiceData.reservation.totalPrice ?? 0) -
                ((invoiceData.reservation.totalPrice ?? 0) *
                    invoiceData.reservation.tax))
            .toCurrency;
      case 'total_price':
      case 'total_amount':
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
        return _translate(
          invoiceData.reservation.paymentMethod.isCash
              ? 'cash'
              : invoiceData.reservation.paymentMethod.isCredit
              ? 'credit_card'
              : 'credit_card_cash',
        );
      case 'currency':
        return invoiceData.currency;
      default:
        return null;
    }
  }

  pw.Widget _buildMoneyText({
    required double amount,
    required String currency,
    PdfColor? color,
  }) => pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.end,
    children: <pw.Widget>[
      pw.Text(
        amount.toCurrency,
        style: textStyle.copyWith(
          fontSize: 13,
          fontWeight: pw.FontWeight.bold,
          color: color ?? primaryColor,
        ),
      ),
      pw.SizedBox(width: 2),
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
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: color,
          ),
        ),
    ],
  );

  PdfColor? _pdfColor(dynamic value) {
    if (value == null) {
      return null;
    }

    final String colorValue = value.toString();
    if (colorValue.isEmpty) {
      return null;
    }

    return PdfColor.fromHex(colorValue);
  }

  pw.Alignment _getAlignment(String? alignment) {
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

  pw.MainAxisAlignment _getMainAxisAlignment(String? alignment) {
    switch (alignment) {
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
      case 'start':
      default:
        return pw.MainAxisAlignment.start;
    }
  }

  pw.FontWeight _getFontWeight(String? fontWeight) {
    switch (fontWeight) {
      case 'bold':
        return pw.FontWeight.bold;
      case 'normal':
      default:
        return pw.FontWeight.normal;
    }
  }

  pw.TextAlign? _getTextAlign(String? align) {
    switch (align) {
      case 'center':
        return pw.TextAlign.center;
      case 'right':
        return pw.TextAlign.right;
      case 'left':
        return pw.TextAlign.left;
      case 'justify':
        return pw.TextAlign.justify;
      default:
        return null;
    }
  }

  pw.EdgeInsets? _edgeInsets(dynamic value) {
    final double? padding = _asDouble(value);
    if (padding == null) {
      return null;
    }

    return pw.EdgeInsets.all(padding);
  }

  double? _asDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    if (value is String) {
      return double.tryParse(value);
    }

    return null;
  }

  int? _asInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    if (value is String) {
      return int.tryParse(value);
    }

    return null;
  }
}
