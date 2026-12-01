import 'dart:typed_data';

import 'cv.dart';

abstract interface class CvRepository {
  Future<CvPage> list();
  Future<CvItem> upload({
    required String name,
    required String contentType,
    required Uint8List bytes,
    required void Function(double progress) onProgress,
  });
  Future<CvItem> rename(String id, String name);
  Future<void> delete(String id);
  Future<Uri> downloadUri(String id);
}
