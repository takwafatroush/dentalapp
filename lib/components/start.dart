import 'package:flutter/material.dart';

import 'wave_clipper.dart';
import '../theme/colors.dart';

//import 'wave_background.dart';

/// الجزء الأخضر العلوي في شاشة الترحيب: لمعات + الشعار + "Welcome to" + الاسم.
/// النصوص ومسار الصورة تجي من برا.
class WelcomeHero extends StatelessWidget {
  final String welcome;
  final String title;
  final String logoAsset;

  const WelcomeHero({
    super.key,
    required this.welcome,
    required this.title,
    this.logoAsset = 'assets/images/whitening.png',
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: WaveClipper(),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3AA69C), AppColors.teal],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 36, 24, 84),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // اللمعات
                const Positioned(top: 4, right: 24, child: _Sparkle(size: 30)),
                const Positioned(top: 70, right: 4, child: _Sparkle(size: 16)),
                const Positioned(top: 90, left: 16, child: _Sparkle(size: 22)),
                const Positioned(top: 4, left: 40, child: _Sparkle(size: 14)),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.18),
                            blurRadius: 30,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          logoAsset,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.white24,
                            child: const Icon(
                              Icons.medical_services_outlined,
                              size: 80,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      welcome,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// لمعة صغيرة (زينة).
class _Sparkle extends StatelessWidget {
  final double size;

  const _Sparkle({required this.size});

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.auto_awesome,
      size: size,
      color: Colors.white.withOpacity(0.75),
    );
  }
}
