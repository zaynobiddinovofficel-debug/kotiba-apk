import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/auth/auth_bootstrap_service.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/daily_digest_service.dart';
import '../../core/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    final onboardingDone = prefs.getBool(AppConstants.onboardingDone) ?? false;
    final authResult = await AuthBootstrapService().ensureSession();
    try {
      await DailyDigestService().refreshAndScheduleDigests();
    } catch (_) {}
    if (!mounted) return;
    if (authResult.status != AuthBootstrapStatus.authenticated) {
      Navigator.of(context).pushReplacementNamed('/auth');
      return;
    }
    if (onboardingDone) {
      Navigator.of(context).pushReplacementNamed('/reminders');
    } else {
      Navigator.of(context).pushReplacementNamed('/onboarding');
    }
    unawaited(DailyDigestService().speakPendingPromptIfAny());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmBg,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 118,
                height: 118,
                decoration: BoxDecoration(
                  color: AppColors.warmCard,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: AppColors.warmBorder),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.warmPrimary.withOpacity(0.18),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      bottom: 18,
                      child: Container(
                        width: 54,
                        height: 22,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD56A),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.smart_toy_rounded,
                      color: Color(0xFFF5A623),
                      size: 66,
                    ),
                    Positioned(
                      bottom: 24,
                      child: Row(
                        children: List.generate(
                          3,
                          (index) => Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Kotiba AI',
                style: TextStyle(
                  color: AppColors.warmText,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Shaxsiy kotibangiz',
                style: TextStyle(color: AppColors.warmMuted, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
