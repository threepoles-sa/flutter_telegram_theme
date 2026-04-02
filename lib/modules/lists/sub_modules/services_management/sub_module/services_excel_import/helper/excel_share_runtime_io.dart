import 'dart:async';
import 'dart:io' as io;
import 'dart:isolate';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_isolate/flutter_isolate.dart';
import 'package:path_provider/path_provider.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/helper/excel_share_runtime_shared.dart';
import 'package:salon_template/services/app_notification/src/app_notification_services.dart';
import 'package:share_plus/share_plus.dart';

Future<void> beginExport({
  required BuildContext context,
  required String languageCode,
  required int notificationId,
  required String notificationTitle,
  required String downloadingMessage,
}) async {
  if (!_usesMobileDownloadFlow) {
    return;
  }

  await _showNotification(
    languageCode: languageCode,
    id: notificationId,
    title: notificationTitle,
    body: downloadingMessage,
  );
}

Future<Uint8List> buildExcelBytes(Map<String, dynamic> payload) async {
  if (!_usesFlutterIsolate) {
    return buildExcelBytesFromPayload(payload);
  }

  final ReceivePort port = ReceivePort();

  try {
    await FlutterIsolate.spawn(_excelExportIsolateEntry, <String, dynamic>{
      'sendPort': port.sendPort,
      'payload': payload,
    });

    final dynamic result = await port.first;
    if (result is Uint8List) {
      return result;
    }
    if (result is Map && result['error'] != null) {
      throw Exception(result['error']);
    }

    throw Exception('Failed to generate Excel file');
  } finally {
    port.close();
  }
}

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
  if (_usesMobileDownloadFlow) {
    final String filePath = await _saveXlsxToDownloads(
      bytes: bytes,
      fileName: fileName,
    );

    // Notify user that file has been saved. Include the saved file path
    // in the payload so tapping the notification opens the file.
    await _showNotification(
      languageCode: languageCode,
      id: notificationId,
      title: notificationTitle,
      body: savedMessage,
      filePath: filePath,
    );

    // Share the saved file via the OS share sheet.
    await _shareFile(filePath);
    return;
  }

  await _shareXlsxBytes(bytes, fileName);
}

Future<void> failExport({
  required BuildContext context,
  required String languageCode,
  required int notificationId,
  required String notificationTitle,
  required String errorMessage,
}) async {
  if (_usesMobileDownloadFlow) {
    await _showNotification(
      languageCode: languageCode,
      id: notificationId,
      title: notificationTitle,
      body: errorMessage,
    );
  }

  if (context.mounted) {
    context.showErrorSnackBar(message: errorMessage);
  }
}

bool get _usesMobileDownloadFlow =>
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

bool get _usesFlutterIsolate => _usesMobileDownloadFlow;

Future<void> _showNotification({
  required String languageCode,
  required int id,
  required String title,
  required String body,
  String? filePath,
}) async {
  final Map<String, String>? payload = filePath != null
      ? <String, String>{'filePath': filePath}
      : null;

  await AppNotificationsServices.showNotification(
    id: id,
    localizations: <String, NotificationLocalization>{
      languageCode: NotificationLocalization(title: title, body: body),
    },
    payload: payload,
  );
}

Future<String> _saveXlsxToDownloads({
  required Uint8List bytes,
  required String fileName,
}) async {
  final List<io.Directory> candidateDirectories =
      await _getDownloadDirectories();
  Object? lastError;

  for (final io.Directory directory in candidateDirectories) {
    try {
      await directory.create(recursive: true);
      final io.File file = io.File(
        '${directory.path}${io.Platform.pathSeparator}$fileName',
      );
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } catch (error) {
      lastError = error;
    }
  }

  throw Exception(lastError ?? 'Failed to save Excel file');
}

Future<List<io.Directory>> _getDownloadDirectories() async {
  final List<io.Directory> directories = <io.Directory>[];

  if (io.Platform.isAndroid) {
    final List<io.Directory>? externalDirectories =
        await getExternalStorageDirectories(type: StorageDirectory.downloads);
    final io.Directory? scopedDirectory =
        externalDirectories?.isNotEmpty == true
        ? externalDirectories!.first
        : null;

    if (scopedDirectory != null) {
      final String? publicPath = _deriveAndroidPublicDownloadPath(
        scopedDirectory.path,
      );
      if (publicPath != null) {
        directories.add(io.Directory(publicPath));
      }
      directories.add(scopedDirectory);
    }
  }

  final io.Directory? downloadsDirectory = await getDownloadsDirectory();
  if (downloadsDirectory != null) {
    directories.add(downloadsDirectory);
  }

  final io.Directory documentsDirectory =
      await getApplicationDocumentsDirectory();
  directories.add(
    io.Directory(
      '${documentsDirectory.path}${io.Platform.pathSeparator}Downloads',
    ),
  );

  final Set<String> seenPaths = <String>{};
  return directories.where((io.Directory directory) {
    final bool isNew = seenPaths.add(directory.path);
    return isNew;
  }).toList();
}

String? _deriveAndroidPublicDownloadPath(String scopedPath) {
  const String marker = '/Android/data/';
  final int markerIndex = scopedPath.indexOf(marker);
  if (markerIndex == -1) {
    return null;
  }

  final String storageRoot = scopedPath.substring(0, markerIndex);
  return '$storageRoot${io.Platform.pathSeparator}Download${io.Platform.pathSeparator}Shareek';
}

/// Share a file that already exists on disk.
Future<void> _shareFile(String filePath) async {
  try {
    await SharePlus.instance.share(
      ShareParams(files: <XFile>[XFile(filePath)]),
    );
  } catch (_) {
    // ignore share errors
  }
}

/// Write [bytes] to a temp file then share it (used on non-mobile platforms).
Future<void> _shareXlsxBytes(Uint8List bytes, String fileName) async {
  try {
    final io.Directory tempDir = await getTemporaryDirectory();
    final String filePath =
        '${tempDir.path}${io.Platform.pathSeparator}$fileName';
    final io.File file = io.File(filePath);
    await file.writeAsBytes(bytes, flush: true);
    await _shareFile(file.path);
  } catch (_) {
    // ignore share errors
  }
}

@pragma('vm:entry-point')
void _excelExportIsolateEntry(Map<String, dynamic> message) {
  final SendPort sendPort = message['sendPort'] as SendPort;

  try {
    final Map<String, dynamic> payload = Map<String, dynamic>.from(
      message['payload'] as Map<dynamic, dynamic>,
    );
    final Uint8List bytes = buildExcelBytesFromPayload(payload);
    sendPort.send(bytes);
  } on Object catch (error, stackTrace) {
    sendPort.send(<String, String>{
      'error': error.toString(),
      'stackTrace': stackTrace.toString(),
    });
  }
}
