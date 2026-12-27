import 'package:flutter/material.dart';

import '../components/appbutton.dart';
import '../components/start.dart';
import '../theme/colors.dart';

/// شاشة الترحيب: جزء أخضر علوي + عبارة + زرين.
/// ما تعرف وين تروح: تنفذ onGetStarted أو onLogin اللي تجيها من برا.
class WelcomeScreen extends StatelessWidget {
  final VoidCallback onGetStarted;
  final VoidCallback onLogin;

  const WelcomeScreen({
    super.key,
    required this.onGetStarted,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            const WelcomeHero(welcome: 'Welcome to', title: 'Dental Clinic'),
            Expanded(
              child: Stack(
                children: [
                  // صورة العيادة باهتة جداً في الخلفية
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.12,
                      child: Image.asset(
                        'assets/images/photo_2026-12-16_18-20-28',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        errorBuilder: (_, __, ___) => const SizedBox(),
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                      child: Column(
                        children: [
                          const Text(
                            'Your Smile Matters',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.tealDark,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Comprehensive Care for Your Dental Health',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.tealMuted,
                              fontSize: 16,
                            ),
                          ),
                          const Spacer(),
                          AppButton(
                            label: 'Create Account',
                            onPressed: onGetStarted,
                          ),

                          const SizedBox(height: 12),
                          AppButton(
                            label: 'Log In',
                            outlined: true,
                            onPressed: onLogin,
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Dental Clinic  •  Comprehensive dental care',
                            style: TextStyle(
                              color: AppColors.tealMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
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
}
