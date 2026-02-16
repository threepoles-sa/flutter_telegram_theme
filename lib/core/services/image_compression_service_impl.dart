import 'dart:developer' as dev;
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:salon_template/core/services/image_compression_service.dart';
import 'package:three_poles_core_app/global.dart';

@LazySingleton(as: ImageCompressionService)
class ImageCompressionServiceImpl implements ImageCompressionService {
  @override
  Future<PlatformFile?> compressImage({
    required PlatformFile platformFile,
    int quality = 80,
    int minWidth = 1920,
    int minHeight = 1080,
    CompressFormat format = CompressFormat.jpeg,
  }) async {
    try {
      final int originalSize = platformFile.size;
      if (kIsWeb) {
        if (platformFile.bytes == null) {
          logger.w('Compression failed: PlatformFile bytes are null on Web');
          return null;
        }

        final Uint8List compressedBytes =
            await FlutterImageCompress.compressWithList(
              platformFile.bytes!,
              quality: quality,
              minWidth: minWidth,
              minHeight: minHeight,
              format: format,
            );

        final int compressedSize = compressedBytes.length;
        dev.log(
          'Image Compression (Web): Before: ${originalSize / 1024} KB, After: ${compressedSize / 1024} KB',
          name: 'ImageCompression',
        );

        return PlatformFile(
          name: platformFile.name,
          size: compressedSize,
          bytes: compressedBytes,
        );
      }

      // Mobile: Use compressAndGetFile
      if (platformFile.path == null) {
        logger.w('Compression failed: PlatformFile path is null on Mobile');
        return null;
      }

      final Directory directory = await getTemporaryDirectory();
      
      // Ensure target extension matches format
      String extension = '.jpg';
      if (format == CompressFormat.png) {
        extension = '.png';
      }
      if (format == CompressFormat.webp) {
        extension = '.webp';
      }
      if (format == CompressFormat.heic) {
        extension = '.heic';
      }
      
      final String fileName = p.basenameWithoutExtension(platformFile.name);
      final String targetPath = p.join(
        directory.path,
        'compressed_${DateTime.now().millisecondsSinceEpoch}_$fileName$extension',
      );

      final XFile? compressedImage =
          await FlutterImageCompress.compressAndGetFile(
            platformFile.path!,
            targetPath,
            quality: quality,
            minWidth: minWidth,
            minHeight: minHeight,
            format: format,
          );

      if (compressedImage == null) {
        return null;
      }

      final Uint8List bytes = await compressedImage.readAsBytes();
      final int compressedSize = bytes.length;
      dev.log(
        'Image Compression (Mobile): Before: ${originalSize / 1024} KB, After: ${compressedSize / 1024} KB',
        name: 'ImageCompression',
      );

      return PlatformFile(
        name: platformFile.name,
        path: compressedImage.path,
        size: compressedSize,
        bytes: bytes,
      );
    } catch (e, s) {
      logger.e('Error while compressing image', error: e, stackTrace: s);
      return null;
    }
  }
}
