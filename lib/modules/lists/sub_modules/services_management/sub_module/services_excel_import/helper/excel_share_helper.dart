import 'dart:io' as io;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:salon_template/constants/app_constants.dart';

class ExcelShareHelper {
  ExcelShareHelper._();

  static String buildExportFileName(String kind) {
    final String timestamp = DateFormat(
      'yyyy-MM-dd_HH-mm-ss',
      kEnLocale.languageCode,
    ).format(DateTime.now());
    return '${kind}_export_$timestamp.xlsx';
  }

  static Future<void> shareXlsxBytes(Uint8List bytes, String fileName) async {
    try {
      final XFile xFile;

      if (kIsWeb) {
        xFile = XFile.fromData(
          bytes,
          mimeType:
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          name: fileName,
        );
      } else {
        final io.Directory tempDir = await getTemporaryDirectory();
        final String filePath =
            '${tempDir.path}${io.Platform.pathSeparator}$fileName';
        final io.File file = io.File(filePath);
        await file.writeAsBytes(bytes, flush: true);
        xFile = XFile(file.path);
      }

      await SharePlus.instance.share(ShareParams(files: <XFile>[xFile]));
    } catch (_) {
      // ignore share errors
    }
  }
}
