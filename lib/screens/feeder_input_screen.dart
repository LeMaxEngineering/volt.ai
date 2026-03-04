import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../core/constants.dart';
import '../providers/settings_provider.dart';
import '../widgets/background_container.dart';
import '../utils/nec_calculator.dart';
import 'camera_scan_screen.dart';
import 'results_screen.dart';

import '../models/project.dart';

class FeederInputScreen extends StatefulWidget {
  final ProjectRecord? project;

  const FeederInputScreen({super.key, this.project});

  @override
  State<FeederInputScreen> createState() => _FeederInputScreenState();
}

class _FeederInputScreenState extends State<FeederInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _kvaController = TextEditingController();

  int _selectedVoltage = 460;
  int _selectedPhase = 3;
  String _selectedCategory = 'general';
  bool _isContinuous = true;
  String _selectedInsulation = 'THHN';
  String _selectedConduit = 'EMT';
  bool _isLoading = false;

  @override
  void dispose() {
    _kvaController.dispose();
    super.dispose();
  }

  void _onCalculate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final settings = context.read<SettingsProvider>().settings;
    final kva = double.parse(_kvaController.text);

    final result = NECCalculator.calculateFeederCircuit(
      loadKva: kva,
      voltage: _selectedVoltage,
      phase: _selectedPhase,
      isContinuous: _isContinuous,
      demandCategory: _selectedCategory,
      material: settings.conductorMaterial,
      insulationType: _selectedInsulation,
      conduitType: _selectedConduit,
    );

    await Future.delayed(const Duration(milliseconds: 500));

    if (mounted) {
      setState(() => _isLoading = false);

      if (result.containsKey('error')) {
        _showErrorDialog(result['error']);
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResultsScreen(
              hp: kva, // Passed for legacy UI layout in ResultsScreen
              voltage: _selectedVoltage,
              phase: _selectedPhase,
              results: {...result, 'calculation_type': 'feeder'},
              project: widget.project,
            ),
          ),
        );
      }
    }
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
              'Error',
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
              style: GoogleFonts.shareTechMono(color: AppColors.electricCyan),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'FEEDER CALCULATION',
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
      ),
      body: BackgroundContainer(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildInputMethodSelector()
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: -0.1, end: 0),
                  const SizedBox(height: 24),
                  _buildSectionTitle(
                    'TOTAL LOAD',
                  ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
                  const SizedBox(height: 12),
                  _buildKVAInput().animate().fadeIn(
                    delay: 150.ms,
                    duration: 400.ms,
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle(
                    'LOAD CHARACTERISTICS',
                  ).animate().fadeIn(delay: 180.ms, duration: 400.ms),
                  const SizedBox(height: 12),
                  _buildLoadCharacteristics().animate().fadeIn(
                    delay: 200.ms,
                    duration: 400.ms,
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle(
                    'VOLTAGE',
                  ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                  const SizedBox(height: 12),
                  _buildVoltageSelector().animate().fadeIn(
                    delay: 250.ms,
                    duration: 400.ms,
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle(
                    'PHASES',
                  ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
                  const SizedBox(height: 12),
                  _buildPhaseSelector().animate().fadeIn(
                    delay: 350.ms,
                    duration: 400.ms,
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle(
                    'INSULATION TYPE',
                  ).animate().fadeIn(delay: 400.ms, duration: 400.ms),
                  const SizedBox(height: 12),
                  _buildInsulationSelector().animate().fadeIn(
                    delay: 450.ms,
                    duration: 400.ms,
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle(
                    'CONDUIT TYPE',
                  ).animate().fadeIn(delay: 500.ms, duration: 400.ms),
                  const SizedBox(height: 12),
                  _buildConduitSelector().animate().fadeIn(
                    delay: 550.ms,
                    duration: 400.ms,
                  ),
                  const SizedBox(height: 40),

                  _buildCalculateButton()
                      .animate()
                      .fadeIn(delay: 600.ms, duration: 400.ms)
                      .slideY(begin: 0.2, end: 0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputMethodSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.transparent),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildMethodButton(
              icon: Icons.edit,
              label: 'MANUAL',
              isSelected: true,
              onTap: () {},
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildMethodButton(
              icon: Icons.camera_alt,
              label: 'AI SCAN',
              isSelected: false,
              onTap: () async {
                final result = await Navigator.push<Map<String, dynamic>>(
                  context,
                  MaterialPageRoute(builder: (_) => const CameraScanScreen()),
                );

                if (result != null && mounted) {
                  setState(() {
                    _kvaController.text = result['kva'] ?? result['hp'] ?? '';
                    _selectedVoltage =
                        int.tryParse(result['voltage'] ?? '460') ?? 460;
                    _selectedPhase = int.tryParse(result['phase'] ?? '3') ?? 3;
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Panel data loaded',
                        style: GoogleFonts.roboto(),
                      ),
                      backgroundColor: Colors.green,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.electricOrange.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.electricOrange : Colors.transparent,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AppColors.electricOrange
                  : AppColors.textSecondary,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.shareTechMono(
                fontSize: 12,
                color: isSelected
                    ? AppColors.electricOrange
                    : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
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

  Widget _buildKVAInput() {
    return TextFormField(
      controller: _kvaController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: GoogleFonts.roboto(color: AppColors.textPrimary, fontSize: 18),
      decoration: InputDecoration(
        hintText: 'E.g. 150.5',
        suffixText: 'kVA',
        suffixStyle: GoogleFonts.shareTechMono(
          color: AppColors.electricOrange,
          fontWeight: FontWeight.bold,
        ),
        prefixIcon: const Icon(Icons.flash_on, color: AppColors.electricOrange),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Enter load in kVA';
        }
        final kva = double.tryParse(value);
        if (kva == null || kva <= 0) {
          return 'Enter a valid positive number';
        }
        return null;
      },
    );
  }

  Widget _buildVoltageSelector() {
    final voltages = AppConstants.voltageOptions;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: voltages.map((voltage) {
        final isSelected = _selectedVoltage == voltage;
        return GestureDetector(
          onTap: () => setState(() => _selectedVoltage = voltage),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.electricOrange.withOpacity(0.2)
                  : AppColors.surfaceLight,
              border: Border.all(
                color: isSelected
                    ? AppColors.electricOrange
                    : Colors.transparent,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${voltage}V',
              style: GoogleFonts.roboto(
                color: isSelected
                    ? AppColors.electricOrange
                    : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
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
        _buildPhaseOption('1 Phase', 1),
        const SizedBox(width: 16),
        _buildPhaseOption('3 Phases', 3),
      ],
    );
  }

  Widget _buildPhaseOption(String title, int value) {
    final isSelected = _selectedPhase == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPhase = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.electricOrange.withOpacity(0.2)
                : AppColors.surfaceLight,
            border: Border.all(
              color: isSelected ? AppColors.electricOrange : Colors.transparent,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(
                value == 1 ? Icons.power_input : Icons.settings_input_component,
                color: isSelected
                    ? AppColors.electricOrange
                    : AppColors.textSecondary,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: GoogleFonts.roboto(
                  color: isSelected
                      ? AppColors.electricOrange
                      : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadCharacteristics() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.transparent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Continuous Load',
                style: GoogleFonts.shareTechMono(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              Switch(
                value: _isContinuous,
                onChanged: (val) => setState(() => _isContinuous = val),
                activeThumbColor: AppColors.electricOrange,
                activeTrackColor: AppColors.electricOrange.withOpacity(0.3),
              ),
            ],
          ),
          const Divider(color: AppColors.tertiaryDark, height: 24),
          Text(
            'Load Category (Optional)',
            style: GoogleFonts.shareTechMono(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedCategory,
            dropdownColor: AppColors.surfaceLight,
            style: GoogleFonts.roboto(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surfaceLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppColors.tertiaryDark,
                  width: 0,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
            items: const [
              DropdownMenuItem(value: 'general', child: Text('General Use')),
              DropdownMenuItem(
                value: 'lighting',
                child: Text('Lighting (Art. 220.12)'),
              ),
              DropdownMenuItem(
                value: 'dwelling',
                child: Text('Dwelling (Art. 220.82)'),
              ),
            ],
            onChanged: (val) =>
                setState(() => _selectedCategory = val ?? 'general'),
          ),
        ],
      ),
    );
  }

  Widget _buildInsulationSelector() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: AppConstants.insulationTypes.map((insulation) {
        final isSelected = _selectedInsulation == insulation;
        return GestureDetector(
          onTap: () => setState(() => _selectedInsulation = insulation),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.electricOrange.withOpacity(0.2)
                  : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? AppColors.electricOrange
                    : Colors.transparent,
              ),
            ),
            child: Text(
              insulation,
              style: GoogleFonts.roboto(
                fontSize: 13,
                color: isSelected
                    ? AppColors.electricCyan
                    : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildConduitSelector() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: AppConstants.conduitTypes.map((conduit) {
        final isSelected = _selectedConduit == conduit;
        return GestureDetector(
          onTap: () => setState(() => _selectedConduit = conduit),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.electricPurple.withOpacity(0.2)
                  : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? AppColors.electricPurple
                    : Colors.transparent,
              ),
            ),
            child: Text(
              conduit,
              style: GoogleFonts.roboto(
                fontSize: 13,
                color: isSelected
                    ? AppColors.electricPurple
                    : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCalculateButton() {
    return SizedBox(
      height: 60,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _onCalculate,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.electricOrange,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.electricOrange.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.calculate, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    'CALCULATE',
                    style: GoogleFonts.shareTechMono(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
