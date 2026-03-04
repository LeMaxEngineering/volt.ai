import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../core/constants.dart';
import '../widgets/background_container.dart';
import '../providers/settings_provider.dart';
import '../services/firebase_service.dart';
import '../widgets/email_auth_dialog.dart';
import 'configuration_screen.dart';
import 'task_selection_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _isAccepted = false;
  bool _isLoading = false;
  String? _errorMessage;

  void _onAcceptDisclaimer() {
    setState(() {
      _isAccepted = true;
    });
  }

  void _onContinueAsGuest() {
    _proceedToApp();
  }

  void _proceedToApp() {
    final settingsProvider = context.read<SettingsProvider>();
    settingsProvider.acceptDisclaimer();

    if (settingsProvider.hasAcceptedDisclaimer) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const TaskSelectionScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ConfigurationScreen()),
      );
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final user = await FirebaseService().signInWithGoogle();

    setState(() {
      _isLoading = false;
    });

    if (user != null && mounted) {
      _proceedToApp();
    } else {
      setState(() {
        _errorMessage = 'Could not sign in with Google';
      });
    }
  }

  Future<void> _signInWithApple() async {
    if (Theme.of(context).platform != TargetPlatform.iOS &&
        Theme.of(context).platform != TargetPlatform.macOS) {
      setState(() {
        _errorMessage = 'Apple Sign In is only available on Apple devices';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final user = await FirebaseService().signInWithApple();

    setState(() {
      _isLoading = false;
    });

    if (user != null && mounted) {
      _proceedToApp();
    } else {
      setState(() {
        _errorMessage = 'Could not sign in with Apple';
      });
    }
  }

  void _showEmailDialog() {
    showDialog(
      context: context,
      builder: (context) => EmailAuthDialog(
        onSignIn: (email, password) async {
          Navigator.pop(context);
          setState(() {
            _isLoading = true;
            _errorMessage = null;
          });

          final user = await FirebaseService().signInWithEmail(email, password);

          setState(() {
            _isLoading = false;
          });

          if (user != null && mounted) {
            _proceedToApp();
          } else {
            setState(() {
              _errorMessage = 'Invalid email or password';
            });
          }
        },
        onCreateAccount: (email, password, name) async {
          Navigator.pop(context);
          setState(() {
            _isLoading = true;
            _errorMessage = null;
          });

          final user = await FirebaseService().createAccountWithEmail(
            email,
            password,
            name,
          );

          setState(() {
            _isLoading = false;
          });

          if (user != null && mounted) {
            _proceedToApp();
          } else {
            setState(() {
              _errorMessage = 'Could not create account';
            });
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BackgroundContainer(
        overlayColor: AppColors.primaryDark.withOpacity(0.65),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),

                // Header
                Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.electricOrange,
                              width: 2,
                            ),
                            color: AppColors.primaryDark.withOpacity(0.7),
                          ),
                          child: const Icon(
                            Icons.bolt,
                            size: 32,
                            color: AppColors.electricOrange,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          AppConstants.appName,
                          style: GoogleFonts.shareTechMono(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.electricOrange,
                            shadows: [
                              Shadow(
                                color: AppColors.primaryDark.withOpacity(0.8),
                                offset: const Offset(2, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                    .animate()
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: -0.2, end: 0),

                const SizedBox(height: 40),

                // Disclaimer Card
                Expanded(
                  child:
                      Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.primaryDark.withOpacity(0.85),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.tertiaryDark,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.warning_amber_rounded,
                                      color: AppColors.electricYellow,
                                      size: 28,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'LEGAL NOTICE',
                                      style: GoogleFonts.shareTechMono(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.electricYellow,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: Text(
                                      AppConstants.legalDisclaimer,
                                      style: GoogleFonts.roboto(
                                        fontSize: 15,
                                        color: AppColors.textSecondary,
                                        height: 1.6,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                          .animate()
                          .fadeIn(delay: 200.ms, duration: 500.ms)
                          .slideY(begin: 0.1, end: 0),
                ),

                const SizedBox(height: 24),

                // Error message
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: GoogleFonts.roboto(
                              fontSize: 14,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().shake(),

                if (_errorMessage != null) const SizedBox(height: 16),

                // Loading indicator
                if (_isLoading)
                  const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.electricOrange,
                      ),
                    ),
                  )
                else if (!_isAccepted)
                  // Checkbox
                  GestureDetector(
                    onTap: _onAcceptDisclaimer,
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _isAccepted
                                  ? AppColors.electricOrange
                                  : AppColors.tertiaryDark,
                              width: 2,
                            ),
                            color: _isAccepted
                                ? AppColors.electricOrange
                                : Colors.transparent,
                          ),
                          child: _isAccepted
                              ? const Icon(
                                  Icons.check,
                                  size: 18,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'I have read and accept the terms and conditions',
                            style: GoogleFonts.roboto(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 400.ms, duration: 400.ms)
                else
                  // Login Options
                  Column(
                        children: [
                          Text(
                            'SIGN IN',
                            style: GoogleFonts.shareTechMono(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Google Sign In
                          _buildSocialButton(
                            icon: Icons.g_mobiledata,
                            label: 'Continue with Google',
                            color: Colors.white,
                            textColor: Colors.black87,
                            onTap: _signInWithGoogle,
                          ),

                          const SizedBox(height: 12),

                          // Apple Sign In (iOS only)
                          if (Theme.of(context).platform ==
                                  TargetPlatform.iOS ||
                              Theme.of(context).platform ==
                                  TargetPlatform.macOS)
                            _buildSocialButton(
                              icon: Icons.apple,
                              label: 'Continue with Apple',
                              color: Colors.black,
                              textColor: Colors.white,
                              onTap: _signInWithApple,
                            ),

                          if (Theme.of(context).platform ==
                                  TargetPlatform.iOS ||
                              Theme.of(context).platform ==
                                  TargetPlatform.macOS)
                            const SizedBox(height: 12),

                          // Email Sign In
                          _buildSocialButton(
                            icon: Icons.email_outlined,
                            label: 'Continue with Email',
                            color: AppColors.secondaryDark,
                            textColor: Colors.white,
                            borderColor: AppColors.tertiaryDark,
                            onTap: _showEmailDialog,
                          ),

                          const SizedBox(height: 20),

                          // Divider
                          Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  color: AppColors.tertiaryDark,
                                  thickness: 1,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Text(
                                  'OR',
                                  style: GoogleFonts.roboto(
                                    fontSize: 14,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  color: AppColors.tertiaryDark,
                                  thickness: 1,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Guest option
                          GestureDetector(
                            onTap: _onContinueAsGuest,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.secondaryDark.withOpacity(
                                  0.85,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.tertiaryDark,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.bolt,
                                    color: AppColors.textSecondary,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Continue without account',
                                    style: GoogleFonts.roboto(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.2, end: 0),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
    required Color color,
    required Color textColor,
    Color? borderColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: borderColor != null
              ? Border.all(color: borderColor, width: 1)
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 24),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.roboto(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
