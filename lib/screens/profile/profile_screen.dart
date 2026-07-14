import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app_theme.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../widgets/glow_button.dart';

class ProfileScreen extends StatefulWidget {
  final UserModel user;
  final VoidCallback onUpdate;

  const ProfileScreen(
      {super.key, required this.user, required this.onUpdate});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final _nameCtrl =
      TextEditingController(text: widget.user.username);
  final _oldPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  bool _savingName = false;
  bool _savingPass = false;
  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _oldPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _updateName() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _snack('Name cannot be empty', isError: true);
      return;
    }
    setState(() => _savingName = true);
    final err =
        await AuthService().updateUsername(widget.user.id, name);
    setState(() => _savingName = false);
    if (err != null) {
      _snack(err, isError: true);
    } else {
      widget.onUpdate();
      _snack('Name updated successfully! ✅');
    }
  }

  Future<void> _updatePassword() async {
    final oldPass = _oldPassCtrl.text;
    final newPass = _newPassCtrl.text;
    final confirm = _confirmPassCtrl.text;

    if (oldPass.isEmpty || newPass.isEmpty || confirm.isEmpty) {
      _snack('Please fill all password fields', isError: true);
      return;
    }
    if (newPass.length < 6) {
      _snack('New password must be at least 6 characters', isError: true);
      return;
    }
    if (newPass != confirm) {
      _snack('New passwords do not match', isError: true);
      return;
    }

    setState(() => _savingPass = true);
    final err = await AuthService()
        .updatePassword(widget.user.id, oldPass, newPass);
    setState(() => _savingPass = false);

    if (err != null) {
      _snack(err, isError: true);
    } else {
      _oldPassCtrl.clear();
      _newPassCtrl.clear();
      _confirmPassCtrl.clear();
      _snack('Password changed successfully! ✅');
    }
  }

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            isError ? AppTheme.errorRed : AppTheme.neonGreen,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.bg,
        iconTheme: const IconThemeData(color: AppTheme.neonGreen),
        title: Text(
          'Edit Profile',
          style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar section
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.neonGreen.withAlpha(51),
                            AppTheme.neonCyan.withAlpha(26),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.neonGreen.withAlpha(102),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.neonGreen.withAlpha(51),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          widget.user.username.isNotEmpty
                              ? widget.user.username[0].toUpperCase()
                              : '?',
                          style: GoogleFonts.spaceGrotesk(
                            color: AppTheme.neonGreen,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ).animate().scale(
                        duration: 500.ms, curve: Curves.elasticOut),
                    const SizedBox(height: 12),
                    Text(
                      widget.user.username,
                      style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard2,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.divider),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.email_rounded,
                              color: AppTheme.textSecondary, size: 12),
                          const SizedBox(width: 6),
                          Text(
                            widget.user.email,
                            style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms),

              const SizedBox(height: 32),

              // Update Name
              _sectionCard(
                icon: Icons.person_rounded,
                title: 'Update Name',
                color: AppTheme.neonGreen,
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameCtrl,
                      style:
                          const TextStyle(color: AppTheme.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'Enter new name',
                        prefixIcon: Icon(Icons.badge_rounded,
                            color: AppTheme.textSecondary, size: 20),
                      ),
                    ),
                    const SizedBox(height: 14),
                    GlowButton(
                      label: 'Update Name',
                      onTap: _updateName,
                      isLoading: _savingName,
                      color: AppTheme.neonGreen,
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms, delay: 100.ms),

              const SizedBox(height: 16),

              // Change Password
              _sectionCard(
                icon: Icons.lock_rounded,
                title: 'Change Password',
                color: AppTheme.neonAmber,
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    _passField(
                      ctrl: _oldPassCtrl,
                      hint: 'Current password',
                      obscure: _obscureOld,
                      onToggle: () =>
                          setState(() => _obscureOld = !_obscureOld),
                    ),
                    const SizedBox(height: 10),
                    _passField(
                      ctrl: _newPassCtrl,
                      hint: 'New password (min 6 chars)',
                      obscure: _obscureNew,
                      onToggle: () =>
                          setState(() => _obscureNew = !_obscureNew),
                    ),
                    const SizedBox(height: 10),
                    _passField(
                      ctrl: _confirmPassCtrl,
                      hint: 'Confirm new password',
                      obscure: _obscureConfirm,
                      onToggle: () => setState(
                          () => _obscureConfirm = !_obscureConfirm),
                    ),
                    const SizedBox(height: 14),
                    GlowButton(
                      label: 'Change Password',
                      onTap: _updatePassword,
                      isLoading: _savingPass,
                      color: AppTheme.neonAmber,
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms, delay: 200.ms),

              const SizedBox(height: 16),

              // Account info
              _sectionCard(
                icon: Icons.info_rounded,
                title: 'Account Info',
                color: AppTheme.neonCyan,
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    _infoRow('Email', widget.user.email),
                    _infoRow('Member since',
                        widget.user.createdAt.toString().substring(0, 10)),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms, delay: 300.ms),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required Color color,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withAlpha(51)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withAlpha(31),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          child,
        ],
      ),
    );
  }

  Widget _passField({
    required TextEditingController ctrl,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return TextFormField(
      controller: ctrl,
      obscureText: obscure,
      style: const TextStyle(color: AppTheme.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.lock_outline_rounded,
            color: AppTheme.textSecondary, size: 20),
        suffixIcon: IconButton(
          icon: Icon(
            obscure
                ? Icons.visibility_rounded
                : Icons.visibility_off_rounded,
            color: AppTheme.textSecondary,
            size: 18,
          ),
          onPressed: onToggle,
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
                color: AppTheme.textSecondary, fontSize: 13),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
