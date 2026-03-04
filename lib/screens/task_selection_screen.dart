import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../services/firebase_service.dart';
import '../widgets/background_container.dart';
import '../widgets/email_auth_dialog.dart';
import '../widgets/gear_modal_sheet.dart';
import 'feeder_input_screen.dart';
import 'motor_input_screen.dart';
import 'project_dashboard_screen.dart';
import 'voltage_drop_input_screen.dart';

class TaskSelectionScreen extends StatefulWidget {
  const TaskSelectionScreen({super.key});

  @override
  State<TaskSelectionScreen> createState() => _TaskSelectionScreenState();
}

class _TaskSelectionScreenState extends State<TaskSelectionScreen> {
  String? _authError;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;
    final auth = context.watch<AuthProvider>();
    final isLoggedIn = auth.isLoggedIn;
    final user = auth.user;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BackgroundContainer(
        child: SafeArea(
          left: false,
          right: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDashboardHeader(context, user),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select an engineering task:',
                        style: GoogleFonts.roboto(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ).animate().fadeIn(duration: 400.ms),
                      const SizedBox(height: 25),
                      _buildTaskCard(
                            context,
                            title: 'PROJECT WORKSPACE',
                            description:
                                'Group multiple calculations under a single job for audits.',
                            icon: Icons.folder_special,
                            gradient: AppColors.projectGradient,
                            tag: isLoggedIn ? 'BETA' : 'LOGIN',
                            onTap: () => _handleProjectTap(context, isLoggedIn),
                            isLocked: !isLoggedIn,
                          )
                          .animate()
                          .fadeIn(delay: 100.ms, duration: 500.ms)
                          .slideY(begin: 0.2, end: 0),
                      const SizedBox(height: 15),
                      _buildTaskCard(
                            context,
                            title: 'MOTOR CALCULATION',
                            description:
                                'Branch circuits, protection and conductors.',
                            icon: Icons.settings_input_component,
                            gradient: AppColors.motorGradient,
                            tag: 'ART. 430',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MotorInputScreen(),
                              ),
                            ),
                          )
                          .animate()
                          .fadeIn(delay: 200.ms, duration: 500.ms)
                          .slideY(begin: 0.2, end: 0),
                      const SizedBox(height: 15),
                      _buildTaskCard(
                            context,
                            title: 'FEEDERS',
                            description:
                                'Load calculations and general sizing.',
                            icon: Icons.account_tree_rounded,
                            gradient: AppColors.feederGradient,
                            tag: 'ART. 215 / 220',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const FeederInputScreen(),
                              ),
                            ),
                          )
                          .animate()
                          .fadeIn(delay: 300.ms, duration: 500.ms)
                          .slideY(begin: 0.2, end: 0),
                      const SizedBox(height: 15),
                      _buildTaskCard(
                            context,
                            title: 'VOLTAGE DROP',
                            description:
                                'Efficiency verification by cable length.',
                            icon: Icons.trending_down,
                            gradient: AppColors.voltageDropGradient,
                            tag: 'FPN ART. 210.19',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const VoltageDropInputScreen(),
                              ),
                            ),
                          )
                          .animate()
                          .fadeIn(delay: 350.ms, duration: 500.ms)
                          .slideY(begin: 0.2, end: 0),
                      const SizedBox(height: 30),
                      _buildToolStatus(
                        settings.necEdition,
                      ).animate().fadeIn(delay: 400.ms, duration: 400.ms),
                      if (_authError != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          _authError!,
                          style: const TextStyle(color: AppColors.error),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardHeader(BuildContext context, User? user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 26),
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'VOLT.AI DASHBOARD',
            style: GoogleFonts.shareTechMono(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
              color: AppColors.electricOrange,
            ),
            textAlign: TextAlign.center,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: const Icon(Icons.settings, color: AppColors.textSecondary),
              onPressed: () => _openGearMenu(context, user),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openGearMenu(BuildContext context, User? user) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => GearModalSheet(user: user),
    );
  }

  Widget _buildTaskCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required List<Color> gradient,
    required String tag,
    required VoidCallback onTap,
    bool isLocked = false,
  }) {
    return GestureDetector(
      onTap: isLocked ? () => _handleLockedTap(context) : onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            // NEC Article Tag
            Positioned(
              right: 15,
              top: 15,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  tag,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            if (isLocked)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.45),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Icon(Icons.lock_outline, color: Colors.white70),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(25),
              child: Row(
                children: [
                  Icon(icon, size: 50, color: Colors.white),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          description,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolStatus(String necEdition) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.verified_user, color: Colors.greenAccent, size: 16),
          const SizedBox(width: 8),
          Text(
            'AI Motor Assistant Active: $necEdition Edition',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Future<void> _handleProjectTap(BuildContext context, bool isLoggedIn) async {
    if (isLoggedIn) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProjectDashboardScreen()),
      );
      return;
    }

    await _showAuthOptions(context);
  }

  void _handleLockedTap(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sign in with a registered email to access Projects.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _showAuthOptions(BuildContext context) async {
    final bool? didSignIn = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _AuthOptionsSheet(
        onAuthStart: () => setState(() {
          _authError = null;
        }),
        onAuthComplete: (success, message) => setState(() {
          _authError = success ? null : message;
        }),
      ),
    );

    if (didSignIn == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Signed in! Opening Projects...'),
          duration: Duration(seconds: 2),
        ),
      );
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProjectDashboardScreen()),
      );
    }
  }
}

