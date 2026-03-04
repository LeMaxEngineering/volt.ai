import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../models/project.dart';
import '../models/user_settings.dart';
import '../providers/settings_provider.dart';
import '../utils/nec_calculator.dart';
import '../widgets/background_container.dart';
import 'scenario_results_screen.dart';

const int _kFreeBranchLimit = 2;

class ScenarioInputScreen extends StatefulWidget {
  const ScenarioInputScreen({super.key, this.project});

  final ProjectRecord? project;

  @override
  State<ScenarioInputScreen> createState() => _ScenarioInputScreenState();
}

class _ScenarioInputScreenState extends State<ScenarioInputScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  int _selectedVoltage = 480;
  int _selectedPhase = 3;
  String _selectedInsulation = 'THHN';
  String _selectedConduit = 'EMT';

  final List<_BranchRow> _branches = [_BranchRow(), _BranchRow()];

  static const List<int> _voltageOptions = [208, 240, 480, 600];
  static const List<String> _insulationOptions = ['THHN', 'XHHW', 'RHW'];
  static const List<String> _conduitOptions = ['EMT', 'PVC', 'IMC', 'RGS'];

  @override
  void dispose() {
    for (final b in _branches) {
      b.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;
    final isPro = settings.isPro;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BackgroundContainer(
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFeederConfig(settings.conductorMaterial),
                        const SizedBox(height: 24),
                        _buildBranchList(isPro),
                        const SizedBox(height: 24),
                        if (!isPro) _buildUpgradeBanner(context),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: _buildCalculateButton(settings),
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
                  'SCENARIO ANALYSIS',
                  style: GoogleFonts.shareTechMono(
                    color: AppColors.electricOrange,
                    fontSize: 16,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  'Multi-motor • Art. 430 / 215',
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),
          _buildProBadge(context.read<SettingsProvider>().isPro),
        ],
      ),
    );
  }

  Widget _buildProBadge(bool isPro) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isPro
            ? AppColors.success.withOpacity(0.15)
            : Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isPro ? AppColors.success : Colors.white24),
      ),
      child: Text(
        isPro ? 'PRO' : 'FREE',
        style: TextStyle(
          color: isPro ? AppColors.success : Colors.white54,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildFeederConfig(String conductorMaterial) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.settings_input_svideo,
                color: AppColors.electricOrange,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                'Feeder Configuration',
                style: GoogleFonts.shareTechMono(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildDropdown<int>(
                  label: 'Voltage',
                  value: _selectedVoltage,
                  items: _voltageOptions,
                  itemLabel: (v) => '${v}V',
                  onChanged: (v) => setState(() => _selectedVoltage = v!),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDropdown<int>(
                  label: 'Phase',
                  value: _selectedPhase,
                  items: const [1, 3],
                  itemLabel: (v) => v == 3 ? '3Ø (Three)' : '1Ø (Single)',
                  onChanged: (v) => setState(() => _selectedPhase = v!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildDropdown<String>(
                  label: 'Insulation',
                  value: _selectedInsulation,
                  items: _insulationOptions,
                  itemLabel: (v) => v,
                  onChanged: (v) => setState(() => _selectedInsulation = v!),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDropdown<String>(
                  label: 'Conduit',
                  value: _selectedConduit,
                  items: _conduitOptions,
                  itemLabel: (v) => v,
                  onChanged: (v) => setState(() => _selectedConduit = v!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Conductor: $conductorMaterial  •  Set in ⚙ Settings',
            style: const TextStyle(color: Colors.white38, fontSize: 11),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildBranchList(bool isPro) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Branch Circuits  (${_branches.length} motors)',
              style: GoogleFonts.shareTechMono(
                color: Colors.white,
                fontSize: 13,
              ),
            ),
            if (!isPro)
              Text(
                '${_branches.length}/$_kFreeBranchLimit free',
                style: const TextStyle(color: Colors.white38, fontSize: 11),
              ),
          ],
        ),
        const SizedBox(height: 10),
        ...List.generate(_branches.length, (i) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildBranchRow(i, _branches[i], isPro),
          );
        }),
        const SizedBox(height: 8),
        _buildAddBranchButton(isPro),
      ],
    );
  }

  Widget _buildBranchRow(int index, _BranchRow branch, bool isPro) {
    final canDelete = _branches.length > 1;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppColors.electricOrange.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: GoogleFonts.shareTechMono(
                      color: AppColors.electricOrange,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Branch Circuit ${index + 1}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const Spacer(),
              if (canDelete)
                GestureDetector(
                  onTap: () => setState(() => _branches.removeAt(index)),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white38,
                    size: 18,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildTextInput(
                  controller: branch.hpController,
                  label: 'Motor HP',
                  hint: 'e.g. 5',
                  suffix: 'HP',
                  validator: (v) {
                    final val = double.tryParse(v ?? '');
                    if (val == null || val <= 0) return 'Required';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: _buildTextInput(
                  controller: branch.distanceController,
                  label: 'Distance',
                  hint: 'e.g. 50',
                  suffix: 'ft',
                  validator: (v) {
                    final val = double.tryParse(v ?? '');
                    if (val == null || val <= 0) return 'Required';
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(
      delay: Duration(milliseconds: index * 60),
      duration: 300.ms,
    );
  }

  Widget _buildAddBranchButton(bool isPro) {
    final atLimit = !isPro && _branches.length >= _kFreeBranchLimit;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: atLimit
            ? () => _showUpgradeSheet(context)
            : () => setState(() => _branches.add(_BranchRow())),
        icon: Icon(
          atLimit ? Icons.lock_outline : Icons.add,
          size: 18,
          color: atLimit ? Colors.white38 : AppColors.electricOrange,
        ),
        label: Text(
          atLimit ? 'Upgrade to add more motors' : 'Add Motor',
          style: TextStyle(
            color: atLimit ? Colors.white38 : AppColors.electricOrange,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: atLimit ? Colors.white12 : AppColors.electricOrange,
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildUpgradeBanner(BuildContext context) {
    return GestureDetector(
      onTap: () => _showUpgradeSheet(context),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.electricOrange.withOpacity(0.15),
              AppColors.electricYellow.withOpacity(0.08),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.electricOrange.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.workspace_premium,
              color: AppColors.electricOrange,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Unlock Volt.AI Pro',
                    style: GoogleFonts.shareTechMono(
                      color: AppColors.electricOrange,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Unlimited motors • PDF reports • Advanced analysis',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.electricOrange),
          ],
        ),
      ).animate().fadeIn(delay: 200.ms),
    );
  }

  Widget _buildCalculateButton(UserSettings settings) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton.icon(
          onPressed: _isLoading ? null : () => _onCalculate(settings),
          icon: _isLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.calculate_outlined),
          label: Text(
            _isLoading ? 'Calculating...' : 'Calculate Scenario',
            style: GoogleFonts.shareTechMono(fontSize: 14),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.electricOrange,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required String Function(T) itemLabel,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 11),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<T>(
          initialValue: value,
          decoration: _inputDecoration(),
          dropdownColor: const Color(0xFF102134),
          style: const TextStyle(color: Colors.white, fontSize: 13),
          items: items
              .map((i) => DropdownMenuItem(value: i, child: Text(itemLabel(i))))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildTextInput({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String suffix,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 11),
        ),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          style: const TextStyle(color: Colors.white, fontSize: 14),
          validator: validator,
          decoration: _inputDecoration(hint: hint, suffix: suffix),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({String? hint, String? suffix}) {
    return InputDecoration(
      hintText: hint,
      suffixText: suffix,
      hintStyle: const TextStyle(color: Colors.white24, fontSize: 12),
      suffixStyle: const TextStyle(color: Colors.white38, fontSize: 12),
      filled: true,
      fillColor: Colors.white.withOpacity(0.06),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.electricOrange),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    );
  }

  void _onCalculate(UserSettings settings) {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final branches = _branches
        .map(
          (b) => {
            'hp': double.parse(b.hpController.text),
            'distance_ft': double.parse(b.distanceController.text),
          },
        )
        .toList();

    final raw = NECCalculator.calculateScenario(
      voltage: _selectedVoltage,
      phase: _selectedPhase,
      material: settings.conductorMaterial,
      branches: branches,
      insulationType: _selectedInsulation,
      conduitType: _selectedConduit,
    );

    setState(() => _isLoading = false);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScenarioResultsScreen(
          raw: raw,
          voltage: _selectedVoltage,
          phase: _selectedPhase,
          material: settings.conductorMaterial,
          necEdition: settings.necEdition,
          project: widget.project,
        ),
      ),
    );
  }

  void _showUpgradeSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _UpgradeSheet(
        onActivate: () async {
          await context.read<SettingsProvider>().activatePro();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Volt.AI Pro activated!'),
                backgroundColor: AppColors.success,
              ),
            );
          }
        },
      ),
    );
  }
}

