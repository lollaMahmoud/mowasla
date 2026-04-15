import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/router/app_router.dart';
import '../../core/constants/app_assets.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..forward();

    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRouter.onboarding);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 26),
          child: Column(
            children: [
              const Spacer(),
              const SizedBox(height: 50),
              Center(
                child: Image.asset(
                  AppAssets.brandBadge,
                  width: 240,
                  height: 240,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ),
              const Spacer(),
            //  const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'جاري التحميل...',
                  style: textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFFE7C15A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return LinearProgressIndicator(
                    value: _controller.value,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(20),
                    backgroundColor: const Color(0xFF3C3210),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFFF8A2B),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'تجربه نقل فاخره في انتظارك',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF8C7841),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '© 2026 Mowsla',
                style: textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF6D5D32),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
