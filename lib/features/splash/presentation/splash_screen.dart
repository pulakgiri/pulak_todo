import 'dart:async';
import 'dart:math';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:pulak_todo/app/core/constants/app_constants.dart';
import 'package:pulak_todo/app/routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final String _quote;
  late final AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    final random = Random();
    _quote = AppConstants.motivationalQuotes[
        random.nextInt(AppConstants.motivationalQuotes.length)];

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..forward();

    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        Get.offAllNamed(AppRoutes.shell);
      }
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFF0F0D2E);
    const accentColor = Color(0xFF7C4DFF);

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Background gradient blobs
          Positioned(
            top: -80,
            left: -60,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF7C4DFF).withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            right: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF00BCD4).withValues(alpha: 0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),

                // App icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withValues(alpha: 0.45),
                        blurRadius: 40,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.asset(
                      'assets/icons/app_icon.png',
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF7C4DFF), Color(0xFF00BCD4)],
                          ),
                        ),
                        child: const Icon(
                          Icons.check_circle_outline_rounded,
                          color: Colors.white,
                          size: 64,
                        ),
                      ),
                    ),
                  ),
                )
                    .animate()
                    .scale(
                      begin: const Offset(0.5, 0.5),
                      end: const Offset(1.0, 1.0),
                      duration: 600.ms,
                      curve: Curves.easeOutBack,
                    )
                    .fadeIn(duration: 400.ms),

                const SizedBox(height: 28),

                // App title
                AutoSizeText(
                  'Pulak To Do',
                  style: GoogleFonts.inter(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                  maxLines: 1,
                  minFontSize: 20,
                )
                    .animate()
                    .fadeIn(duration: 400.ms, delay: 300.ms)
                    .slideY(
                      begin: 0.3,
                      end: 0.0,
                      duration: 500.ms,
                      delay: 300.ms,
                      curve: Curves.easeOutCubic,
                    ),

                const SizedBox(height: 8),

                // Tagline
                AutoSizeText(
                  'Stay focused. Stay productive.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.5),
                    letterSpacing: 0.2,
                  ),
                  maxLines: 1,
                  minFontSize: 10,
                )
                    .animate()
                    .fadeIn(duration: 400.ms, delay: 450.ms)
                    .slideY(
                      begin: 0.3,
                      end: 0.0,
                      duration: 500.ms,
                      delay: 450.ms,
                      curve: Curves.easeOutCubic,
                    ),

                const Spacer(flex: 2),

                // Motivational quote
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: AutoSizeText(
                    '"$_quote"',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      fontStyle: FontStyle.italic,
                      color: Colors.white.withValues(alpha: 0.6),
                      height: 1.5,
                    ),
                    maxLines: 4,
                    minFontSize: 10,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 500.ms, delay: 700.ms)
                    .slideY(
                      begin: 0.2,
                      end: 0.0,
                      duration: 500.ms,
                      delay: 700.ms,
                      curve: Curves.easeOutCubic,
                    ),

                const SizedBox(height: 48),

                // Progress indicator
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 60),
                  child: AnimatedBuilder(
                    animation: _progressController,
                    builder: (context, _) {
                      return LinearProgressIndicator(
                        value: _progressController.value,
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF7C4DFF),
                        ),
                        minHeight: 2,
                        borderRadius: BorderRadius.circular(4),
                      );
                    },
                  ),
                ).animate().fadeIn(duration: 400.ms, delay: 600.ms),

                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