// ─── Branch row state holder ──────────────────────────────────────────────────

class _BranchRow {
  _BranchRow()
    : hpController = TextEditingController(),
      distanceController = TextEditingController(text: '10');

  final TextEditingController hpController;
  final TextEditingController distanceController;

  void dispose() {
    hpController.dispose();
    distanceController.dispose();
  }
}

// ─── Upgrade bottom sheet ─────────────────────────────────────────────────────

class _UpgradeSheet extends StatelessWidget {
  const _UpgradeSheet({required this.onActivate});

  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0D1B2A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Icon(
            Icons.workspace_premium,
            color: AppColors.electricOrange,
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            'Volt.AI Pro',
            style: GoogleFonts.shareTechMono(
              color: Colors.white,
              fontSize: 22,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Full NEC scenario analysis for professionals',
            style: TextStyle(color: Colors.white54, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          _buildFeatureRow(Icons.bolt, 'Unlimited motors per scenario'),
          _buildFeatureRow(
            Icons.picture_as_pdf,
            'Exportable NEC-compliant PDF report',
          ),
          _buildFeatureRow(Icons.save, 'Save scenarios to project workspace'),
          _buildFeatureRow(Icons.auto_graph, 'Feeder + voltage-drop narrative'),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                onActivate();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricOrange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Activate Pro',
                style: GoogleFonts.shareTechMono(fontSize: 15),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Payment integration coming soon. Activation is free during beta.',
            style: TextStyle(color: Colors.white24, fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: AppColors.electricOrange, size: 18),
          const SizedBox(width: 12),
          Text(
            text,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
