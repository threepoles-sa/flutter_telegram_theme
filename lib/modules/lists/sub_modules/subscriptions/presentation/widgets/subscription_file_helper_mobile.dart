import 'dart:typed_data';

import 'package:three_poles_core_app/helper/device_helper.dart';

Future<void> saveSubscriptionFile({
  required Uint8List bytes,
  required String fileName,
  required void Function() onSuccess,
  required void Function() onError,
}) async {
  await DeviceHelper.saveDocumentToLocal(
    fileBytes: bytes,
    fileName: fileName,
    onSuccess: onSuccess,
    onError: onError,
  );
}
