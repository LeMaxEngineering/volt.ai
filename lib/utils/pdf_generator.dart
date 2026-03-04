import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> generateManualPdf({
  required String title,
  required String markdownContent,
  required String outputPath,
}) async {
  final pdf = pw.Document();

  final font = await PdfGoogleFonts.robotoRegular();

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              title,
              style: pw.TextStyle(
                font: font,
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Text(
              markdownContent,
              style: pw.TextStyle(font: font, fontSize: 12, lineSpacing: 1.5),
            ),
          ],
        );
      },
    ),
  );

  final file = File(outputPath);
  await file.writeAsBytes(await pdf.save());
}
