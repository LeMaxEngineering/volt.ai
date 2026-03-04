import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/constants.dart';
import '../providers/settings_provider.dart';
import '../utils/nec_calculator.dart';
import '../widgets/background_container.dart';
import 'results_screen.dart';

import '../models/project.dart';

class VoltageDropInputScreen extends StatefulWidget {
  final ProjectRecord? project;

  const VoltageDropInputScreen({super.key, this.project});

  @override
  State<VoltageDropInputScreen> createState() => _VoltageDropInputScreenState();
}

class _VoltageDropInputScreenState extends State<VoltageDropInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _loadController = TextEditingController(text: '50');
  final _lengthController = TextEditingController(text: '100');
  final _pfController = TextEditingController(text: '0.90');
  final _efficiencyController = TextEditingController(text: '0.95');

  String _selectedLoadType = 'current';
  int _selectedVoltage = 240;
  int _selectedPhase = 1;
  bool _lengthInMeters = false;
  bool _autoSize = true;
  String _selectedConductor = '4';
  double _allowablePercent = 3.0;
  String _selectedInsulation = 'THHN';
  String _selectedConduit = 'EMT';
  bool _isLoading = false;

  @override
  void dispose() {
    _loadController.dispose();
    _lengthController.dispose();
    _pfController.dispose();
    _efficiencyController.dispose();
    super.dispose();
  }

  void _onCalculate() async {
    if (!_formKey.currentState!.validate()) return;

    final settings = context.read<SettingsProvider>().settings;
    final loadValue = double.parse(_loadController.text);
    final lengthValue = double.parse(_lengthController.text);
    final powerFactor = double.tryParse(_pfController.text) ?? 0.9;
    final efficiency = double.tryParse(_efficiencyController.text) ?? 0.95;

    setState(() => _isLoading = true);

    final result = NECCalculator.calculateVoltageDrop(
      loadValue: loadValue,
      loadType: _selectedLoadType,
      voltage: _selectedVoltage,
      phase: _selectedPhase,
      length: lengthValue,
      lengthInMeters: _lengthInMeters,
      material: settings.conductorMaterial,
      insulationType: _selectedInsulation,
      conduitType: _selectedConduit,
      conductorSize: _autoSize ? null : _selectedConductor,
      autoSize: _autoSize,
      allowablePercent: _allowablePercent,
      powerFactor: powerFactor,
      efficiency: efficiency,
    );

    await Future.delayed(const Duration(milliseconds: 400));

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result.containsKey('error')) {
      _showErrorDialog(result['error'] as String);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          hp: loadValue,
          voltage: _selectedVoltage,
          phase: _selectedPhase,
          results: {
            ...result,
            'input_load_value': loadValue,
            'input_load_type': _selectedLoadType,
            'length_value': lengthValue,
            'power_factor': powerFactor,
            'efficiency': efficiency,
          },
          project: widget.project,
        ),
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.secondaryDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.error),
            const SizedBox(width: 12),
            Text(
              'Calculation Error',
              style: GoogleFonts.shareTechMono(color: AppColors.error),
            ),
          ],
        ),
        content: Text(
          message,
          style: GoogleFonts.roboto(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'CLOSE',
              style: GoogleFonts.shareTechMono(color: AppColors.electricOrange),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'VOLTAGE DROP',
          style: GoogleFonts.shareTechMono(
            fontSize: 18,
            color: AppColors.electricPurple,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: AppColors.electricPurple,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BackgroundContainer(
        overlayColor: AppColors.primaryDark.withOpacity(0.82),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeroCard()
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: -0.08, end: 0),
                  const SizedBox(height: 24),
                  _buildSectionTitle('LOAD INPUT')
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: -0.1, end: 0),
                  const SizedBox(height: 12),
                  _buildLoadTypeSelector(),
                  const SizedBox(height: 16),
                  _buildLoadInputField(),
                  const SizedBox(height: 12),
                  _buildAuxiliaryInputs(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('SYSTEM'),
                  const SizedBox(height: 12),
                  _buildVoltageSelector(),
                  const SizedBox(height: 16),
                  _buildPhaseSelector(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('CONDUCTOR PATH'),
                  const SizedBox(height: 12),
                  _buildLengthCard(settings.conductorMaterial)
                      .animate()
                      .fadeIn(delay: 250.ms, duration: 400.ms)
                      .slideY(begin: 0.05, end: 0),
                  const SizedBox(height: 16),
                  _buildAllowableDropCard()
                      .animate()
                      .fadeIn(delay: 280.ms, duration: 400.ms)
                      .slideY(begin: 0.05, end: 0),
                  const SizedBox(height: 24),
                  _buildSectionTitle('CONDUCTOR OPTIONS'),
                  const SizedBox(height: 12),
                  _buildConductorOptions(settings.conductorMaterial)
                      .animate()
                      .fadeIn(delay: 320.ms, duration: 400.ms)
                      .slideY(begin: 0.05, end: 0),
                  const SizedBox(height: 40),
                  _buildCalculateButton()
                      .animate()
                      .fadeIn(delay: 360.ms, duration: 400.ms)
                      .slideY(begin: 0.08, end: 0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.voltageDropGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 20,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.trending_down,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Voltage Drop Analysis',
                      style: GoogleFonts.shareTechMono(
                        fontSize: 18,
                        letterSpacing: 1.2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Size conductors per NEC FPN 210.19 & 215.2 with auto drop verification.',
                      style: GoogleFonts.roboto(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: const [
              _HeroBadge(label: 'Auto AWG sizing'),
              _HeroBadge(label: 'Custom allowable %'),
              _HeroBadge(label: 'Phase-aware calcs'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.shareTechMono(
        fontSize: 12,
        color: AppColors.textSecondary,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildLoadTypeSelector() {
    final types = {'current': 'AMPS', 'kva': 'kVA', 'kw': 'kW', 'hp': 'HP'};

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.secondaryDark.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.tertiaryDark.withOpacity(0.6)),
      ),
      child: Row(
        children: types.entries.map((entry) {
          final selected = entry.key == _selectedLoadType;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedLoadType = entry.key),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.electricPurple.withOpacity(0.25)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected
                        ? AppColors.electricPurple
                        : AppColors.tertiaryDark.withOpacity(0.4),
                  ),
                ),
                child: Text(
                  entry.value,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.shareTechMono(
                    color: selected
                        ? AppColors.electricPurple
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLoadInputField() {
    final label = {
      'current': 'Load Current',
      'kva': 'Total Load (kVA)',
      'kw': 'Active Power (kW)',
      'hp': 'Motor HP',
    }[_selectedLoadType];

    return TextFormField(
      controller: _loadController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: GoogleFonts.roboto(color: AppColors.textPrimary, fontSize: 18),
      decoration: InputDecoration(
        hintText: 'Enter $label',
        prefixIcon: const Icon(Icons.flash_on, color: AppColors.electricPurple),
      ),
      validator: (value) {
        final parsed = double.tryParse(value ?? '');
        if (parsed == null || parsed <= 0) {
          return 'Enter a valid value';
        }
        return null;
      },
    );
  }

  Widget _buildAuxiliaryInputs() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _pfController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Power Factor',
              hintText: '0.90',
              prefixIcon: const Icon(
                Icons.speed,
                color: AppColors.electricPurple,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: _efficiencyController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Efficiency',
              hintText: '0.95',
              prefixIcon: const Icon(
                Icons.bolt,
                color: AppColors.electricPurple,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVoltageSelector() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: AppConstants.voltageOptions.map((voltage) {
        final isSelected = _selectedVoltage == voltage;
        return GestureDetector(
          onTap: () => setState(() => _selectedVoltage = voltage),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.electricPurple.withOpacity(0.25)
                  : AppColors.secondaryDark.withOpacity(0.7),
              border: Border.all(
                color: isSelected
                    ? AppColors.electricPurple
                    : AppColors.tertiaryDark.withOpacity(0.5),
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${voltage}V',
              style: GoogleFonts.roboto(
                color: isSelected
                    ? AppColors.electricPurple
                    : AppColors.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPhaseSelector() {
    return Row(
      children: [
        _buildPhaseChip('Single Phase', 1),
        const SizedBox(width: 12),
        _buildPhaseChip('Three Phase', 3),
      ],
    );
  }

  Widget _buildPhaseChip(String label, int value) {
    final selected = _selectedPhase == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPhase = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.electricPurple.withOpacity(0.25)
                : AppColors.secondaryDark.withOpacity(0.7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppColors.electricPurple
                  : AppColors.tertiaryDark.withOpacity(0.5),
            ),
          ),
          child: Column(
            children: [
              Icon(
                value == 1 ? Icons.radio_button_checked : Icons.blur_circular,
                color: selected
                    ? AppColors.electricPurple
                    : AppColors.textSecondary,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.shareTechMono(
                  color: selected
                      ? AppColors.electricPurple
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLengthCard(String material) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.secondaryDark.withOpacity(0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.tertiaryDark.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Conductor Run Length',
            style: GoogleFonts.shareTechMono(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _lengthController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    hintText: _lengthInMeters ? 'Meters' : 'Feet',
                    prefixIcon: const Icon(
                      Icons.straighten,
                      color: AppColors.electricPurple,
                    ),
                  ),
                  validator: (value) {
                    final parsed = double.tryParse(value ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Enter valid length';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Column(
                children: [
                  Switch(
                    value: _lengthInMeters,
                    activeThumbColor: AppColors.electricPurple,
                    onChanged: (value) =>
                        setState(() => _lengthInMeters = value),
                  ),
                  Text(
                    _lengthInMeters ? 'Meters' : 'Feet',
                    style: GoogleFonts.shareTechMono(fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.rule, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Material: $material · Includes round-trip distance',
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAllowableDropCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Allowable Voltage Drop',
                style: GoogleFonts.shareTechMono(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '${_allowablePercent.toStringAsFixed(1)} %',
                style: GoogleFonts.shareTechMono(
                  color: AppColors.electricPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Slider(
            value: _allowablePercent,
            min: 1,
            max: 8,
            divisions: 14,
            activeColor: AppColors.electricPurple,
            label: '${_allowablePercent.toStringAsFixed(1)}%',
            onChanged: (value) => setState(() => _allowablePercent = value),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBadge(
                '3% Branch',
                selected: _allowablePercent == 3.0,
                onTap: () => setState(() => _allowablePercent = 3.0),
              ),
              _buildBadge(
                '5% Feeder',
                selected: _allowablePercent == 5.0,
                onTap: () => setState(() => _allowablePercent = 5.0),
              ),
              _buildBadge(
                'Custom',
                selected: _allowablePercent != 3.0 && _allowablePercent != 5.0,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(
    String label, {
    bool selected = false,
    VoidCallback? onTap,
  }) {
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: selected
            ? AppColors.electricPurple.withOpacity(0.2)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected
              ? AppColors.electricPurple
              : AppColors.tertiaryDark.withOpacity(0.6),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.shareTechMono(
          fontSize: 11,
          color: selected ? AppColors.electricPurple : AppColors.textSecondary,
        ),
      ),
    );

    return GestureDetector(onTap: onTap, child: badge);
  }

  Widget _buildConductorOptions(String material) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile.adaptive(
            value: _autoSize,
            activeColor: AppColors.electricPurple,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Automatically size conductor',
              style: GoogleFonts.shareTechMono(color: AppColors.textSecondary),
            ),
            subtitle: Text(
              _autoSize
                  ? 'Tool will pick the minimum AWG within $_allowablePercent% drop'
                  : 'Evaluate specific conductor',
              style: GoogleFonts.roboto(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            onChanged: (value) => setState(() => _autoSize = value),
          ),
          const SizedBox(height: 12),
          if (!_autoSize)
            DropdownButtonFormField<String>(
              initialValue: _selectedConductor,
              decoration: const InputDecoration(
                labelText: 'Conductor Size (AWG)',
              ),
              dropdownColor: AppColors.secondaryDark,
              items: AppConstants.awgSizes
                  .map(
                    (size) => DropdownMenuItem(value: size, child: Text(size)),
                  )
                  .toList(),
              onChanged: (value) => setState(
                () => _selectedConductor = value ?? _selectedConductor,
              ),
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: AppConstants.insulationTypes.map((type) {
              final selected = _selectedInsulation == type;
              return GestureDetector(
                onTap: () => setState(() => _selectedInsulation = type),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.electricPurple.withOpacity(0.2)
                        : Colors.transparent,
                    border: Border.all(
                      color: selected
                          ? AppColors.electricPurple
                          : AppColors.tertiaryDark.withOpacity(0.4),
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    type,
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      color: selected
                          ? AppColors.electricPurple
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Text(
            'Conduit Type',
            style: GoogleFonts.shareTechMono(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final type = AppConstants.conduitTypes[index];
                final selected = _selectedConduit == type;
                return GestureDetector(
                  onTap: () => setState(() => _selectedConduit = type),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.electricPurple.withOpacity(0.2)
                          : Colors.transparent,
                      border: Border.all(
                        color: selected
                            ? AppColors.electricPurple
                            : AppColors.tertiaryDark.withOpacity(0.4),
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      type,
                      style: GoogleFonts.shareTechMono(
                        fontSize: 12,
                        color: selected
                            ? AppColors.electricPurple
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              },
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemCount: AppConstants.conduitTypes.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculateButton() {
    return SizedBox(
      height: 58,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _onCalculate,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.electricPurple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.trending_down),
                  const SizedBox(width: 10),
                  Text(
                    'RUN VOLTAGE DROP',
                    style: GoogleFonts.shareTechMono(
                      fontSize: 14,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  final String label;

  const _HeroBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: GoogleFonts.shareTechMono(
          color: Colors.white,
          letterSpacing: 0.5,
          fontSize: 11,
        ),
      ),
    );
  }
}
