import 'package:file_picker/file_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

abstract class ImageCompressionService {
  Future<PlatformFile?> compressImage({
    required PlatformFile platformFile,
    int quality = 80,
    int minWidth = 1920,
    int minHeight = 1080,
    CompressFormat format = CompressFormat.jpeg,
  });
}
