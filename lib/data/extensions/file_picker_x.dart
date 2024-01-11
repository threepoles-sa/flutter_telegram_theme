import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

extension PickedFileX on PlatformFile {
  /// Create ready file to upload to server
  ///
  dynamic createFileToSend() => path == null
      ? MultipartFile.fromBytes(bytes!, filename: name)
      : File(path!);
}
