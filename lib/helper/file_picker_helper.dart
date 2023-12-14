import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

final class FilePickerHelper {
  FilePickerHelper._();

  /// Pick image from gallery.
  ///
  static Future<File?> pickImage() async {
    final XFile? xfile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (xfile != null) {
      final File file = File(xfile.path);
      return file;
    }
    return null;
  }

  /// Pick file from local storage.
  /// - [onCanceled] will be called when user canceled the picker.
  /// - [type] is the type of file to pick.
  ///
  static Future<File?> pickFile({
    Function()? onCanceled,
    FileType type = FileType.any,
  }) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: type,
      // allowedExtensions: <String>['jpg', 'png', 'pdf', 'doc'],
    );

    if (result != null) {
      final File file = File(result.files.single.path!);
      return file;
    } else {
      // User canceled the picker
      if (onCanceled != null) {
        onCanceled();
      }
    }
    return null;
  }
}
