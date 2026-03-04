import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/constants.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import 'configuration_screen.dart';
import 'task_selection_screen.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    final settingsProvider = context.read<SettingsProvider>();
    final authProvider = context.read<AuthProvider>();

    debugPrint('Splash: Auth logged in: ${authProvider.isLoggedIn}');
    debugPrint('Splash: User email: ${authProvider.user?.email}');
    debugPrint(
      'Splash: Disclaimer accepted: ${settingsProvider.hasAcceptedDisclaimer}',
    );

    if (settingsProvider.isLoading) {
      debugPrint('Splash: Waiting for settings to load...');
      await _waitForSettingsLoaded(settingsProvider);
      if (!mounted) return;
    }

    final Widget destination;
    if (authProvider.isLoggedIn) {
      destination = settingsProvider.hasAcceptedDisclaimer
          ? const TaskSelectionScreen()
          : const ConfigurationScreen();
      debugPrint(
        'Splash: Navigating to ${settingsProvider.hasAcceptedDisclaimer ? "TaskSelectionScreen" : "ConfigurationScreen"}',
      );
    } else {
      destination = const WelcomeScreen();
      debugPrint('Splash: Navigating to WelcomeScreen');
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  Future<void> _waitForSettingsLoaded(SettingsProvider settings) async {
    var attempts = 0;
    while (settings.isLoading && attempts < 30) {
      await Future.delayed(const Duration(milliseconds: 100));
      attempts++;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Icon
              Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: AppColors.motorGradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.electricOrange.withOpacity(0.4),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.bolt,
                      size: 70,
                      color: Colors.white,
                    ),
                  )
                  .animate()
                  .scale(duration: 600.ms, curve: Curves.easeOutBack)
                  .then()
                  .shimmer(
                    duration: 1200.ms,
                    color: Colors.white.withOpacity(0.3),
                  ),

              const SizedBox(height: 30),

              // App Name
              Text(
                    AppConstants.appName,
                    style: GoogleFonts.shareTechMono(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: AppColors.electricOrange,
                      letterSpacing: 4,
                    ),
                  )
                  .animate()
                  .fadeIn(delay: 300.ms, duration: 600.ms)
                  .slideY(begin: 0.3, end: 0, curve: Curves.easeOut),

              const SizedBox(height: 10),

              // Tagline
              Text(
                AppConstants.appTagline,
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  letterSpacing: 2,
                ),
              ).animate().fadeIn(delay: 600.ms, duration: 600.ms),

              const SizedBox(height: 60),

              // Loading indicator
              SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.electricOrange.withOpacity(0.7),
                  ),
                ),
              ).animate().fadeIn(delay: 900.ms, duration: 400.ms),
            ],
          ),
        ),
      ),
    );
  }
}
