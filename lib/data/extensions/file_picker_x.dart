import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

extension PickedFileX on PlatformFile {
  /// Create ready file to upload to server
  ///
  Future<MultipartFile> createMultipartFile() async => bytes == null
      ? await MultipartFile.fromFile(path!, filename: name)
      : MultipartFile.fromBytes(bytes!, filename: name);
}
