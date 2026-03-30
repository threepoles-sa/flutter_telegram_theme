import 'dart:io' as io;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:share_plus/share_plus.dart';

class ExportOptionTile extends StatefulWidget {
  final bool canExport;
  final Uint8List Function() buildExportXlsx;
  final String Function() exportFileNameBuilder;

  const ExportOptionTile({
    required this.canExport,
    required this.buildExportXlsx,
    required this.exportFileNameBuilder,
    super.key,
  });

  @override
  State<ExportOptionTile> createState() => _ExportOptionTileState();
}

class _ExportOptionTileState extends State<ExportOptionTile> {
  bool _isExporting = false;

  Future<void> _export() async {
    if (_isExporting) {
      return;
    }

    setState(() => _isExporting = true);
    try {
      final Uint8List bytes = widget.buildExportXlsx();
      final String fileName = widget.exportFileNameBuilder();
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
      // ignore
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => IndicatorButton(
    onPressed: widget.canExport ? _export : () {},
    isLoading: _isExporting,
    text: LocaleKeys.export.tr(),
    onLoadingText: LocaleKeys.export.tr(),
    isEnabled: widget.canExport,
    icon: const Icon(Icons.download_outlined, size: 18),
    maxWidth: 140,
    outlined: true,
  );
}