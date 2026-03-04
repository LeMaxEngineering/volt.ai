import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../core/constants.dart';
import '../widgets/background_container.dart';
import '../providers/settings_provider.dart';
import 'task_selection_screen.dart';

class ConfigurationScreen extends StatefulWidget {
  const ConfigurationScreen({super.key});

  @override
  State<ConfigurationScreen> createState() => _ConfigurationScreenState();
}

class _ConfigurationScreenState extends State<ConfigurationScreen> {
  String _selectedNecEdition = AppConstants.necEditions.first;
  String _selectedMaterial = AppConstants.conductorMaterials.first;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = context.read<SettingsProvider>().settings;
      setState(() {
        _selectedNecEdition = settings.necEdition;
        _selectedMaterial = settings.conductorMaterial;
      });
    });
  }

  void _onContinue() async {
    final settingsProvider = context.read<SettingsProvider>();
    await settingsProvider.updateNecEdition(_selectedNecEdition);
    await settingsProvider.updateConductorMaterial(_selectedMaterial);
    
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const TaskSelectionScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'CONFIGURATION',
          style: GoogleFonts.shareTechMono(
            fontSize: 20,
            color: AppColors.electricOrange,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: BackgroundContainer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // Header Info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.secondaryDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.electricCyan.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.electricCyan,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'These preferences will be saved for future calculations',
                        style: GoogleFonts.roboto(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .slideX(begin: -0.1, end: 0),
              
              const SizedBox(height: 32),
              
              // NEC Edition Selection
              Text(
                'NEC EDITION',
                style: GoogleFonts.shareTechMono(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.5,
                ),
              )
                  .animate()
                  .fadeIn(delay: 100.ms, duration: 400.ms),
              
              const SizedBox(height: 12),
              
              ...AppConstants.necEditions.asMap().entries.map((entry) {
                final index = entry.key;
                final edition = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildSelectionCard(
                    title: edition,
                    subtitle: edition == 'NEC 2023' 
                        ? 'Latest edition' 
                        : 'Previous edition',
                    icon: Icons.menu_book,
                    isSelected: _selectedNecEdition == edition,
                    onTap: () => setState(() => _selectedNecEdition = edition),
                  )
                      .animate()
                      .fadeIn(delay: (150 + index * 100).ms, duration: 400.ms)
                      .slideX(begin: 0.1, end: 0),
                );
              }),
              
              const SizedBox(height: 24),
              
              // Material Selection
              Text(
                'CONDUCTOR MATERIAL',
                style: GoogleFonts.shareTechMono(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.5,
                ),
              )
                  .animate()
                  .fadeIn(delay: 350.ms, duration: 400.ms),
              
              const SizedBox(height: 12),
              
              ...AppConstants.conductorMaterials.asMap().entries.map((entry) {
                final index = entry.key;
                final material = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildSelectionCard(
                    title: material,
                    subtitle: material.contains('Copper') 
                        ? 'Higher conductivity' 
                        : 'More economical',
                    icon: Icons.cable,
                    isSelected: _selectedMaterial == material,
                    onTap: () => setState(() => _selectedMaterial = material),
                  )
                      .animate()
                      .fadeIn(delay: (450 + index * 100).ms, duration: 400.ms)
                      .slideX(begin: 0.1, end: 0),
                );
              }),
              
              const Spacer(),
              
              // Continue Button
              SizedBox(
                height: 60,
                child: ElevatedButton(
                  onPressed: _onContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondaryDark,
                    side: const BorderSide(color: AppColors.electricOrange),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    'CONFIRM AND CONTINUE',
                    style: GoogleFonts.shareTechMono(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: 650.ms, duration: 400.ms)
                  .slideY(begin: 0.2, end: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.electricOrange.withOpacity(0.15) 
              : AppColors.secondaryDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected 
                ? AppColors.electricOrange 
                : AppColors.tertiaryDark,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected 
                    ? AppColors.electricOrange.withOpacity(0.2) 
                    : AppColors.tertiaryDark.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isSelected 
                    ? AppColors.electricOrange 
                    : AppColors.textSecondary,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected 
                          ? AppColors.electricOrange 
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.electricOrange,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