class _AuthOptionsSheet extends StatefulWidget {
  const _AuthOptionsSheet({
    required this.onAuthStart,
    required this.onAuthComplete,
  });

  final VoidCallback onAuthStart;
  final void Function(bool success, String? message) onAuthComplete;

  @override
  State<_AuthOptionsSheet> createState() => _AuthOptionsSheetState();
}

class _AuthOptionsSheetState extends State<_AuthOptionsSheet> {
  bool _isSubmitting = false;
  String? _localError;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).viewInsets;
    final theme = Theme.of(context);
    final platform = theme.platform;

    return Padding(
      padding: padding,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0F1C2C),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sign in to continue',
                  style: GoogleFonts.shareTechMono(
                    color: AppColors.electricOrange,
                    fontSize: 18,
                  ),
                ),
                IconButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildOptionTile(
              context,
              icon: Icons.g_mobiledata,
              label: 'Continue with Google',
              onTap: () => _signIn(context, FirebaseService().signInWithGoogle),
            ),
            if (platform == TargetPlatform.iOS ||
                platform == TargetPlatform.macOS)
              _buildOptionTile(
                context,
                icon: Icons.apple,
                label: 'Continue with Apple',
                onTap: () =>
                    _signIn(context, FirebaseService().signInWithApple),
              ),
            _buildOptionTile(
              context,
              icon: Icons.email_outlined,
              label: 'Use email & password',
              onTap: () => _showEmailDialog(context),
            ),
            if (_localError != null) ...[
              const SizedBox(height: 12),
              Text(
                _localError!,
                style: const TextStyle(color: AppColors.error),
              ),
            ],
            const SizedBox(height: 12),
            if (_isSubmitting) const LinearProgressIndicator(minHeight: 2),
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white.withOpacity(0.05),
      child: ListTile(
        enabled: !_isSubmitting,
        leading: Icon(icon, color: Colors.white),
        title: Text(label, style: const TextStyle(color: Colors.white)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white54),
        onTap: _isSubmitting ? null : onTap,
      ),
    );
  }

  Future<void> _signIn(
    BuildContext context,
    Future<User?> Function() signInFn,
  ) async {
    widget.onAuthStart();
    setState(() {
      _isSubmitting = true;
      _localError = null;
    });

    final user = await signInFn();

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (user != null) {
      widget.onAuthComplete(true, null);
      Navigator.of(context).pop(true);
    } else {
      const message = 'Sign in failed. Please try another method.';
      widget.onAuthComplete(false, message);
      setState(() => _localError = message);
    }
  }

  Future<void> _showEmailDialog(BuildContext context) async {
    widget.onAuthStart();

    await showDialog(
      context: context,
      barrierDismissible: !_isSubmitting,
      builder: (dialogCtx) => EmailAuthDialog(
        onSignIn: (email, password) async {
          Navigator.pop(dialogCtx);
          await _signIn(
            context,
            () => FirebaseService().signInWithEmail(email, password),
          );
        },
        onCreateAccount: (email, password, name) async {
          Navigator.pop(dialogCtx);
          await _signIn(
            context,
            () =>
                FirebaseService().createAccountWithEmail(email, password, name),
          );
        },
      ),
    );
  }
}
