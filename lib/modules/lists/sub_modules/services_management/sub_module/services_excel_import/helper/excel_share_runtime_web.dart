// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:html' as html;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/helper/excel_share_runtime_shared.dart';

Future<void> beginExport({
  required BuildContext context,
  required String languageCode,
  required int notificationId,
  required String notificationTitle,
  required String downloadingMessage,
}) async {}

Future<Uint8List> buildExcelBytes(Map<String, dynamic> payload) async =>
    buildExcelBytesFromPayload(payload);

Future<void> finishExport({
  required BuildContext context,
  required String languageCode,
  required int notificationId,
  required String notificationTitle,
  required Uint8List bytes,
  required String fileName,
  required String savedMessage,
  required String openMessage,
}) async {
  final html.Blob blob = html.Blob(<Uint8List>[bytes]);
  final String url = html.Url.createObjectUrlFromBlob(blob);

  html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..click();

  html.Url.revokeObjectUrl(url);

  if (context.mounted) {
    context.showSuccessSnackBar(message: savedMessage);
  }
}

Future<void> failExport({
  required BuildContext context,
  required String languageCode,
  required int notificationId,
  required String notificationTitle,
  required String errorMessage,
}) async {
  if (context.mounted) {
    context.showErrorSnackBar(message: errorMessage);
  }
}
