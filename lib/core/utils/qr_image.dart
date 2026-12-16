import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:zxing2/qrcode.dart';

/// Isi QR dari berkas gambar, atau null bila tidak ada QR yang terbaca.
/// Ditulis dengan Dart murni supaya jalan juga di web (analyzeImage tidak didukung di sana).
Future<String?> readQrFromImage(Uint8List bytes) => compute(decodeQr, bytes);

String? decodeQr(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  final photo = img.bakeOrientation(decoded);
  // Latar putih supaya PNG transparan tetap terbaca.
  final flat = img.Image(width: photo.width, height: photo.height, numChannels: 4)..clear(img.ColorRgba8(255, 255, 255, 255));
  img.compositeImage(flat, photo);
  final pixels = flat.getBytes(order: img.ChannelOrder.abgr).buffer.asInt32List();
  final source = RGBLuminanceSource(flat.width, flat.height, pixels);
  final hints = DecodeHints()..put(DecodeHintType.tryHarder);
  for (final binarizer in [HybridBinarizer(source), GlobalHistogramBinarizer(source)]) {
    try {
      return QRCodeReader().decode(BinaryBitmap(binarizer), hints: hints).text;
    } on ReaderException {
      continue;
    }
  }
  return null;
}