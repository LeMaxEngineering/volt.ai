import 'dart:typed_data';

Future<void> downloadPdf(Uint8List bytes, String filename) async {
  throw UnsupportedError('PDF download is only supported on web builds.');
}
