import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Converts receipt photos to a bounded JPEG before private Storage upload.
/// This reduces object size and strips source metadata such as GPS coordinates.
class ReceiptImageOptimizer {
  static const int maxSide = 1600;
  static const int targetBytes = 450 * 1024;
  static const int minimumSide = 800;

  static Uint8List optimize(Uint8List input) {
    final decoded = img.decodeImage(input);
    if (decoded == null) {
      throw const FormatException('Unsupported or invalid receipt image.');
    }

    var image = img.bakeOrientation(decoded);
    if (image.width > maxSide || image.height > maxSide) {
      final ratio =
          maxSide / (image.width > image.height ? image.width : image.height);
      image = img.copyResize(
        image,
        width: (image.width * ratio).round(),
        height: (image.height * ratio).round(),
        interpolation: img.Interpolation.average,
      );
    }

    var output = Uint8List.fromList(img.encodeJpg(image, quality: 82));
    while (output.length > targetBytes &&
        image.width > minimumSide &&
        image.height > minimumSide) {
      image = img.copyResize(
        image,
        width: (image.width * 0.8).round(),
        height: (image.height * 0.8).round(),
        interpolation: img.Interpolation.average,
      );
      output = Uint8List.fromList(img.encodeJpg(image, quality: 76));
    }
    return output;
  }
}
