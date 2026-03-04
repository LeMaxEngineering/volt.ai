import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../widgets/background_container.dart';
import '../providers/settings_provider.dart';
import '../services/firebase_service.dart';
import '../services/pdf_service.dart';
import '../models/user_settings.dart';

import '../models/project.dart';
import '../providers/project_provider.dart';

class ResultsScreen extends StatefulWidget {
  final double hp;
  final int voltage;
  final int phase;
  final Map<String, dynamic> results;
  final ProjectRecord? project;

  const ResultsScreen({
    super.key,
    required this.hp,
    required this.voltage,
    required this.phase,
    required this.results,
    this.project,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  String? _aiProcedure;
  bool _isGenerating = false;
  bool _isExporting = false;

  String get _calcType =>
      (widget.results['calculation_type'] ?? 'motor').toString();
  bool get _isFeeder => _calcType == 'feeder';
  bool get _isVoltageDrop => _calcType == 'voltage_drop';

  @override
  void initState() {
    super.initState();
    _generateAIProcedure();
  }

  Widget _buildVoltageDropCard() {
    final dropVolts =
        (widget.results['voltage_drop_volts'] as num?)?.toDouble() ?? 0;
    final dropPercent =
        (widget.results['voltage_drop_percent'] as num?)?.toDouble() ?? 0;
    final allowable =
        (widget.results['allowable_percent'] as num?)?.toDouble() ?? 3.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.voltageDropGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'VOLTAGE DROP',
                style: GoogleFonts.shareTechMono(
                  fontSize: 12,
                  color: Colors.white70,
                  letterSpacing: 2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'FPN 210.19 / 215.2',
                  style: GoogleFonts.shareTechMono(
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMotorStat('${widget.voltage}', 'Supply V'),
              const SizedBox(width: 24),
              _buildMotorStat('${widget.phase}', 'Phases'),
              const SizedBox(width: 24),
              _buildMotorStat(
                '${(widget.results['load_current'] ?? 0).toStringAsFixed(1)}',
                'Amps',
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Voltage Drop',
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    '${dropVolts.toStringAsFixed(2)} V',
                    style: GoogleFonts.shareTechMono(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Percent vs Limit',
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    '${dropPercent.toStringAsFixed(2)}% / ${allowable.toStringAsFixed(1)}%',
                    style: GoogleFonts.shareTechMono(
                      fontSize: 18,
                      color: dropPercent <= allowable
                          ? Colors.lightGreenAccent
                          : Colors.orangeAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _generateAIProcedure() async {
    if (_isVoltageDrop) {
      final necEdition = context.read<SettingsProvider>().settings.necEdition;
      setState(() {
        _aiProcedure = _buildVoltageDropProcedureMarkdown(necEdition);
        _isGenerating = false;
      });
      return;
    }

    setState(() => _isGenerating = true);

    final motorData = {
      'hp': widget.hp,
      'voltage': widget.voltage,
      'phase': widget.phase,
      'flc': widget.results['flc'],
      'wire_size': widget.results['wire_size'],
      'breaker_size': widget.results['breaker_size'],
      'conduit_size': widget.results['conduit_size'],
      'ground_wire': widget.results['ground_wire'],
      'material': widget.results['material'] ?? 'Copper',
      'insulation_type': widget.results['insulation_type'] ?? 'THHN',
      'conduit_type': widget.results['conduit_type'] ?? 'EMT',
    };

    final procedure = await FirebaseService().generateAIProcedure(motorData);

    if (mounted) {
      setState(() {
        _aiProcedure = procedure;
        _isGenerating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'TECHNICAL REPORT',
          style: GoogleFonts.shareTechMono(
            fontSize: 18,
            color: AppColors.electricOrange,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: AppColors.electricOrange,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: AppColors.textSecondary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Export function coming soon',
                    style: GoogleFonts.roboto(),
                  ),
                  backgroundColor: AppColors.secondaryDark,
                ),
              );
            },
          ),
        ],
      ),
      body: BackgroundContainer(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Compliance Header
              _buildComplianceHeader()
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: -0.1, end: 0),
              const SizedBox(height: 20),
              // Info Card (Motor / Feeder / Voltage Drop)
              (_isVoltageDrop
                      ? _buildVoltageDropCard()
                      : _isFeeder
                      ? _buildFeederInfoCard()
                      : _buildMotorInfoCard())
                  .animate()
                  .fadeIn(delay: 100.ms, duration: 400.ms),
              const SizedBox(height: 20),
              // Quick Specs Grid
              _buildQuickSpecsGrid().animate().fadeIn(
                delay: 200.ms,
                duration: 400.ms,
              ),
              const SizedBox(height: 24),
              // Procedure Section
              _buildSectionTitle(
                'PROCEDURE AND REGULATIONS',
              ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
              const SizedBox(height: 12),
              _isGenerating
                  ? _buildLoadingProcedure()
                  : _buildProcedureCard(
                      settings.necEdition,
                    ).animate().fadeIn(delay: 350.ms, duration: 400.ms),
              const SizedBox(height: 24),
              _buildSectionTitle(
                'REFERENCES NEC/NFPA 2023 & NFPA 70E',
              ).animate().fadeIn(delay: 350.ms, duration: 400.ms),
              const SizedBox(height: 12),
              _buildNECReferences().animate().fadeIn(
                delay: 375.ms,
                duration: 400.ms,
              ),
              const SizedBox(height: 24),
              // Calculation Details
              _buildSectionTitle(
                'CALCS. DETAILS',
              ).animate().fadeIn(delay: 400.ms, duration: 400.ms),
              const SizedBox(height: 12),
              _buildCalculationDetails().animate().fadeIn(
                delay: 450.ms,
                duration: 400.ms,
              ),
              const SizedBox(height: 30),
              // Export Button
              _buildExportButton(context, settings)
                  .animate()
                  .fadeIn(delay: 500.ms, duration: 400.ms)
                  .slideY(begin: 0.2, end: 0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComplianceHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.success),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Design compliant with NEC 2023 & NFPA 70E',
                  style: GoogleFonts.roboto(
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Calcs. and Safety according to current regulations',
                  style: GoogleFonts.roboto(
                    color: AppColors.success.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingProcedure() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.secondaryDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.electricOrange),
          ),
          const SizedBox(height: 16),
          Text(
            'Generating procedures with AI...',
            style: GoogleFonts.roboto(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMotorInfoCard() {
    final flc = widget.results['flc'] as double;
    final requiredAmpacity = widget.results['required_ampacity'] as double;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.motorGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'MOTOR',
                style: GoogleFonts.shareTechMono(
                  fontSize: 12,
                  color: Colors.white70,
                  letterSpacing: 2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'ART. 430',
                  style: GoogleFonts.shareTechMono(
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMotorStat(
                widget.hp.toStringAsFixed(
                  widget.hp.truncateToDouble() == widget.hp ? 0 : 1,
                ),
                'HP',
              ),
              const SizedBox(width: 24),
              _buildMotorStat('${widget.voltage}', 'V'),
              const SizedBox(width: 24),
              _buildMotorStat('${widget.phase}', 'Phases'),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FLC (Table 430.250)',
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    '${flc.toStringAsFixed(1)} A',
                    style: GoogleFonts.shareTechMono(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Req. Ampacity (125%)',
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    '${requiredAmpacity.toStringAsFixed(1)} A',
                    style: GoogleFonts.shareTechMono(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeederInfoCard() {
    final baseAmps = widget.results['base_amps'] as double;
    final requiredAmpacity = widget.results['required_ampacity'] as double;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.feederGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'FEEDER',
                style: GoogleFonts.shareTechMono(
                  fontSize: 12,
                  color: Colors.white70,
                  letterSpacing: 2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'ART. 215 / 220',
                  style: GoogleFonts.shareTechMono(
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMotorStat('${widget.voltage}', 'V'),
              const SizedBox(width: 24),
              _buildMotorStat('${widget.phase}', 'Phases'),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Base Load',
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    '${baseAmps.toStringAsFixed(1)} A',
                    style: GoogleFonts.shareTechMono(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Req. Ampacity',
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    '${requiredAmpacity.toStringAsFixed(1)} A',
                    style: GoogleFonts.shareTechMono(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMotorStat(String value, String unit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: GoogleFonts.shareTechMono(
            fontSize: 32,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          unit,
          style: GoogleFonts.roboto(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildQuickSpecsGrid() {
    if (_isVoltageDrop) {
      return _buildVoltageDropSpecs();
    }

    final isFeeder = _isFeeder;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.6, // Adjusted ratio to avoid text overflow
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildSpecCard(
          'Conductor',
          widget.results['wire_size'] ?? 'N/A',
          Icons.electrical_services,
          AppColors.electricCyan,
        ),
        if (isFeeder)
          _buildSpecCard(
            'Neutral',
            widget.results['neutral_size'] ?? 'N/A',
            Icons.power,
            AppColors.electricCyan,
          ),
        if (!_isVoltageDrop)
          _buildSpecCard(
            'Protection',
            widget.results['breaker_size'] ?? 'N/A',
            Icons.settings_input_component,
            AppColors.electricYellow,
          ),
        _buildSpecCard(
          'Conduit',
          widget.results['conduit_size'] ?? 'N/A',
          Icons.adjust,
          AppColors.electricPurple,
        ),
        _buildSpecCard(
          'Ground (EGC)',
          widget.results['ground_wire'] ?? 'N/A',
          Icons.electric_bolt,
          AppColors.success,
        ),
        if (isFeeder)
          _buildSpecCard(
            'Config',
            widget.results['conductor_config'] ?? 'N/A',
            Icons.account_tree,
            AppColors.textSecondary,
          ),
      ],
    );
  }

  Widget _buildVoltageDropSpecs() {
    final dropVolts =
        (widget.results['voltage_drop_volts'] as num?)?.toDouble() ?? 0;
    final dropPercent =
        (widget.results['voltage_drop_percent'] as num?)?.toDouble() ?? 0;
    final allowable =
        (widget.results['allowable_percent'] as num?)?.toDouble() ?? 3;
    final supply = widget.results['supply_voltage'] ?? widget.voltage;
    final loadVoltage =
        (widget.results['load_voltage'] as num?)?.toDouble() ?? supply;

    final specs = [
      _buildSpecCard(
        'Drop Percent',
        '${dropPercent.toStringAsFixed(2)}% (≤ ${allowable.toStringAsFixed(1)}%)',
        Icons.percent,
        dropPercent <= allowable ? AppColors.success : AppColors.warning,
      ),
      _buildSpecCard(
        'Voltage Loss',
        '${dropVolts.toStringAsFixed(2)} V (Load: ${loadVoltage.toStringAsFixed(1)}V)',
        Icons.trending_down,
        AppColors.electricPurple,
      ),
      _buildSpecCard(
        'Run Length',
        widget.results['length_display'] ?? 'N/A',
        Icons.straighten,
        AppColors.textSecondary,
      ),
      _buildSpecCard(
        'Load Current',
        '${(widget.results['load_current'] ?? 0).toStringAsFixed(1)} A',
        Icons.bolt,
        AppColors.electricCyan,
      ),
      _buildSpecCard(
        'Status',
        widget.results['status'] ?? 'N/A',
        (widget.results['status'] == 'PASS')
            ? Icons.check_circle
            : Icons.warning,
        widget.results['status'] == 'PASS'
            ? AppColors.success
            : AppColors.warning,
      ),
      _buildSpecCard(
        'Config',
        widget.results['conductor_config'] ?? 'N/A',
        Icons.account_tree,
        AppColors.textSecondary,
      ),
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.4,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: specs,
    );
  }

  Widget _buildSpecCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.secondaryDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                title,
                style: GoogleFonts.roboto(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.shareTechMono(
              fontSize: 13,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.shareTechMono(
        fontSize: 14,
        color: AppColors.textSecondary,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildProcedureCard(String necEdition) {
    final procedure = widget.results['calculation_type'] == 'feeder'
        ? _buildFeederProcedureMarkdown(necEdition)
        : _buildProcedureMarkdown(necEdition);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondaryDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: MarkdownBody(
        data: procedure,
        styleSheet: MarkdownStyleSheet(
          p: GoogleFonts.roboto(
            fontSize: 14,
            color: AppColors.textSecondary,
            height: 1.5,
          ),
          h2: GoogleFonts.shareTechMono(
            fontSize: 16,
            color: AppColors.electricOrange,
            fontWeight: FontWeight.bold,
          ),
          strong: GoogleFonts.roboto(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
          listBullet: GoogleFonts.roboto(color: AppColors.electricOrange),
          blockquote: GoogleFonts.roboto(
            fontSize: 13,
            color: AppColors.electricYellow,
            fontStyle: FontStyle.italic,
          ),
          blockquoteDecoration: BoxDecoration(
            color: AppColors.electricYellow.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.electricYellow.withOpacity(0.3),
            ),
          ),
          blockquotePadding: const EdgeInsets.all(12),
          horizontalRuleDecoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.tertiaryDark.withOpacity(0.5)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNECReferences() {
    if (_isFeeder) {
      return _buildFeederReferences();
    }

    if (_isVoltageDrop) {
      return _buildVoltageDropReferences();
    }

    final flc = widget.results['flc'] as double;
    final requiredAmpacity = widget.results['required_ampacity'] as double;
    final breakerAmps = (flc * 2.5).ceil();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondaryDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.electricOrange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Articles Section
          _buildReferenceSection('Applicable Articles', [
            _ReferenceItem(
              code: 'Art. 430.250',
              title: 'Full-Load Currents (FLC)',
              description:
                  'Motor ${widget.hp}HP @ ${widget.voltage}V = ${flc.toStringAsFixed(1)}A',
            ),
            _ReferenceItem(
              code: 'Art. 430.22',
              title: 'Branch-Circuit Conductors',
              description:
                  'Ampacity ≥ 125% of FLC = ${requiredAmpacity.toStringAsFixed(1)}A',
            ),
            _ReferenceItem(
              code: 'Art. 430.52',
              title: 'Branch-Circuit Protection',
              description: 'Breaker ≤ 250% of FLC ≈ ${breakerAmps}A',
            ),
            _ReferenceItem(
              code: 'Art. 250.122',
              title: 'Equipment Grounding Conductor',
              description: 'EGC per circuit conductor size',
            ),
          ]),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),

          // Tables Section
          _buildReferenceSection('Tables Used', [
            _ReferenceItem(
              code: 'Table 430.250',
              title: 'Full-Load Currents - AC Motors',
              description: 'For three-phase motors per HP and voltage',
            ),
            _ReferenceItem(
              code: 'Table 310.16',
              title: 'Conductor Ampacities',
              description: widget.results['material'] == 'Copper'
                  ? 'Copper ${widget.results['insulation_type']}, 75°C column'
                  : 'Aluminum ${widget.results['insulation_type']}, 75°C column',
            ),
            _ReferenceItem(
              code: 'Table 250.122',
              title: 'Equipment Grounding Conductor Size',
              description: 'Per circuit breaker size',
            ),
          ]),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),

          // Formulas Section
          _buildReferenceSection('Calculation Formulas', [
            _ReferenceItem(
              code: 'Required Ampacity',
              title: 'FLC × 1.25',
              description:
                  '${flc.toStringAsFixed(1)}A × 1.25 = ${requiredAmpacity.toStringAsFixed(1)}A',
            ),
            _ReferenceItem(
              code: 'Maximum Breaker',
              title: 'FLC × 2.5',
              description:
                  '${flc.toStringAsFixed(1)}A × 2.5 = ${breakerAmps}A → ${widget.results['breaker_size']}A (standard)',
            ),
          ]),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),

          // NFPA 70E Safety Section
          _buildReferenceSection('Electrical Safety (NFPA 70E)', [
            _ReferenceItem(
              code: 'Art. 130.2',
              title: 'Work on Energized Equipment',
              description: 'Verify absence of voltage before work',
            ),
            _ReferenceItem(
              code: 'Art. 130.7',
              title: 'Personal Protective Equipment (PPE)',
              description: 'Arc flash PPE per electrical risk level',
            ),
            _ReferenceItem(
              code: 'Art. 120.5',
              title: 'Lockout/Tagout (LOTO)',
              description: 'Hazardous energy control procedure',
            ),
            _ReferenceItem(
              code: 'Table 130.7(C)',
              title: 'Arc Flash Risk',
              description: 'PPE category per task and voltage',
            ),
          ]),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),

          // Additional Notes
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.electricYellow.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.electricYellow.withOpacity(0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: AppColors.electricYellow,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Additional Notes',
                      style: GoogleFonts.shareTechMono(
                        fontSize: 12,
                        color: AppColors.electricYellow,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '• Selected materials: ${widget.results['material'] ?? 'Copper'}, ${widget.results['insulation_type'] ?? 'THHN'}\n'
                  '• Conduit type: ${widget.results['conduit_type'] ?? 'EMT'}\n'
                  '• References: NEC 2023, NFPA 70E (Electrical Safety)',
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeederReferences() {
    final baseAmps = widget.results['base_amps'] as double;
    final requiredAmpacity = widget.results['required_ampacity'] as double;
    final demandFactor = widget.results['demand_factor'] as double;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondaryDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.electricOrange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Articles Section
          _buildReferenceSection('Applicable Articles', [
            _ReferenceItem(
              code: 'Art. 215.2(A)(1)',
              title: 'Minimum Rating and Size',
              description:
                  'Feeder conductors shall have an ampacity not less than required to supply the load.',
            ),
            _ReferenceItem(
              code: 'Art. 220.40',
              title: 'General Lighting & Receptacles',
              description:
                  'Calculated load shall not be less than the sum of the loads computed in accordance with this article.',
            ),
            _ReferenceItem(
              code: 'Art. 215.3',
              title: 'Overcurrent Protection',
              description:
                  'Feeders shall be protected against overcurrent in accordance with Part I of Article 240.',
            ),
          ]),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),

          // Tables Section
          _buildReferenceSection('Tables Used', [
            _ReferenceItem(
              code: 'Table 310.16',
              title: 'Conductor Ampacities',
              description: widget.results['material'] == 'Copper'
                  ? 'Copper ${widget.results['insulation_type']}, 75°C column'
                  : 'Aluminum ${widget.results['insulation_type']}, 75°C column',
            ),
            _ReferenceItem(
              code: 'Table 250.122',
              title: 'Equipment Grounding Conductor Size',
              description: 'Per circuit breaker size',
            ),
          ]),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),

          // Formulas Section
          _buildReferenceSection('Calculation Formulas', [
            _ReferenceItem(
              code: 'Base Load',
              title: 'kVA to Amps',
              description: 'Base Amps = ${baseAmps.toStringAsFixed(1)}A',
            ),
            _ReferenceItem(
              code: 'Required Ampacity',
              title: 'Demand × Continuous Multiplier',
              description:
                  '${baseAmps.toStringAsFixed(1)}A × $demandFactor × Multiplier = ${requiredAmpacity.toStringAsFixed(1)}A',
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildReferenceSection(String title, List<_ReferenceItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.shareTechMono(
            fontSize: 13,
            color: AppColors.electricOrange,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((item) => _buildReferenceItem(item)),
      ],
    );
  }

  Widget _buildReferenceItem(_ReferenceItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.electricCyan.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              item.code,
              style: GoogleFonts.shareTechMono(
                fontSize: 10,
                color: AppColors.electricCyan,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.description,
                  style: GoogleFonts.roboto(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculationDetails() {
    final calculations =
        widget.results['calculations'] as Map<String, dynamic>?;
    final evaluation =
        widget.results['evaluation_table'] as List<dynamic>? ?? const [];

    if (calculations == null && evaluation.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondaryDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (calculations != null) ...[
            _buildDetailRow('FLC Source', calculations['flc_source'] ?? 'N/A'),
            if (calculations['ampacity_factor'] != null)
              _buildDetailRow(
                'Ampacity Factor',
                calculations['ampacity_factor'] ?? 'N/A',
              ),
            if (calculations['breaker_factor'] != null)
              _buildDetailRow(
                'Breaker Factor',
                calculations['breaker_factor'] ?? 'N/A',
              ),
            _buildDetailRow(
              'Conductor Source',
              calculations['wire_source'] ?? 'N/A',
            ),
            _buildDetailRow(
              'Ground Source',
              calculations['ground_source'] ?? 'N/A',
              isLast: evaluation.isEmpty,
            ),
          ],
          if (evaluation.isNotEmpty) ...[
            if (calculations != null) const SizedBox(height: 16),
            Text(
              'Voltage Drop Evaluation',
              style: GoogleFonts.shareTechMono(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            _buildEvaluationTable(evaluation),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isLast = false}) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.shareTechMono(
                  fontSize: 12,
                  color: AppColors.electricCyan,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(color: AppColors.tertiaryDark.withOpacity(0.3), height: 1),
      ],
    );
  }

  Widget _buildExportButton(BuildContext context, UserSettings settings) {
    return SizedBox(
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _isExporting
            ? null
            : () => _exportReportAction(context, settings),
        icon: _isExporting
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.picture_as_pdf),
        label: Text(
          _isExporting
              ? 'GENERATING...'
              : (widget.project != null
                    ? 'SAVE TO PROJECT & EXPORT'
                    : 'EXPORT PDF'),
          style: GoogleFonts.shareTechMono(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: widget.project != null
              ? AppColors.electricOrange.withOpacity(0.2)
              : AppColors.secondaryDark,
          foregroundColor: widget.project != null
              ? AppColors.electricOrange
              : AppColors.textPrimary,
          side: const BorderSide(color: AppColors.electricOrange),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  Future<void> _exportReportAction(
    BuildContext context,
    UserSettings settings,
  ) async {
    setState(() => _isExporting = true);

    try {
      // First, if there is a project, save the calculation
      if (widget.project != null) {
        final provider = context.read<ProjectProvider>();

        // Prepare inputs map
        final inputs = <String, dynamic>{
          'hp': widget.hp,
          'voltage': widget.voltage,
          'phase': widget.phase,
        };

        if (widget.results.containsKey('input_load_value')) {
          inputs['load_value'] = widget.results['input_load_value'];
        }
        if (widget.results.containsKey('length_value')) {
          inputs['length_value'] = widget.results['length_value'];
        }

        await provider.createProjectCalculation(
          projectId: widget.project!.id,
          calcType: _calcType,
          inputs: inputs,
          results: widget.results,
          status: widget.results['status'],
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Calculation saved to project!'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }

      // Then generate and share PDF
      if (_isFeeder) {
        final baseAmps = widget.results['base_amps'] as double;
        final phaseFactor = widget.phase == 3 ? 1.732 : 1.0;
        final kva = (baseAmps * widget.voltage * phaseFactor) / 1000.0;

        await PdfService.generateFeederReport(
          loadKva: kva,
          voltage: widget.voltage,
          phase: widget.phase,
          results: widget.results,
          necEdition: settings.necEdition,
          procedureMarkdown:
              _aiProcedure ??
              _buildFeederProcedureMarkdown(settings.necEdition),
        );
      } else if (_isVoltageDrop) {
        await PdfService.generateVoltageDropReport(
          inputValue: widget.results['input_load_value'] ?? widget.hp,
          inputType: widget.results['input_load_type'] ?? 'current',
          voltage: widget.voltage,
          phase: widget.phase,
          results: widget.results,
          necEdition: settings.necEdition,
          procedureMarkdown:
              _aiProcedure ??
              _buildVoltageDropProcedureMarkdown(settings.necEdition),
        );
      } else {
        await PdfService.generateAndShareReport(
          hp: widget.hp,
          voltage: widget.voltage,
          phase: widget.phase,
          results: widget.results,
          necEdition: settings.necEdition,
          procedureMarkdown:
              _aiProcedure ?? _buildProcedureMarkdown(settings.necEdition),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate PDF: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  String _buildFeederProcedureMarkdown(String necEdition) {
    return '''
## FEEDER INSTALLATION PROCEDURE

### 1. Pre-Installation Verification
- Verify load calculations match panel schedule
- Confirm supply system supports the calculated load
- Verify ${widget.voltage}V system voltage and phase configuration

### 2. Circuit Calculation
- Base Load: ${widget.results['base_amps']?.toStringAsFixed(1)}A
- Required Ampacity: ${widget.results['required_ampacity']?.toStringAsFixed(1)}A
- Selected Conductor: ${widget.results['wire_size']}

### 3. Circuit Protection
- Feeder Breaker: ${widget.results['breaker_size']} (Art. 215.3)
- Verify coordination with downstream branch protection

### 4. Conductor Installation
- Install ${widget.results['wire_size']} conductors
- Conduit: ${widget.results['conduit_size']} minimum
- Ground wire: ${widget.results['ground_wire']} (Table 250.122)

### 5. Final Inspection
- Torque all connections to manufacturer specifications
- Verify proper phasing and color coding
- Ensure equipment grounding conductor is properly bonded

> **NOTE:** Follow all NFPA 70E safety guidelines. Lockout/Tagout before starting work.
''';
  }

  String _buildProcedureMarkdown(String necEdition) {
    final flc = widget.results['flc'] as double? ?? 0.0;
    final requiredAmpacity =
        widget.results['required_ampacity'] as double? ?? 0.0;
    return _aiProcedure ??
        '''
## Installation Procedure ($necEdition)

1. **Power Supply Verification:** Ensure a ${widget.voltage}V ${widget.phase == 3 ? 'three-phase' : 'single-phase'} supply. The full-load current (FLC) is ${flc.toStringAsFixed(1)}A per Table 430.250.

2. **Conductors:** Install ${widget.results['wire_size']} conductors. This meets the 125% of load (${requiredAmpacity}A) required by Art. 430.22.

3. **Protection:** Install a ${widget.results['breaker_size']} circuit breaker (Art. 430.52).

4. **Grounding:** Use a ${widget.results['ground_wire']} equipment grounding conductor (Table 250.122).

5. **Raceway:** Use minimum ${widget.results['conduit_size']} conduit.

**Safety (NFPA 70E):**
- **LOTO:** Follow Lockout/Tagout procedures before working on the equipment (Art. 120.5)
- **PPE:** Use appropriate personal protective equipment per risk category (Table 130.7(C))
- **Verification:** Confirm absence of voltage before starting work (Art. 130.2)
- **Arc Flash:** Evaluate arc flash risk for voltages >50V

> **NOTE:** Verify that motor and breaker terminals are rated for 75°C to maintain validity of selected cable ampacity.
''';
  }

  String _buildVoltageDropProcedureMarkdown(String necEdition) {
    final dropPercent =
        (widget.results['voltage_drop_percent'] as num?)?.toDouble() ?? 0;
    final allowable =
        (widget.results['allowable_percent'] as num?)?.toDouble() ?? 3;
    final length = widget.results['length_display'] ?? '--';
    final conductor = widget.results['wire_size'] ?? 'N/A';
    final conduit = widget.results['conduit_type'] ?? 'EMT';

    return '''
## Voltage Drop Validation ($necEdition)

1. **Confirm Parameters** – Load current ${(widget.results['load_current'] ?? 0).toStringAsFixed(1)}A, length $length, supply ${widget.voltage}V ${widget.phase == 3 ? '3Ø' : '1Ø'}.
2. **Conductor Selection** – Install $conductor inside $conduit. Actual drop ${dropPercent.toStringAsFixed(2)}% vs limit ${allowable.toStringAsFixed(1)}%.
3. **Field Verification** – Measure end-to-end voltage under load and record readings per NEC FPN 210.19(A) & 215.2(A)(3).
4. **Termination & Torque** – Inspect lugs rated for conductor ampacity/temperature (Art. 110.14) and torque to manufacturer specs.
5. **Documentation** – Archive voltage-drop calculations within commissioning package for AHJ review.

> **NOTE:** Total feeder + branch drop should remain ≤5% to minimize equipment overheating and nuisance trips.
''';
  }

  Widget _buildVoltageDropReferences() {
    final dropPercent =
        (widget.results['voltage_drop_percent'] as num?)?.toDouble() ?? 0;
    final allowable =
        (widget.results['allowable_percent'] as num?)?.toDouble() ?? 3;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondaryDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.electricPurple.withOpacity(0.3)),
      ),
      child: _buildReferenceSection('Voltage Drop References', [
        _ReferenceItem(
          code: 'FPN 210.19(A)',
          title: 'Branch Circuit Guidance',
          description: 'Limit drop to 3% on individual branch circuits.',
        ),
        _ReferenceItem(
          code: 'FPN 215.2(A)(3)',
          title: 'Feeder + Branch Total',
          description: 'Combined drop should not exceed 5% at design load.',
        ),
        _ReferenceItem(
          code: 'Chapter 9, Table 8',
          title: 'Conductor Constants',
          description: 'K constants used for copper/aluminum resistance.',
        ),
        _ReferenceItem(
          code: 'Result',
          title: 'Calculated Drop',
          description:
              '${dropPercent.toStringAsFixed(2)}% vs ${allowable.toStringAsFixed(1)}% (${widget.results['status'] ?? 'N/A'}).',
        ),
        _ReferenceItem(
          code: 'NFPA 70E 130.2',
          title: 'Verification',
          description: 'De-energize/test before modifying conductors.',
        ),
      ]),
    );
  }

  Widget _buildEvaluationTable(List<dynamic> rows) {
    final allowable =
        (widget.results['allowable_percent'] as num?)?.toDouble() ?? 3;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryDark.withOpacity(0.4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.tertiaryDark.withOpacity(0.4)),
      ),
      child: Column(
        children: rows.map((entry) {
          final map = entry as Map<String, dynamic>;
          final drop = (map['voltage_drop'] as num?)?.toDouble();
          final percent = (map['percent'] as num?)?.toDouble() ?? 0;
          final pass = percent <= allowable;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  map['size']?.toString() ?? 'N/A',
                  style: GoogleFonts.shareTechMono(
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  drop == null ? '--' : '${drop.toStringAsFixed(2)} V',
                  style: GoogleFonts.roboto(color: AppColors.textSecondary),
                ),
                Text(
                  '${percent.toStringAsFixed(2)}%',
                  style: GoogleFonts.shareTechMono(
                    color: pass ? AppColors.success : AppColors.warning,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Data class for NEC reference items
class _ReferenceItem {
  final String code;
  final String title;
  final String description;

  const _ReferenceItem({
    required this.code,
    required this.title,
    required this.description,
  });
}
