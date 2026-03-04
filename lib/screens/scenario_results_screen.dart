import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../models/project.dart';
import '../providers/project_provider.dart';
import '../providers/settings_provider.dart';
import '../services/pdf_service.dart';
import '../widgets/background_container.dart';

class ScenarioResultsScreen extends StatefulWidget {
  const ScenarioResultsScreen({
    super.key,
    required this.raw,
    required this.voltage,
    required this.phase,
    required this.material,
    required this.necEdition,
    this.project,
  });

  final Map<String, dynamic> raw;
  final int voltage;
  final int phase;
  final String material;
  final String necEdition;
  final ProjectRecord? project;

  @override
  State<ScenarioResultsScreen> createState() => _ScenarioResultsScreenState();
}

class _ScenarioResultsScreenState extends State<ScenarioResultsScreen> {
  bool _isExporting = false;
  bool _isSaving = false;
  final Set<int> _expandedBranches = {};

  List<Map<String, dynamic>> get _branches =>
      (widget.raw['branches'] as List).cast<Map<String, dynamic>>();

  Map<String, dynamic> get _feeder =>
      widget.raw['feeder'] as Map<String, dynamic>;

  Map<String, dynamic> get _totals =>
      widget.raw['totals'] as Map<String, dynamic>;

  @override
  Widget build(BuildContext context) {
    final isPro = context.watch<SettingsProvider>().isPro;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BackgroundContainer(
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummaryCard(),
                      const SizedBox(height: 20),
                      _buildSectionTitle('Branch Circuits', Icons.cable),
                      const SizedBox(height: 10),
                      ..._branches.asMap().entries.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildBranchTile(e.key, e.value),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildSectionTitle(
                        'Feeder Circuit',
                        Icons.account_tree_rounded,
                      ),
                      const SizedBox(height: 10),
                      _buildFeederCard(),
                      const SizedBox(height: 20),
                      _buildSectionTitle('NEC Narrative', Icons.menu_book),
                      const SizedBox(height: 10),
                      _buildNarrativeCard(),
                      const SizedBox(height: 20),
                      _buildSectionTitle('NEC References', Icons.gavel),
                      const SizedBox(height: 10),
                      _buildReferencesCard(),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildActions(isPro),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: Color(0xFF0D1B2A),
        border: Border(bottom: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              color: Colors.white70,
              size: 18,
            ),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SCENARIO RESULTS',
                  style: GoogleFonts.shareTechMono(
                    color: AppColors.electricOrange,
                    fontSize: 16,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  '${_totals['motor_count']} motors  •  ${widget.voltage}V  •  ${widget.phase}Ø  •  ${widget.necEdition}',
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final totalHP = (_totals['total_hp'] as num).toDouble();
    final totalKW = (_totals['total_kw'] as num).toDouble();
    final totalKVA = (_totals['total_kva'] as num).toDouble();
    final feederFLC = (_feeder['feeder_flc'] as num).toDouble();
    final allOk = _branches.every((b) => b['voltage_drop_ok'] as bool? ?? true);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.electricOrange.withOpacity(0.12),
            const Color(0xFF1B5E20).withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.electricOrange.withOpacity(0.25)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'System Summary',
                style: GoogleFonts.shareTechMono(
                  color: AppColors.electricOrange,
                  fontSize: 14,
                ),
              ),
              _StatusChip(
                label: allOk ? 'VD OK' : 'VD CHECK',
                color: allOk ? AppColors.success : AppColors.warning,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'Motors',
                  value: '${_totals['motor_count']}',
                ),
              ),
              Expanded(
                child: _MetricTile(
                  label: 'Total HP',
                  value: totalHP.toStringAsFixed(1),
                ),
              ),
              Expanded(
                child: _MetricTile(
                  label: 'Total kW',
                  value: totalKW.toStringAsFixed(1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'Total kVA',
                  value: totalKVA.toStringAsFixed(1),
                ),
              ),
              Expanded(
                child: _MetricTile(
                  label: 'Feeder A',
                  value: feederFLC.toStringAsFixed(1),
                ),
              ),
              Expanded(
                child: _MetricTile(
                  label: 'Voltage',
                  value: '${widget.voltage}V ${widget.phase}Ø',
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildBranchTile(int index, Map<String, dynamic> branch) {
    final expanded = _expandedBranches.contains(index);
    final hp = (branch['hp'] as num).toDouble();
    final distFt = (branch['distance_ft'] as num).toDouble();
    final hasError = branch.containsKey('error');
    final vdOk = branch['voltage_drop_ok'] as bool? ?? true;
    final flc = hasError ? 0.0 : (branch['flc'] as num).toDouble();
    final vdPct = hasError
        ? 0.0
        : (branch['voltage_drop_percent'] as num).toDouble();

    return GestureDetector(
      onTap: () => setState(() {
        if (expanded) {
          _expandedBranches.remove(index);
        } else {
          _expandedBranches.add(index);
        }
      }),
      child:
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: hasError
                    ? AppColors.error.withOpacity(0.4)
                    : vdOk
                    ? Colors.white.withOpacity(0.1)
                    : AppColors.warning.withOpacity(0.4),
              ),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      _CircleIndex(index + 1),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${hp.toStringAsFixed(hp.truncateToDouble() == hp ? 0 : 1)} HP  •  ${distFt.toStringAsFixed(0)} ft',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                            if (!hasError)
                              Text(
                                'FLC: ${flc.toStringAsFixed(1)} A  •  VD: ${vdPct.toStringAsFixed(2)}%',
                                style: TextStyle(
                                  color: vdOk
                                      ? Colors.white54
                                      : AppColors.warning,
                                  fontSize: 11,
                                ),
                              ),
                            if (hasError)
                              Text(
                                branch['error'] as String,
                                style: const TextStyle(
                                  color: AppColors.error,
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (!hasError)
                        Icon(
                          expanded ? Icons.expand_less : Icons.expand_more,
                          color: Colors.white38,
                          size: 20,
                        ),
                    ],
                  ),
                ),
                if (expanded && !hasError) _buildBranchDetail(branch),
              ],
            ),
          ).animate().fadeIn(
            delay: Duration(milliseconds: index * 50),
            duration: 300.ms,
          ),
    );
  }

  Widget _buildBranchDetail(Map<String, dynamic> branch) {
    final vdOk = branch['voltage_drop_ok'] as bool? ?? true;
    final vdPct = (branch['voltage_drop_percent'] as num).toDouble();
    final vdVolts = (branch['voltage_drop_volts'] as num).toDouble();

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          _DetailRow(
            'FLC (Table 430.250)',
            '${(branch['flc'] as num).toStringAsFixed(1)} A',
          ),
          _DetailRow(
            'Required Ampacity (×1.25)',
            '${(branch['required_ampacity'] as num).toStringAsFixed(1)} A',
          ),
          _DetailRow('Conductor', branch['wire_size'] as String),
          _DetailRow('Branch Breaker', branch['breaker_size'] as String),
          _DetailRow('Conduit', branch['conduit_size'] as String),
          _DetailRow('Ground (EGC)', branch['ground_wire'] as String),
          _DetailRow(
            'Voltage Drop',
            '${vdPct.toStringAsFixed(2)}%  (${vdVolts.toStringAsFixed(2)} V)',
            valueColor: vdOk ? AppColors.success : AppColors.warning,
          ),
        ],
      ),
    );
  }

  Widget _buildFeederCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.electricCyan.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_tree_rounded,
                color: AppColors.electricCyan,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                _feeder['calculation_basis'] as String,
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _DetailRow(
            'Feeder FLC',
            '${(_feeder['feeder_flc'] as num).toStringAsFixed(1)} A',
          ),
          _DetailRow(
            'Required Ampacity',
            '${(_feeder['required_ampacity'] as num).toStringAsFixed(1)} A',
          ),
          _DetailRow('Feeder Conductor', _feeder['wire_size'] as String),
          _DetailRow('Feeder Breaker', _feeder['breaker_size'] as String),
          _DetailRow('Feeder Conduit', _feeder['conduit_size'] as String),
          _DetailRow('Feeder Ground', _feeder['ground_wire'] as String),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildNarrativeCard() {
    final motorCount = _totals['motor_count'] as int;
    final totalHP = (_totals['total_hp'] as num).toDouble();
    final totalKW = (_totals['total_kw'] as num).toDouble();
    final feederFLC = (_feeder['feeder_flc'] as num).toDouble();
    final feederBreaker = _feeder['breaker_size'] as String;
    final feederWire = _feeder['wire_size'] as String;
    final largestFLC = (_feeder['largest_motor_flc'] as num).toDouble();
    final sumRest = (_feeder['sum_rest_flc'] as num).toDouble();

    final narrative =
        '''
**Installation Overview**
This scenario covers $motorCount three-phase motor branch circuits at ${widget.voltage} V, ${widget.phase}Ø, using ${widget.material}.

**Total Load**
Combined installed capacity: ${totalHP.toStringAsFixed(1)} HP (${totalKW.toStringAsFixed(2)} kW). Assuming 0.85 PF, the apparent power is ${(_totals['total_kva'] as num).toStringAsFixed(2)} kVA.

**Branch Circuit Sizing (Art. 430.22)**
Each branch conductor is sized at a minimum 125% of the motor's Full-Load Current (FLC) per NEC Table 430.250. Branch breakers are set at ≤ 250% of FLC per Art. 430.52 (inverse-time breaker).

**Feeder Sizing (Art. 430.24)**
The feeder is sized at 125% of the largest single motor FLC (${largestFLC.toStringAsFixed(1)} A × 1.25 = ${(largestFLC * 1.25).toStringAsFixed(1)} A) plus the sum of all remaining motor FLCs (${sumRest.toStringAsFixed(1)} A), yielding ${feederFLC.toStringAsFixed(1)} A required ampacity.

Selected feeder conductor: **$feederWire**
Selected feeder OCPD: **$feederBreaker** (Art. 240.6 standard size)

**Voltage Drop**
Per-circuit voltage drop was verified using the formula VD = ${widget.phase == 3 ? '√3' : '2'} × K × I × L / CM (NEC Ch. 9, Table 9), where K = ${widget.material.toLowerCase().contains('copper') ? '12.9' : '21.2'} Ω·cmil/ft. The 3% allowable limit per FPN Art. 210.19 was applied.

**Grounding**
Equipment Grounding Conductors (EGC) sized per NEC Table 250.122, based on the OCPD rating of each branch circuit.

*Verify all results with the Authority Having Jurisdiction (AHJ) and the applicable NEC edition before installation.*
''';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: _MarkdownText(narrative),
    ).animate().fadeIn(delay: 150.ms);
  }

  Widget _buildReferencesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: const [
          _RefRow('Art. 430.22', 'Branch-circuit conductors ≥ 125% FLC'),
          _RefRow('Art. 430.24', 'Feeder = 125% largest + 100% rest'),
          _RefRow('Art. 430.52', 'Branch OCPD ≤ 250% FLC (inverse-time)'),
          _RefRow('Table 430.250', 'Full-Load Currents — 3Ø AC Motors'),
          _RefRow('Table 310.16', 'Conductor Ampacities (75°C column)'),
          _RefRow('Table 250.122', 'EGC sizes per OCPD rating'),
          _RefRow('Art. 240.6', 'Standard fuse and breaker sizes'),
          _RefRow('FPN Art. 210.19', 'Voltage drop — 3% branch circuit'),
          _RefRow('NEC Ch. 9 Table 9', 'AC resistance / voltage drop formulas'),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildActions(bool isPro) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          if (widget.project != null)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: OutlinedButton.icon(
                  onPressed: _isSaving ? null : () => _saveToProject(context),
                  icon: _isSaving
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined, size: 18),
                  label: const Text('Save'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.electricCyan,
                    side: const BorderSide(color: AppColors.electricCyan),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: isPro
                  ? (_isExporting ? null : () => _exportPdf(context))
                  : () => _showUpgradeCTA(context),
              icon: isPro
                  ? (_isExporting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.picture_as_pdf))
                  : const Icon(Icons.lock_outline, size: 18),
              label: Text(
                isPro
                    ? (_isExporting ? 'Generating…' : 'Export PDF')
                    : 'PDF (Pro)',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isPro
                    ? AppColors.electricOrange
                    : Colors.white12,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.electricOrange, size: 16),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.shareTechMono(color: Colors.white, fontSize: 13),
        ),
      ],
    );
  }

  Future<void> _exportPdf(BuildContext context) async {
    setState(() => _isExporting = true);
    try {
      await PdfService.generateScenarioReport(
        raw: widget.raw,
        voltage: widget.voltage,
        phase: widget.phase,
        material: widget.material,
        necEdition: widget.necEdition,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _saveToProject(BuildContext context) async {
    if (widget.project == null) return;
    setState(() => _isSaving = true);
    try {
      final provider = context.read<ProjectProvider>();
      final totalHP = (_totals['total_hp'] as num).toDouble();
      await provider.createProjectCalculation(
        projectId: widget.project!.id,
        calcType: 'scenario',
        inputs: {
          'motor_count': _totals['motor_count'],
          'total_hp': totalHP,
          'voltage': widget.voltage,
          'phase': widget.phase,
          'material': widget.material,
        },
        results: {
          'feeder_flc': _feeder['feeder_flc'],
          'feeder_wire': _feeder['wire_size'],
          'feeder_breaker': _feeder['breaker_size'],
          'total_kw': _totals['total_kw'],
          'total_kva': _totals['total_kva'],
          'branch_count': _branches.length,
        },
        status: 'PASS',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Scenario saved to project'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Save failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showUpgradeCTA(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Upgrade to Pro to export PDF reports.'),
        backgroundColor: AppColors.electricOrange,
        duration: Duration(seconds: 3),
      ),
    );
  }
}

// ─── Small helper widgets ──────────────────────────────────────────────────────

class _CircleIndex extends StatelessWidget {
  const _CircleIndex(this.n);
  final int n;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: AppColors.electricOrange.withOpacity(0.15),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$n',
          style: GoogleFonts.shareTechMono(
            color: AppColors.electricOrange,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.shareTechMono(color: Colors.white, fontSize: 15),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: Colors.white38, fontSize: 10),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value, {this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _RefRow extends StatelessWidget {
  const _RefRow(this.code, this.description);
  final String code;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              code,
              style: GoogleFonts.shareTechMono(
                color: AppColors.electricOrange,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: Text(
              description,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _MarkdownText extends StatelessWidget {
  const _MarkdownText(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final lines = text.trim().split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        final trimmed = line.trim();
        if (trimmed.startsWith('**') &&
            trimmed.endsWith('**') &&
            trimmed.length > 4) {
          return Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Text(
              trimmed.replaceAll('**', ''),
              style: GoogleFonts.shareTechMono(
                color: AppColors.electricOrange,
                fontSize: 12,
              ),
            ),
          );
        }
        if (trimmed.isEmpty) return const SizedBox(height: 4);
        final inlineProcessed = _buildInlineText(trimmed);
        return Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: inlineProcessed,
        );
      }).toList(),
    );
  }

  Widget _buildInlineText(String line) {
    final spans = <TextSpan>[];
    final boldRegex = RegExp(r'\*\*(.+?)\*\*');
    int lastEnd = 0;
    for (final match in boldRegex.allMatches(line)) {
      if (match.start > lastEnd) {
        spans.add(
          TextSpan(
            text: line.substring(lastEnd, match.start),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        );
      }
      spans.add(
        TextSpan(
          text: match.group(1),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            height: 1.5,
          ),
        ),
      );
      lastEnd = match.end;
    }
    if (lastEnd < line.length) {
      spans.add(
        TextSpan(
          text: line.substring(lastEnd),
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            height: 1.5,
          ),
        ),
      );
    }
    return RichText(text: TextSpan(children: spans));
  }
}
