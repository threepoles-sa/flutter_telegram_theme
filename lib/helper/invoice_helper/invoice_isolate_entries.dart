part of 'invoice_helper.dart';

/// Isolate entry point for the legacy hardcoded A4 invoice renderer.
///
/// Also dispatches to [_buildDynamicTemplatePdfBytesFromPayload] when the
/// payload contains a `template_json` key (dynamic template path).
@pragma('vm:entry-point')
void _reservationInvoiceIsolateEntry(Map<String, dynamic> message) async {
  final SendPort sendPort = message['sendPort'] as SendPort;
  try {
    final Uint8List pdfBytes = await _buildReservationInvoicePdfBytes(message);
    sendPort.send(pdfBytes);
  } catch (error, stackTrace) {
    sendPort.send(<String, String>{
      'error': error.toString(),
      'stackTrace': stackTrace.toString(),
    });
  }
}

/// Isolate entry point that first resolves a salon logo from a URL, then
/// delegates to [_buildReservationInvoicePdfBytes].
@pragma('vm:entry-point')
void _reservationInvoiceFromPayloadIsolateEntry(
  Map<String, dynamic> message,
) async {
  final SendPort sendPort = message['sendPort'] as SendPort;
  try {
    final Map<String, dynamic> payload = Map<String, dynamic>.from(
      message['payload'] as Map,
    );
    final String? salonLogoUrl = message['salonLogoUrl'] as String?;

    // The font and footer bytes and optional SAR SVG are provided in the payload

    Uint8List? salonImageBytes;
    if (salonLogoUrl != null && salonLogoUrl.isNotEmpty) {
      try {
        final ByteData data = await NetworkAssetBundle(
          Uri.parse(salonLogoUrl),
        ).load(salonLogoUrl);
        salonImageBytes = data.buffer.asUint8List();
      } catch (_) {
        salonImageBytes = null;
      }
    }

    payload['salonImageBytes'] = salonImageBytes;

    final Uint8List pdfBytes = await _buildReservationInvoicePdfBytes(payload);
    sendPort.send(pdfBytes);
  } catch (error, stackTrace) {
    sendPort.send(<String, String>{
      'error': error.toString(),
      'stackTrace': stackTrace.toString(),
    });
  }
}

/// Deserializes a flat payload map produced by
/// [InvoiceHelper._buildDynamicTemplatePayload] and renders the PDF using
/// [_DynamicInvoiceTemplateRenderer].
Future<Uint8List> _buildDynamicTemplatePdfBytesFromPayload(
  Map<String, dynamic> payload,
) async {
  await _ensureInvoiceDateFormattingInitialized();

  Uint8List _toBytes(Object? value, String key) {
    if (value is Uint8List) return value;
    if (value is List<int>) return Uint8List.fromList(value);
    if (value is ByteData) return value.buffer.asUint8List();
    throw ArgumentError('Expected $key to be Uint8List / List<int> / ByteData');
  }

  final Uint8List fontBytes = _toBytes(payload['font_bytes'], 'font_bytes');
  final Uint8List fontBoldBytes = _toBytes(
    payload['font_bold_bytes'],
    'font_bold_bytes',
  );
  final Uint8List fontExtraBoldBytes = _toBytes(
    payload['font_extra_bold_bytes'],
    'font_extra_bold_bytes',
  );
  final Uint8List? footerLogoBytes = payload['footer_logo_bytes'] != null
      ? _toBytes(payload['footer_logo_bytes'], 'footer_logo_bytes')
      : null;
  final Uint8List? salonImageBytes = payload['salon_image_bytes'] != null
      ? _toBytes(payload['salon_image_bytes'], 'salon_image_bytes')
      : null;
  final String? sarIconSvg = payload['sar_icon_svg'] as String?;

  final InvoiceTemplate template = InvoiceTemplate.fromJson(
    jsonDecode(payload['template_json'] as String) as Map<String, dynamic>,
  );

  final List<Service> services = ((payload['services'] as List?) ?? <dynamic>[])
      .whereType<Map>()
      .map(
        (Map<dynamic, dynamic> item) => Service(
          id: '',
          name: item['name'] as String? ?? '',
          price: (item['price'] as num?)?.toDouble() ?? 0,
          orderCount: 0,
        ),
      )
      .toList();

  final List<ServicesPackage> servicesPackages =
      ((payload['services_packages'] as List?) ?? <dynamic>[])
          .whereType<Map>()
          .map(
            (Map<dynamic, dynamic> item) => ServicesPackage(
              id: '',
              name: item['name'] as String? ?? '',
              price: (item['price'] as num?)?.toDouble() ?? 0,
              orderCount: 0,
              services: <Service>[],
            ),
          )
          .toList();

  final String paymentMethodName =
      payload['payment_method'] as String? ?? 'cash';
  final Reservation reservation = Reservation(
    id: payload['reservation_id'] as String?,
    totalPriceCredit: (payload['total_price_credit'] as num?)?.toDouble() ?? 0,
    totalPriceCash: (payload['total_price_cash'] as num?)?.toDouble() ?? 0,
    totalTax: (payload['total_tax'] as num?)?.toDouble() ?? 0,
    startTime: DateTime.parse(payload['reservation_start_time'] as String),
    finishTime: DateTime.parse(payload['reservation_finish_time'] as String),
    timeCreated: DateTime.parse(payload['reservation_time_created'] as String),
    services: services,
    servicesPackage: servicesPackages,
    paymentMethod: PaymentMethod.values.firstWhere(
      (PaymentMethod e) => e.name == paymentMethodName,
      orElse: () => PaymentMethod.cash,
    ),
    totalPrice: (payload['total_price'] as num?)?.toDouble(),
    actualPrice: (payload['actual_price'] as num?)?.toDouble(),
    discount: (payload['discount'] as num?)?.toDouble() ?? 0,
    tax: (payload['tax'] as num?)?.toDouble() ?? 0,
    createdBy: payload['created_by'] as String? ?? '',
    status: ElementStatus.values.firstWhere(
      (ElementStatus e) =>
          e.name == (payload['status'] as String? ?? 'completed'),
      orElse: () => ElementStatus.completed,
    ),
  );

  final String creatorName = payload['creator_name'] as String? ?? '';
  final InvoiceData invoiceData = InvoiceData(
    salonName: payload['salon_name'] as String? ?? '',
    creatorName: creatorName,
    currency: payload['currency'] as String? ?? 'SAR',
    reservation: reservation,
    user: User(name: creatorName),
  );

  final pw.Font mainFont = pw.Font.ttf(ByteData.sublistView(fontBytes));
  final pw.Font mainFontBold = pw.Font.ttf(ByteData.sublistView(fontBoldBytes));
  final pw.Font mainFontExtraBold = pw.Font.ttf(
    ByteData.sublistView(fontExtraBoldBytes),
  );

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
        sarIconSvg: sarIconSvg,
        mainFont: mainFont,
        mainFontBold: mainFontBold,
        mainFontExtraBold: mainFontExtraBold,
      );

  return renderer.build();
}
