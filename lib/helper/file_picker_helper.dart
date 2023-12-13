import 'dart:io';

import 'package:image_picker/image_picker.dart';

final class FilePickerHelper {
  FilePickerHelper._();

  static Future<File?> pickImage() async {
    final XFile? xfile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (xfile != null) {
      final File file = File(xfile.path);
      return file;
    }
    return null;
  }
}
