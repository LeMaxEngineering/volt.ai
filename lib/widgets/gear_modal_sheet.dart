import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_colors.dart';
import '../core/constants.dart';
import '../screens/configuration_screen.dart';
import '../screens/splash_screen.dart';
import '../services/firebase_service.dart';

class GearModalSheet extends StatefulWidget {
  const GearModalSheet({super.key, this.user});

  final User? user;

  @override
  State<GearModalSheet> createState() => _GearModalSheetState();
}

class _GearModalSheetState extends State<GearModalSheet> {
  bool _isSigningOut = false;

  static const Map<String, String> _manualLinks = {
    'English':
        'https://raw.githubusercontent.com/LeMaxEngineering/Volt.AI/main/docs/usermanual/User_Manual_EN.pdf',
    'Español':
        'https://raw.githubusercontent.com/LeMaxEngineering/Volt.AI/main/docs/usermanual/User_Manual_ES.pdf',
    'Français':
        'https://raw.githubusercontent.com/LeMaxEngineering/Volt.AI/main/docs/usermanual/User_Manual_FR.pdf',
  };

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F1C2C),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding + 16),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              _buildAccountCard(context),
              const SizedBox(height: 12),
              _buildActionTile(
                context,
                icon: Icons.tune,
                title: 'Calculation Preferences',
                subtitle: 'NEC edition, conductor material, defaults',
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ConfigurationScreen(),
                    ),
                  );
                },
              ),
              _buildActionTile(
                context,
                icon: Icons.shield_moon_outlined,
                title: 'Legal Disclaimer',
                subtitle: 'Read the latest compliance notice',
                onTap: () => _showDisclaimer(context),
              ),
              _buildManualsTile(context),
              _buildActionTile(
                context,
                icon: Icons.info_outline,
                title: 'Version & Control',
                subtitle: 'App version, repository, change history',
                onTap: () => _showVersionInfo(context),
              ),
              const Divider(color: Colors.white24),
              _buildLogoutSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showChangePasswordDialog(
    BuildContext context,
    User user,
  ) async {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    String? errorText;
    bool isSubmitting = false;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setState) {
            Future<void> submit() async {
              final current = currentController.text.trim();
              final next = newController.text.trim();
              final confirm = confirmController.text.trim();

              if (next.length < 8) {
                setState(() => errorText = 'Use at least 8 characters.');
                return;
              }
              if (next != confirm) {
                setState(() => errorText = 'Passwords do not match.');
                return;
              }

              setState(() {
                errorText = null;
                isSubmitting = true;
              });

              try {
                await FirebaseService().changePassword(
                  currentPassword: current,
                  newPassword: next,
                );
                if (mounted) {
                  Navigator.of(dialogCtx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password updated.')),
                  );
                }
              } on FirebaseAuthException catch (e) {
                final message = e.code == 'wrong-password'
                    ? 'Current password is incorrect.'
                    : e.message ?? 'Unable to change password.';
                setState(() {
                  errorText = message;
                  isSubmitting = false;
                });
              } catch (e) {
                setState(() {
                  errorText = 'Unexpected error: $e';
                  isSubmitting = false;
                });
              }
            }

            return AlertDialog(
              backgroundColor: AppColors.secondaryDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                'Change password',
                style: GoogleFonts.shareTechMono(
                  color: AppColors.electricOrange,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: currentController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Current password',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: newController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'New password',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: confirmController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Confirm new password',
                      ),
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          errorText!,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.of(dialogCtx).pop(),
                  child: const Text('CANCEL'),
                ),
                ElevatedButton(
                  onPressed: isSubmitting ? null : submit,
                  child: isSubmitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('UPDATE'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildAccountCard(BuildContext context) {
    final user = widget.user;
    final name = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!
        : 'Unnamed account';
    final email = user?.email ?? 'Continue with email to unlock projects';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.secondaryDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.tertiaryDark.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Active account',
            style: GoogleFonts.shareTechMono(
              color: AppColors.textSecondary,
              fontSize: 12,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.electricOrange,
                child: Icon(Icons.person, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.roboto(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email,
                      style: GoogleFonts.roboto(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (user != null)
                TextButton.icon(
                  onPressed: () => _promptDisplayNameEdit(context, user),
                  icon: const Icon(
                    Icons.edit,
                    size: 16,
                    color: AppColors.electricOrange,
                  ),
                  label: const Text(
                    'Modify',
                    style: TextStyle(color: AppColors.electricOrange),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.tertiaryDark.withOpacity(0.35),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.electricOrange),
      ),
      title: Text(
        title,
        style: GoogleFonts.shareTechMono(
          color: Colors.white,
          fontSize: 14,
          letterSpacing: 1,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.roboto(color: AppColors.textSecondary, fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.white54),
      onTap: onTap,
    );
  }

  Widget _buildManualsTile(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        collapsedIconColor: Colors.white70,
        iconColor: AppColors.electricOrange,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.tertiaryDark.withOpacity(0.35),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.menu_book_outlined,
            color: AppColors.electricOrange,
          ),
        ),
        title: Text(
          'User Manuals',
          style: GoogleFonts.shareTechMono(
            color: Colors.white,
            fontSize: 14,
            letterSpacing: 1,
          ),
        ),
        subtitle: Text(
          'English, Español, Français',
          style: GoogleFonts.roboto(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
        children: _manualLinks.entries
            .map(
              (entry) => ListTile(
                contentPadding: const EdgeInsets.only(left: 54),
                leading: const Icon(
                  Icons.launch,
                  size: 18,
                  color: Colors.white70,
                ),
                title: Text(
                  'Open manual (${entry.key})',
                  style: GoogleFonts.roboto(color: Colors.white, fontSize: 13),
                ),
                onTap: () => _openManual(context, entry.key, entry.value),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildLogoutSection(BuildContext context) {
    final user = widget.user;

    if (user == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Sign in with Google or Email to access account actions.',
          style: GoogleFonts.roboto(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      );
    }

    final canChangePassword = user.providerData.any(
      (provider) => provider.providerId == 'password',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canChangePassword)
          OutlinedButton.icon(
            onPressed: () => _showChangePasswordDialog(context, user),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.electricOrange,
              side: const BorderSide(color: AppColors.electricOrange),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.password),
            label: Text('Change password', style: GoogleFonts.shareTechMono()),
          ),
        if (canChangePassword) const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _isSigningOut ? null : () => _handleSignOut(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error.withOpacity(0.1),
            foregroundColor: AppColors.error,
            side: const BorderSide(color: AppColors.error),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          icon: _isSigningOut
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.error,
                  ),
                )
              : const Icon(Icons.logout),
          label: Text(
            _isSigningOut ? 'Signing out...' : 'Log out securely',
            style: GoogleFonts.shareTechMono(),
          ),
        ),
      ],
    );
  }

  Future<void> _promptDisplayNameEdit(BuildContext context, User user) async {
    final controller = TextEditingController(text: user.displayName ?? '');
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.secondaryDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Update account name',
          style: GoogleFonts.shareTechMono(color: AppColors.electricOrange),
        ),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Display name',
            hintText: 'John Doe',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop(controller.text.trim());
            },
            child: const Text('SAVE'),
          ),
        ],
      ),
    );

    if (!mounted || newName == null) return;
    if (newName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Display name cannot be empty.')),
      );
      return;
    }

    try {
      await user.updateDisplayName(newName);
      await user.reload();
      setState(() {});
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Display name updated.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update name: $e')));
    }
  }

  Future<void> _showDisclaimer(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.secondaryDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Legal Disclaimer',
          style: GoogleFonts.shareTechMono(color: AppColors.electricOrange),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Text(
              AppConstants.legalDisclaimer,
              style: GoogleFonts.roboto(color: Colors.white70, height: 1.4),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  void _showVersionInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.secondaryDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Version & Control',
          style: GoogleFonts.shareTechMono(color: AppColors.electricOrange),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildVersionRow('App Version', AppConstants.appVersion),
            const SizedBox(height: 8),
            _buildVersionRow('NEC Edition', AppConstants.necEditions.first),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  Widget _buildVersionRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.roboto(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.shareTechMono(color: Colors.white, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Future<void> _openManual(
    BuildContext context,
    String language,
    String url,
  ) async {
    await _launchExternal(context, Uri.parse(url));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Opening $language manual...')));
  }

  Future<void> _handleSignOut(BuildContext context) async {
    final sheetNavigator = Navigator.of(context);
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _isSigningOut = true);
    await FirebaseService().signOut();
    if (!mounted) return;
    setState(() => _isSigningOut = false);
    sheetNavigator.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('You have been signed out.')),
    );
    rootNavigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const SplashScreen()),
      (route) => false,
    );
  }

  Future<void> _launchExternal(BuildContext context, Uri uri) async {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open ${uri.toString()}')),
      );
    }
  }
}
