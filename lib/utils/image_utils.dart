import 'dart:io';

import 'package:image/image.dart' as image_lib;

class ImageUtils {
  static image_lib.Image? processImage(String imagePath, List<int> inputShape) {
    final bytes = File(imagePath).readAsBytesSync();
    image_lib.Image? img = image_lib.decodeImage(bytes);

    if (img == null) {
      throw Exception("Gagal memuat gambar!");
    }

    return img;
  }
}
