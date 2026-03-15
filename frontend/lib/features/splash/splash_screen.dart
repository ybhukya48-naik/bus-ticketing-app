import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _redirectTimer;
  bool _animateBus = false;

  @override
  void initState() {
    super.initState();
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
            Container(
              width: 108,
              height: 108,
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.heroGradient,
              ),
              alignment: Alignment.center,
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                padding: const EdgeInsets.all(6),
                child: const CircleAvatar(
                  backgroundColor: Color(0xFFEAF0FF),
                  child: Icon(Icons.directions_bus_filled_rounded,
                      color: AppColors.primaryNavy, size: 34),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Transitra',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryNavy,
                  ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Smart Travel. Seamless Logistics.',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Unified buses, parcels, hotels, and wallet',
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: 180,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                      height: 4,
                      decoration: BoxDecoration(
                          color: const Color(0x22000000),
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
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                  strokeWidth: 2.4, color: AppColors.accentGold),
            ),
          ],
        ),
      ),
    );
  }
}
