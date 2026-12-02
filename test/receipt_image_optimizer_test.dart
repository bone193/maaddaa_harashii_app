import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:maaddaa_harashii_app/features/subscriptions/services/receipt_image_optimizer.dart';

void main() {
  test('optimizes a large receipt to an oriented bounded JPEG', () {
    final source = img.Image(width: 2000, height: 1000);
    img.fill(source, color: img.ColorRgb8(250, 250, 250));
    final input = Uint8List.fromList(img.encodePng(source));

    final optimized = ReceiptImageOptimizer.optimize(input);
    final decoded = img.decodeImage(optimized);

    expect(optimized[0], 0xff);
    expect(optimized[1], 0xd8);
    expect(decoded, isNotNull);
    expect(decoded!.width, lessThanOrEqualTo(ReceiptImageOptimizer.maxSide));
    expect(decoded.height, lessThanOrEqualTo(ReceiptImageOptimizer.maxSide));
  });

  test('rejects an unsupported or corrupt receipt image', () {
    expect(
      () => ReceiptImageOptimizer.optimize(Uint8List.fromList([1, 2, 3])),
      throwsFormatException,
    );
  });
}
