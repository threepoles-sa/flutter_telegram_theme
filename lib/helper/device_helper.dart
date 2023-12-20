import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:platform_device_id_v3/platform_device_id.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/global.dart';
import 'package:uuid/uuid.dart';

/// A helper class for handling device related operations.
/// This class provides methods for getting device id, saving invoice pdf file to local storage.
///
/// Available methods:
/// - [getDeviceId] returns device id.
/// - [getDeviceIdFromCache] returns device id, from shared preferences.
/// - [generateDeviceId] generates a new device id via [Uuid.v4()] and saves it to shared preferences.
/// - [saveDocumentToLocal] save invoice PDF file to local storage.
/// - [pickImage] pick image from gallery.
/// - [pickFile] pick file from local storage.
///
final class DeviceHelper {
  /// Returns device id.
  static Future<String?> get getDeviceId async {
    final String? deviceId = await PlatformDeviceId.getDeviceId;

    if (deviceId != null && deviceId.isNotEmpty) {
      return deviceId;
    } else {
      // If device id is null or empty, generate a new one and save it to shared preferences.
      return generateDeviceId();
    }
  }

  /// Returns device id, from shared preferences.
  static Future<String?> get getDeviceIdFromCache async {
    final CacheBase cache = await CacheBase.getInstance();

    if (cache.isKeyExist(AppStrings.deviceIdKey)) {
      return cache.getString(AppStrings.deviceIdKey);
    } else {
      // If device id is null or empty, generate a new one and save it to shared preferences.
      return generateDeviceId();
    }
  }

  /// Generates a new device id via [Uuid.v4()] and saves it to shared preferences.
  static Future<String> generateDeviceId() async {
    final String deviceId = const Uuid().v4();
    final CacheBase cache = await CacheBase.getInstance();
    await cache.putString(AppStrings.deviceIdKey, deviceId);

    return deviceId;
  }

  /// Save invoice PDF file to local storage.
  /// params:
  /// - [fileBytes] [Uint8List] file to save. is required.
  /// - [fileName] [String] file name. is required.
  /// - [onSuccess] [Function] callback function when file is saved successfully. is optional.
  /// - [onError] [Function] callback function when file is not saved. is optional.
  static Future<void> saveDocumentToLocal({
    required Uint8List fileBytes,
    required String fileName,
    Function? onSuccess,
    Function? onError,
  }) async {
    try {
      final Directory directory = await getApplicationDocumentsDirectory();
      final File file = File('${directory.path}/$fileName.pdf');
      await file.writeAsBytes(
        fileBytes,
        flush: true,
        mode: FileMode.writeOnly,
      );
      onSuccess?.call();
    } catch (e) {
      logger.e(e);
      onError?.call();
    }
  }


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
