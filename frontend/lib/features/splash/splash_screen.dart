import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  Timer? _redirectTimer;
  bool _animateBus = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      setState(() => _animateBus = true);
    });
    _redirectTimer =
        Timer(const Duration(seconds: 2), () => context.go('/home'));
  }

  @override
  void dispose() {
    _redirectTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Pulsing logo
            ScaleTransition(
              scale: _pulseAnimation,
              child: Container(
                width: 100,
                height: 100,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withAlpha(40),
                      Colors.white.withAlpha(15),
                    ],
                  ),
                  border: Border.all(color: Colors.white.withAlpha(50), width: 1.5),
                ),
                alignment: Alignment.center,
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [AppColors.accentGold, AppColors.accentGold.withAlpha(180)],
                      ),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: const Icon(Icons.directions_bus_filled_rounded,
                        color: Colors.white, size: 28),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Transitra',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Smart Travel. Seamless Logistics.',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Colors.white.withAlpha(220),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Unified buses, parcels, hotels, and wallet',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withAlpha(160),
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 160,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                      height: 3,
                      decoration: BoxDecoration(
                          color: Colors.white.withAlpha(40),
                          borderRadius: BorderRadius.circular(999))),
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeInOut,
                    alignment: _animateBus
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: const Icon(
                      Icons.directions_bus,
                      color: AppColors.accentGold,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  strokeWidth: 2.2, color: AppColors.accentGold),
            ),
          ],
        ),
      ),
    );
  }
}
