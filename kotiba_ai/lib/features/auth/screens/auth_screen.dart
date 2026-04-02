import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _authService = AuthService();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _isRegister = false;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();

    if (_isRegister && name.isEmpty) {
      setState(() => _error = 'Ismingizni kiriting');
      return;
    }

    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Email va parolni to\'liq kiriting');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      if (_isRegister) {
        await _authService.register(
          name: name,
          email: email,
          password: password,
        );
      } else {
        await _authService.login(
          email: email,
          password: password,
        );
      }

      if (!mounted) return;
      final prefs = await SharedPreferences.getInstance();
      final onboardingDone =
          prefs.getBool(AppConstants.onboardingDone) ?? false;

      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        onboardingDone ? '/reminders' : '/onboarding',
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _friendlyError(error.toString());
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _friendlyError(String raw) {
    final text = raw.toLowerCase();
    if (text.contains('401') ||
        text.contains('invalid') ||
        text.contains('parol')) {
      return 'Email yoki parol noto\'g\'ri';
    }
    if (text.contains('409') || text.contains('already')) {
      return 'Bu email allaqachon ro\'yxatdan o\'tgan';
    }
    if (text.contains('network') || text.contains('socket')) {
      return 'Internet bilan ulanishda muammo bo\'ldi';
    }
    return 'Hozir kirib bo\'lmadi. Yana urinib ko\'raylik.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.warmCard,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.warmBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.warmPrimaryLight,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Icon(
                        Icons.record_voice_over_rounded,
                        color: AppColors.warmPrimary,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _isRegister ? 'Ro\'yxatdan o\'tish' : 'Kirish',
                      style: const TextStyle(
                        color: AppColors.warmText,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isRegister
                          ? 'Kotiba AI bilan kuningizni tartibga solishni boshlaymiz.'
                          : 'Kotiba AI sizni kutyapti.',
                      style: const TextStyle(
                        color: AppColors.warmMuted,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_isRegister) ...[
                      _AuthField(
                        controller: _nameCtrl,
                        label: 'Ism',
                        hint: 'Masalan, Saidjon',
                        icon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: 12),
                    ],
                    _AuthField(
                      controller: _emailCtrl,
                      label: 'Email',
                      hint: 'example@gmail.com',
                      icon: Icons.alternate_email_rounded,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    _AuthField(
                      controller: _passwordCtrl,
                      label: 'Parol',
                      hint: 'Parolingizni kiriting',
                      icon: Icons.lock_outline_rounded,
                      obscureText: true,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submit,
                        child: _isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(_isRegister ? 'Boshlash' : 'Kirish'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.center,
                      child: TextButton(
                        onPressed: _isLoading
                            ? null
                            : () {
                                setState(() {
                                  _isRegister = !_isRegister;
                                  _error = null;
                                });
                              },
                        child: Text(
                          _isRegister
                              ? 'Accountingiz bormi? Kirish'
                              : 'Account yo\'qmi? Ro\'yxatdan o\'tish',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthField extends StatefulWidget {
  const _AuthField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;

  @override
  State<_AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<_AuthField> {
  late bool _obscure;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      obscureText: _obscure,
      style: const TextStyle(color: AppColors.warmText),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        prefixIcon: Icon(widget.icon, color: AppColors.warmMuted),
        suffixIcon: widget.obscureText
            ? IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: AppColors.warmMuted,
                ),
              )
            : null,
      ),
    );
  }
}
