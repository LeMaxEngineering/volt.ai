import 'dart:developer' as dev;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/project.dart';

class PdfService {
  const PdfService._();

  static const List<String> _pdfDisclosureLines = [
    'Volt.AI is a calculation aid only. Confirm sizing with a licensed engineer or the Authority Having Jurisdiction (AHJ) before construction.',
    'Local amendments and equipment listings may change NEC interpretations. Verify the applicable edition and AHJ directives on every project.',
    'Field conditions (ambient temperature, bundling, harmonics, raceway fill) can alter ampacity and protection requirements. Adjust calculations as required.',
    'Always de-energize circuits, verify absence of voltage, and apply NFPA 70E-compliant PPE boundaries before performing work.',
    'This report is informational and is not valid for installation until reviewed and signed by a licensed professional electrical engineer.',
  ];

  static Future<void> generateAndShareReport({
    required double hp,
    required int voltage,
    required int phase,
    required Map<String, dynamic> results,
    required String necEdition,
    required String procedureMarkdown,
  }) async {
    final doc = pw.Document();
    final _PdfFonts fonts = await _loadFonts();
    final pw.Font boldFont = fonts.bold;
    final pw.ThemeData theme = pw.ThemeData.withFont(
      base: fonts.base,
      bold: boldFont,
      italic: fonts.italic,
      boldItalic: boldFont,
    );
    final String generatedLabel = DateTime.now()
        .toLocal()
        .toString()
        .split('.')
        .first;

    final double flc = _asDouble(results['flc']);
    final double requiredAmpacity = _asDouble(results['required_ampacity']);
    final String conductor = _asString(results['wire_size']);
    final String breaker = _asString(results['breaker_size']);
    final String conduit = _asString(results['conduit_size']);
    final String egc = _asString(results['ground_wire']);
    final String material = _asString(results['material'], fallback: 'Copper');
    final String insulation = _asString(
      results['insulation_type'],
      fallback: 'THHN',
    );
    final String conduitType = _asString(
      results['conduit_type'],
      fallback: 'EMT',
    );
    final Map<String, dynamic>? calculations =
        results['calculations'] as Map<String, dynamic>?;

    final List<MapEntry<String, String>> specs = [
      MapEntry('Conductor', conductor),
      MapEntry('Protection', breaker),
      MapEntry('Conduit', conduit),
      MapEntry('Ground (EGC)', egc),
    ];

    final List<MapEntry<String, String>> meta = [
      MapEntry(
        'Horsepower',
        '${hp.toStringAsFixed(hp.truncateToDouble() == hp ? 0 : 1)} HP',
      ),
      MapEntry('Voltage', '$voltage V'),
      MapEntry('Phase', '$phaseØ'),
      MapEntry('Material', material),
      MapEntry('Insulation', insulation),
      MapEntry('Conduit Type', conduitType),
    ];

    final List<_ProcedureLine> procedureLines = _parseProcedureMarkdown(
      procedureMarkdown,
    );

    doc.addPage(
      pw.MultiPage(
        theme: theme,
        margin: const pw.EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        build: (context) => [
          pw.Text(
            'Volt.AI Technical Report',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            '$necEdition • Generated $generatedLabel',
            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 20),
          _buildKeyValueTable('Motor Summary', meta, boldFont),
          pw.SizedBox(height: 18),
          _buildKeyValueTable('Quick Specs', specs, boldFont),
          pw.SizedBox(height: 18),
          _buildMetricsCard(flc, requiredAmpacity),
          pw.SizedBox(height: 24),
          _buildProcedureSection(procedureLines, necEdition, fonts.mono),
          pw.SizedBox(height: 24),
          _buildReferenceSection(results, flc, requiredAmpacity),
          pw.SizedBox(height: 24),
          _buildDisclosureBlock(),
          if (calculations != null) ...[
            pw.SizedBox(height: 24),
            _buildCalculationSection(calculations),
          ],
        ],
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 16),
          child: pw.Text(
            'Volt.AI • $generatedLabel',
            style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ),
      ),
    );
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
    );
  }

  static Future<void> generateConsolidatedReport({
    required ProjectRecord project,
    required List<ProjectCalculation> calculations,
    required String necEdition,
  }) async {
    final doc = pw.Document();
    final _PdfFonts fonts = await _loadFonts();
    final pw.Font boldFont = fonts.bold;
    final pw.ThemeData theme = pw.ThemeData.withFont(
      base: fonts.base,
      bold: boldFont,
      italic: fonts.italic,
      boldItalic: boldFont,
    );
    final String generatedLabel = DateTime.now()
        .toLocal()
        .toString()
        .split('.')
        .first;

    // Cover Page
    doc.addPage(
      pw.Page(
        theme: theme,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Volt.AI Consolidated Report',
              style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              'Project: ${project.name}',
              style: pw.TextStyle(
                fontSize: 20,
                color: PdfColors.orange700,
                font: fonts.mono,
              ),
            ),
            pw.SizedBox(height: 24),
            if (project.location != null)
              pw.Text(
                'Location: ${project.location}',
                style: const pw.TextStyle(fontSize: 14),
              ),
            if (project.code != null)
              pw.Text(
                'Project Code: ${project.code}',
                style: const pw.TextStyle(fontSize: 14),
              ),
            pw.SizedBox(height: 40),
            pw.Text(
              'Summary of Calculations',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 12),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Type',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Date',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Status',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                ...calculations.map((calc) {
                  final dateStr = calc.createdAt != null
                      ? '${calc.createdAt!.month}/${calc.createdAt!.day}/${calc.createdAt!.year}'
                      : 'N/A';
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(calc.calcType.toUpperCase()),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(dateStr),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(calc.status ?? 'N/A'),
                      ),
                    ],
                  );
                }),
              ],
            ),
            pw.Spacer(),
            _buildDisclosureBlock(),
            pw.SizedBox(height: 16),
            pw.Text(
              '$necEdition • Generated $generatedLabel',
              style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
            ),
          ],
        ),
      ),
    );

    // One page per calculation
    for (int i = 0; i < calculations.length; i++) {
      final calc = calculations[i];
      final results = calc.results;
      final inputs = calc.inputs;

      if (calc.calcType == 'motor') {
        _addMotorPage(
          doc,
          theme,
          fonts,
          generatedLabel,
          necEdition,
          inputs,
          results,
          i + 1,
          calculations.length,
        );
      } else if (calc.calcType == 'feeder') {
        _addFeederPage(
          doc,
          theme,
          fonts,
          generatedLabel,
          necEdition,
          inputs,
          results,
          i + 1,
          calculations.length,
        );
      } else if (calc.calcType == 'voltage_drop') {
        _addVoltageDropPage(
          doc,
          theme,
          fonts,
          generatedLabel,
          necEdition,
          inputs,
          results,
          i + 1,
          calculations.length,
        );
      }
    }

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
    );
  }

  static void _addMotorPage(
    pw.Document doc,
    pw.ThemeData theme,
    _PdfFonts fonts,
    String generatedLabel,
    String necEdition,
    Map<String, dynamic> inputs,
    Map<String, dynamic> results,
    int index,
    int total,
  ) {
    final double hp = _asDouble(inputs['hp']);
    final int voltage = (inputs['voltage'] as num?)?.toInt() ?? 0;
    final int phase = (inputs['phase'] as num?)?.toInt() ?? 0;

    final double flc = _asDouble(results['flc']);
    final double requiredAmpacity = _asDouble(results['required_ampacity']);
    final String conductor = _asString(results['wire_size']);
    final String breaker = _asString(results['breaker_size']);
    final String conduit = _asString(results['conduit_size']);
    final String egc = _asString(results['ground_wire']);
    final String material = _asString(results['material'], fallback: 'Copper');
    final String insulation = _asString(
      results['insulation_type'],
      fallback: 'THHN',
    );
    final String conduitType = _asString(
      results['conduit_type'],
      fallback: 'EMT',
    );

    final List<MapEntry<String, String>> specs = [
      MapEntry('Conductor', conductor),
      MapEntry('Protection', breaker),
      MapEntry('Conduit', conduit),
      MapEntry('Ground (EGC)', egc),
    ];

    final List<MapEntry<String, String>> meta = [
      MapEntry(
        'Horsepower',
        '${hp.toStringAsFixed(hp.truncateToDouble() == hp ? 0 : 1)} HP',
      ),
      MapEntry('Voltage', '$voltage V'),
      MapEntry('Phase', '$phaseØ'),
      MapEntry('Material', material),
      MapEntry('Insulation', insulation),
      MapEntry('Conduit Type', conduitType),
    ];

    doc.addPage(
      pw.Page(
        theme: theme,
        margin: const pw.EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Motor Calculation ($index/$total)',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.orange700,
              ),
            ),
            pw.SizedBox(height: 16),
            _buildKeyValueTable('Motor Summary', meta, fonts.bold),
            pw.SizedBox(height: 16),
            _buildKeyValueTable('Quick Specs', specs, fonts.bold),
            pw.SizedBox(height: 16),
            _buildMetricsCard(flc, requiredAmpacity),
            pw.Spacer(),
            pw.Container(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'Volt.AI • $generatedLabel',
                style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void _addFeederPage(
    pw.Document doc,
    pw.ThemeData theme,
    _PdfFonts fonts,
    String generatedLabel,
    String necEdition,
    Map<String, dynamic> inputs,
    Map<String, dynamic> results,
    int index,
    int total,
  ) {
    final double hp = _asDouble(inputs['hp']); // mapped from kva in legacy code
    final int voltage = (inputs['voltage'] as num?)?.toInt() ?? 0;
    final int phase = (inputs['phase'] as num?)?.toInt() ?? 0;

    final double baseAmps = _asDouble(results['base_amps']);
    final double requiredAmpacity = _asDouble(results['required_ampacity']);
    final String conductor = _asString(results['wire_size']);
    final String breaker = _asString(results['breaker_size']);
    final String conduit = _asString(results['conduit_size']);
    final String egc = _asString(results['ground_wire']);

    final List<MapEntry<String, String>> specs = [
      MapEntry('Conductor', conductor),
      MapEntry('Protection', breaker),
      MapEntry('Conduit', conduit),
      MapEntry('Ground (EGC)', egc),
    ];

    final List<MapEntry<String, String>> meta = [
      MapEntry('Total Load', '${hp.toStringAsFixed(1)} kVA'),
      MapEntry('Voltage', '$voltage V'),
      MapEntry('Phase', '$phaseØ'),
      MapEntry('Base Amps', '${baseAmps.toStringAsFixed(1)} A'),
    ];

    doc.addPage(
      pw.Page(
        theme: theme,
        margin: const pw.EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Feeder Calculation ($index/$total)',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.orange700,
              ),
            ),
            pw.SizedBox(height: 16),
            _buildKeyValueTable('Feeder Summary', meta, fonts.bold),
            pw.SizedBox(height: 16),
            _buildKeyValueTable('Quick Specs', specs, fonts.bold),
            pw.SizedBox(height: 16),
            _buildMetricsCard(baseAmps, requiredAmpacity),
            pw.Spacer(),
            pw.Container(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'Volt.AI • $generatedLabel',
                style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void _addVoltageDropPage(
    pw.Document doc,
    pw.ThemeData theme,
    _PdfFonts fonts,
    String generatedLabel,
    String necEdition,
    Map<String, dynamic> inputs,
    Map<String, dynamic> results,
    int index,
    int total,
  ) {
    final double inputValue = _asDouble(inputs['load_value']);
    final int voltage = (inputs['voltage'] as num?)?.toInt() ?? 0;
    final int phase = (inputs['phase'] as num?)?.toInt() ?? 0;

    final double dropVolts = _asDouble(results['voltage_drop_volts']);
    final double dropPercent = _asDouble(results['voltage_drop_percent']);
    final double allowable = _asDouble(
      results['allowable_percent'],
    ).clamp(0, 100);
    final String conductor = _asString(results['wire_size']);
    final String status = _asString(results['status']);

    final List<MapEntry<String, String>> specs = [
      MapEntry('Conductor', conductor),
      MapEntry('Status', status),
      MapEntry('Allowable Drop', '${allowable.toStringAsFixed(1)}%'),
      MapEntry(
        'Measured Drop',
        '${dropVolts.toStringAsFixed(2)} V (${dropPercent.toStringAsFixed(2)}%)',
      ),
    ];

    final List<MapEntry<String, String>> meta = [
      MapEntry('Input Load', inputValue.toStringAsFixed(2)),
      MapEntry('Voltage', '$voltage V'),
      MapEntry('Phase', '$phaseØ'),
      MapEntry('Length', _asString(results['length_display'])),
    ];

    doc.addPage(
      pw.Page(
        theme: theme,
        margin: const pw.EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Voltage Drop Calculation ($index/$total)',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.orange700,
              ),
            ),
            pw.SizedBox(height: 16),
            _buildKeyValueTable('Voltage Drop Summary', meta, fonts.bold),
            pw.SizedBox(height: 16),
            _buildKeyValueTable('Quick Specs', specs, fonts.bold),
            pw.SizedBox(height: 16),
            _buildVoltageDropMetricsCard(dropVolts, dropPercent, allowable),
            pw.Spacer(),
            pw.Container(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'Volt.AI • $generatedLabel',
                style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _buildDisclosureBlock() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: PdfColors.grey400, width: 0.3),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Legal & Field Disclaimer',
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.red700,
            ),
          ),
          pw.SizedBox(height: 6),
          ..._pdfDisclosureLines.map(
            (line) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '• ',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Text(
                      line,
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> generateVoltageDropReport({
    required double inputValue,
    required String inputType,
    required int voltage,
    required int phase,
    required Map<String, dynamic> results,
    required String necEdition,
    required String procedureMarkdown,
  }) async {
    final doc = pw.Document();
    final _PdfFonts fonts = await _loadFonts();
    final pw.Font boldFont = fonts.bold;
    final pw.ThemeData theme = pw.ThemeData.withFont(
      base: fonts.base,
      bold: boldFont,
      italic: fonts.italic,
      boldItalic: boldFont,
    );

    final String generatedLabel = DateTime.now()
        .toLocal()
        .toString()
        .split('.')
        .first;

    final double dropVolts = _asDouble(results['voltage_drop_volts']);
    final double dropPercent = _asDouble(results['voltage_drop_percent']);
    final double allowable = _asDouble(
      results['allowable_percent'],
    ).clamp(0, 100);
    final double loadCurrent = _asDouble(results['load_current']);
    final String conductor = _asString(results['wire_size']);
    final String status = _asString(results['status']);
    final String length = _asString(results['length_display']);
    final String material = _asString(results['material'], fallback: 'Copper');
    final String insulation = _asString(
      results['insulation_type'],
      fallback: 'THHN',
    );
    final String conduitType = _asString(
      results['conduit_type'],
      fallback: 'EMT',
    );
    final List<Map<String, dynamic>> evaluationRows =
        (results['evaluation_table'] as List<dynamic>? ?? [])
            .map<Map<String, dynamic>>((entry) {
              final map = entry as Map<String, dynamic>;
              return {
                'size': _asString(map['size'], fallback: 'N/A'),
                'voltage_drop': _asDouble(map['voltage_drop']),
                'percent': _asDouble(map['percent']),
              };
            })
            .toList();

    final List<MapEntry<String, String>> meta = [
      MapEntry(
        'Input Value',
        '${inputValue.toStringAsFixed(2)} ${inputType.toUpperCase()}',
      ),
      MapEntry('Voltage', '$voltage V'),
      MapEntry('Phase', '$phaseØ'),
      MapEntry('Run Length', length),
      MapEntry('Material', material),
      MapEntry('Insulation', insulation),
    ];

    final List<MapEntry<String, String>> specs = [
      MapEntry('Conductor', conductor),
      MapEntry('Status', status),
      MapEntry('Allowable Drop', '${allowable.toStringAsFixed(1)}%'),
      MapEntry(
        'Measured Drop',
        '${dropVolts.toStringAsFixed(2)} V (${dropPercent.toStringAsFixed(2)}%)',
      ),
      MapEntry('Load Current', '${loadCurrent.toStringAsFixed(1)} A'),
      MapEntry('Conduit', conduitType),
    ];

    final List<_ProcedureLine> procedureLines = _parseProcedureMarkdown(
      procedureMarkdown,
    );

    doc.addPage(
      pw.MultiPage(
        theme: theme,
        margin: const pw.EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        build: (context) => [
          pw.Text(
            'Volt.AI Technical Report',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            '$necEdition • Generated $generatedLabel',
            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 20),
          _buildKeyValueTable('Voltage Drop Summary', meta, boldFont),
          pw.SizedBox(height: 18),
          _buildKeyValueTable('Quick Specs', specs, boldFont),
          pw.SizedBox(height: 18),
          _buildVoltageDropMetricsCard(dropVolts, dropPercent, allowable),
          pw.SizedBox(height: 20),
          _buildProcedureSection(procedureLines, necEdition, fonts.mono),
          pw.SizedBox(height: 20),
          _buildVoltageDropReferencesPdf(),
          if (evaluationRows.isNotEmpty) ...[
            pw.SizedBox(height: 20),
            _buildEvaluationPdfTable(evaluationRows, allowable),
          ],
          pw.SizedBox(height: 20),
          _buildDisclosureBlock(),
        ],
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 16),
          child: pw.Text(
            'Volt.AI • $generatedLabel',
            style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
    );
  }

  static Future<void> generateFeederReport({
    required double loadKva,
    required int voltage,
    required int phase,
    required Map<String, dynamic> results,
    required String necEdition,
    required String procedureMarkdown,
  }) async {
    final doc = pw.Document();
    final _PdfFonts fonts = await _loadFonts();
    final pw.Font boldFont = fonts.bold;
    final pw.ThemeData theme = pw.ThemeData.withFont(
      base: fonts.base,
      bold: boldFont,
      italic: fonts.italic,
      boldItalic: boldFont,
    );
    final String generatedLabel = DateTime.now()
        .toLocal()
        .toString()
        .split('.')
        .first;

    final double baseAmps = _asDouble(results['base_amps']);
    final double requiredAmpacity = _asDouble(results['required_ampacity']);
    final String conductor = _asString(results['wire_size']);
    final String neutral = _asString(results['neutral_size']);
    final String config = _asString(results['conductor_config']);
    final String breaker = _asString(results['breaker_size']);
    final String conduit = _asString(results['conduit_size']);
    final String egc = _asString(results['ground_wire']);
    final Map<String, dynamic>? calculations =
        results['calculations'] as Map<String, dynamic>?;

    final List<MapEntry<String, String>> specs = [
      MapEntry('Conductor', conductor),
      if (results.containsKey('neutral_size')) MapEntry('Neutral', neutral),
      MapEntry('Protection', breaker),
      MapEntry('Conduit', conduit),
      MapEntry('Ground (EGC)', egc),
      if (results.containsKey('conductor_config')) MapEntry('Config', config),
    ];

    final List<MapEntry<String, String>> meta = [
      MapEntry('Total Load', '${loadKva.toStringAsFixed(1)} kVA'),
      MapEntry('Voltage', '$voltage V'),
      MapEntry('Phase', '$phaseØ'),
      MapEntry('Base Amps', '${baseAmps.toStringAsFixed(1)} A'),
      MapEntry('Demand Factor', '${results['demand_factor']}'),
    ];

    final List<_ProcedureLine> procedureLines = _parseProcedureMarkdown(
      procedureMarkdown,
    );

    doc.addPage(
      pw.MultiPage(
        theme: theme,
        margin: const pw.EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        build: (context) => [
          pw.Text(
            'Volt.AI Technical Report',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            '$necEdition • Generated $generatedLabel',
            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 20),
          _buildKeyValueTable('Feeder Summary', meta, boldFont),
          pw.SizedBox(height: 18),
          _buildKeyValueTable('Quick Specs', specs, boldFont),
          pw.SizedBox(height: 18),
          _buildMetricsCard(baseAmps, requiredAmpacity),
          pw.SizedBox(height: 24),
          _buildProcedureSection(procedureLines, necEdition, fonts.mono),
          pw.SizedBox(height: 24),
          _buildReferenceSection(results, baseAmps, requiredAmpacity),
          pw.SizedBox(height: 24),
          _buildDisclosureBlock(),
          if (calculations != null) ...[
            pw.SizedBox(height: 24),
            _buildCalculationSection(calculations),
          ],
        ],
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 16),
          child: pw.Text(
            'Volt.AI • $generatedLabel',
            style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ),
      ),
    );
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
    );
  }

  static pw.Widget _buildKeyValueTable(
    String title,
    List<MapEntry<String, String>> items,
    pw.Font boldFont,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 8),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey700, width: 0.3),
          columnWidths: {
            0: const pw.FixedColumnWidth(140),
            1: const pw.FlexColumnWidth(),
          },
          children: items
              .map(
                (entry) => pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        entry.key,
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          font: boldFont,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(entry.value.isEmpty ? 'N/A' : entry.value),
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  static pw.Widget _buildMetricsCard(double flc, double requiredAmpacity) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.orange300, width: 0.5),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          _metric('Full-Load Current', '${flc.toStringAsFixed(1)} A'),
          _metric(
            'Required Ampacity (125%)',
            '${requiredAmpacity.toStringAsFixed(1)} A',
          ),
        ],
      ),
    );
  }

  static pw.Widget _metric(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          value,
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
      ],
    );
  }

  static pw.Widget _buildProcedureSection(
    List<_ProcedureLine> lines,
    String necEdition,
    pw.Font monoFont,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Procedure & Safety (NEC $necEdition)',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 8),
        ...lines.map((line) {
          if (line.type == _ProcedureIcon.heading) {
            return pw.Padding(
              padding: const pw.EdgeInsets.only(top: 12, bottom: 4),
              child: pw.Text(
                line.text,
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.orange700,
                ),
              ),
            );
          }
          return pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 6),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _buildProcedureIcon(line, monoFont),
                pw.SizedBox(width: 8),
                pw.Expanded(
                  child: pw.Text(
                    line.text,
                    style: pw.TextStyle(
                      fontSize: 11,
                      height: 1.3,
                      fontWeight: line.emphasize
                          ? pw.FontWeight.bold
                          : pw.FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  static pw.Widget _buildProcedureIcon(_ProcedureLine line, pw.Font monoFont) {
    final pw.TextStyle badgeStyle = pw.TextStyle(
      fontSize: 9,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.white,
      font: monoFont,
    );

    switch (line.type) {
      case _ProcedureIcon.step:
        return _badgeContainer(
          text: line.badge ?? '1',
          color: PdfColors.blueGrey900,
          borderColor: PdfColors.blueGrey800,
          style: badgeStyle,
          size: 18,
        );
      case _ProcedureIcon.check:
        return _badgeContainer(
          text: 'OK',
          color: PdfColors.green700,
          borderColor: PdfColors.green800,
          style: badgeStyle.copyWith(fontSize: 8),
          size: 16,
        );
      case _ProcedureIcon.warning:
        return _badgeContainer(
          text: '!',
          color: PdfColors.orange400,
          borderColor: PdfColors.deepOrange400,
          style: badgeStyle,
          size: 16,
        );
      case _ProcedureIcon.note:
        return _badgeContainer(
          text: 'i',
          color: PdfColors.blue400,
          borderColor: PdfColors.blue600,
          style: badgeStyle,
          size: 16,
        );
      default:
        return pw.SizedBox(width: 18);
    }
  }

  static pw.Widget _badgeContainer({
    required String text,
    required PdfColor color,
    required PdfColor borderColor,
    required pw.TextStyle style,
    required double size,
  }) {
    return pw.Container(
      width: size,
      height: size,
      alignment: pw.Alignment.center,
      decoration: pw.BoxDecoration(
        color: color,
        border: pw.Border.all(color: borderColor, width: 0.5),
        borderRadius: pw.BorderRadius.circular(size / 2),
      ),
      child: pw.Text(text, style: style),
    );
  }

  static pw.Widget _buildReferenceSection(
    Map<String, dynamic> results,
    double flc,
    double requiredAmpacity,
  ) {
    final int breakerAmps = (flc * 2.5).ceil();
    final List<MapEntry<String, String>> entries = [
      MapEntry(
        'Art. 430.250',
        'Full-load current reference (${flc.toStringAsFixed(1)} A)',
      ),
      MapEntry(
        'Art. 430.22',
        'Branch conductors at >=125% (${requiredAmpacity.toStringAsFixed(1)} A)',
      ),
      MapEntry(
        'Art. 430.52',
        'Protection up to 250% (~$breakerAmps A, selected ${_asString(results['breaker_size'])})',
      ),
      MapEntry(
        'Table 310.16',
        'Conductor ampacity (${_asString(results['insulation_type'], fallback: 'THHN')} ${_asString(results['material'], fallback: 'Copper')})',
      ),
      MapEntry(
        'Table 250.122',
        'Equipment grounding conductor (${_asString(results['ground_wire'])})',
      ),
      MapEntry('NFPA 70E 130.2', 'Verify absence of voltage before work'),
      MapEntry('NFPA 70E 130.7', 'PPE per arc-flash risk category'),
    ];

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Code & Safety References',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 8),
        ...entries.map(
          (entry) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 4),
            child: pw.RichText(
              text: pw.TextSpan(
                children: [
                  pw.TextSpan(
                    text: '${entry.key}: ',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                  pw.TextSpan(
                    text: entry.value,
                    style: const pw.TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildCalculationSection(Map<String, dynamic> calculations) {
    final List<MapEntry<String, String>> items = calculations.entries
        .map((entry) => MapEntry(_labelize(entry.key), _asString(entry.value)))
        .toList();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Calculation Details',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 8),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey600, width: 0.3),
          children: items
              .map(
                (entry) => pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        entry.key,
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(entry.value.isEmpty ? 'N/A' : entry.value),
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  static double _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static String _asString(dynamic value, {String fallback = 'N/A'}) {
    if (value == null) return fallback;
    if (value is String && value.trim().isEmpty) return fallback;
    return value.toString();
  }

  static String _labelize(String key) {
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  static List<_ProcedureLine> _parseProcedureMarkdown(String markdown) {
    final List<_ProcedureLine> lines = [];
    final RegExp stepPattern = RegExp(r'^(\d+)\.\s*(.*)$');

    for (final raw in markdown.split('\n')) {
      var line = raw.trim();
      if (line.isEmpty || line == '---') continue;
      final sanitized = line.replaceAll('**', '').replaceAll('⚠️', '').trim();

      if (sanitized.startsWith('##')) {
        lines.add(
          _ProcedureLine(
            type: _ProcedureIcon.heading,
            text: sanitized
                .replaceFirst(RegExp(r'^#+'), '')
                .trim()
                .toUpperCase(),
            emphasize: true,
          ),
        );
        continue;
      }

      if (sanitized.startsWith('>')) {
        lines.add(
          _ProcedureLine(
            type: _ProcedureIcon.note,
            text: sanitized.substring(1).trim(),
          ),
        );
        continue;
      }

      final match = stepPattern.firstMatch(sanitized);
      if (match != null) {
        lines.add(
          _ProcedureLine(
            type: _ProcedureIcon.step,
            text: match.group(2)?.trim() ?? '',
            badge: match.group(1),
            emphasize: true,
          ),
        );
        continue;
      }

      if (sanitized.startsWith('- ') || sanitized.startsWith('• ')) {
        lines.add(
          _ProcedureLine(
            type: _ProcedureIcon.check,
            text: sanitized.substring(2).trim(),
          ),
        );
        continue;
      }

      if (sanitized.toUpperCase().contains('WARNING') ||
          sanitized.toUpperCase().contains('IMPORTANT')) {
        lines.add(
          _ProcedureLine(
            type: _ProcedureIcon.warning,
            text: sanitized,
            emphasize: true,
          ),
        );
        continue;
      }

      lines.add(_ProcedureLine(type: _ProcedureIcon.info, text: sanitized));
    }

    return lines;
  }

  static String _formatPercentCell(dynamic percentValue, double allowable) {
    if (percentValue == null) return '--';
    double? percent;
    if (percentValue is num) {
      percent = percentValue.toDouble();
    } else {
      percent = double.tryParse(percentValue.toString());
    }
    if (percent == null) return '--';
    final alert = percent <= allowable ? '' : ' ⚠';
    return '${percent.toStringAsFixed(2)}%$alert';
  }

  static Future<_PdfFonts> _loadFonts() async {
    try {
      final base = await PdfGoogleFonts.openSansRegular();
      final bold = await PdfGoogleFonts.openSansSemiBold();
      final italic = await PdfGoogleFonts.openSansItalic();
      final mono = await PdfGoogleFonts.robotoMonoRegular();
      return _PdfFonts(base: base, bold: bold, italic: italic, mono: mono);
    } catch (e) {
      dev.log(
        'PDF font fallback engaged',
        error: e,
        name: 'PdfService',
      );
      return _PdfFonts(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
        italic: pw.Font.helveticaOblique(),
        mono: pw.Font.courier(),
      );
    }
  }
}

class _PdfFonts {
  final pw.Font base;
  final pw.Font bold;
  final pw.Font italic;
  final pw.Font mono;

  const _PdfFonts({
    required this.base,
    required this.bold,
    required this.italic,
    required this.mono,
  });
}

class _ProcedureLine {
  final _ProcedureIcon type;
  final String text;
  final String? badge;
  final bool emphasize;

  const _ProcedureLine({
    required this.type,
    required this.text,
    this.badge,
    this.emphasize = false,
  });
}

enum _ProcedureIcon { heading, step, check, warning, note, info }

pw.Widget _buildVoltageDropMetricsCard(
  double dropVolts,
  double dropPercent,
  double allowable,
) {
  return pw.Container(
    padding: const pw.EdgeInsets.all(14),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.purple300, width: 0.5),
      borderRadius: pw.BorderRadius.circular(8),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
      children: [
        PdfService._metric('Voltage Drop', '${dropVolts.toStringAsFixed(2)} V'),
        PdfService._metric(
          'Percent vs Limit',
          '${dropPercent.toStringAsFixed(2)}% / ${allowable.toStringAsFixed(1)}%',
        ),
      ],
    ),
  );
}

pw.Widget _buildVoltageDropReferencesPdf() {
  final entries = [
    const MapEntry('FPN 210.19(A)', 'Limit branch circuits to ≈3% drop.'),
    const MapEntry('FPN 215.2(A)(3)', 'Total feeder + branch ≈5% drop.'),
    const MapEntry('Chapter 9, Table 8', 'Conductor resistance constants (K).'),
    const MapEntry('NFPA 70E 130.2', 'Verify absence of voltage before work.'),
  ];

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        'Code & Safety References',
        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
      ),
      pw.SizedBox(height: 8),
      ...entries.map(
        (entry) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 4),
          child: pw.RichText(
            text: pw.TextSpan(
              children: [
                pw.TextSpan(
                  text: '${entry.key}: ',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.TextSpan(text: entry.value),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

pw.Widget _buildEvaluationPdfTable(
  List<Map<String, dynamic>> rows,
  double allowable,
) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        'Evaluation Table',
        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
      ),
      pw.SizedBox(height: 8),
      pw.Table(
        border: pw.TableBorder.all(color: PdfColors.grey600, width: 0.3),
        columnWidths: const {
          0: pw.FixedColumnWidth(80),
          1: pw.FixedColumnWidth(120),
          2: pw.FlexColumnWidth(),
        },
        children: [
          pw.TableRow(
            decoration: pw.BoxDecoration(color: PdfColors.grey300),
            children: [
              pw.Padding(
                padding: pw.EdgeInsets.all(6),
                child: pw.Text(
                  'Size',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(6),
                child: pw.Text(
                  'Drop (V)',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Padding(
                padding: pw.EdgeInsets.all(6),
                child: pw.Text(
                  '% Drop',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              ),
            ],
          ),
          ...rows.map(
            (row) => pw.TableRow(
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(6),
                  child: pw.Text(row['size'] as String),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(6),
                  child: pw.Text(
                    (row['voltage_drop'] as double?)?.toStringAsFixed(2) ??
                        '--',
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(6),
                  child: pw.Text(
                    PdfService._formatPercentCell(row['percent'], allowable),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );
}
