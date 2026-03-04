import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:google_fonts/google_fonts.dart' as gf;

Future<void> main() async {
  final manualDir = Directory('docs/usermanual');
  if (!await manualDir.exists()) {
    print('Manual directory not found');
    return;
  }

  final fonts = {
    'Roboto': gf.GoogleFonts.roboto(),
    'ShareTechMono': gf.GoogleFonts.shareTechMono(),
  };

  for (final lang in ['EN', 'ES', 'FR']) {
    final mdFile = File('${manualDir.path}/User_Manual_$lang.md');
    if (!await mdFile.exists()) continue;

    final content = await mdFile.readAsString();
    final pdf = pw.Document();

    final titleFont = pw.Font.ttf(fonts['ShareTechMono']!.bytes);
    final bodyFont = pw.Font.ttf(fonts['Roboto']!.bytes);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'VOLT.AI User Manual',
                style: pw.TextStyle(
                  font: titleFont,
                  fontSize: 28,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromInt(0xFFFF6B00),
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Text(
                'Electrical Calculation Assistant for NEC 2023',
                style: pw.TextStyle(
                  font: bodyFont,
                  fontSize: 16,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 32),
              pw.Text(
                _simpleMarkdownToText(content),
                style: pw.TextStyle(
                  font: bodyFont,
                  fontSize: 12,
                  lineSpacing: 1.4,
                ),
              ),
            ],
          );
        },
      ),
    );

    final outputFile = File('${manualDir.path}/User_Manual_$lang.pdf');
    await outputFile.writeAsBytes(await pdf.save());
    print('Generated: ${outputFile.path}');
  }
}

String _simpleMarkdownToText(String markdown) {
  return markdown
      .replaceAll(RegExp(r'^#+\s*'), '')
      .replaceAll(RegExp(r'\*\*(.*?)\*\*'), r'\1')
      .replaceAll(RegExp(r'\*(.*?)\*'), r'\1')
      .replaceAll(RegExp(r'`(.*?)`'), r'\1')
      .replaceAll(RegExp(r'\[([^\]]+)\]\([^\)]+\)'), r'\1')
      .replaceAll(RegExp(r'^-\s'), '• ')
      .replaceAll(RegExp(r'^\d+\.\s'), '')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}
