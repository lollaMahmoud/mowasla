import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../auth/presentation/pages/login_page.dart';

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
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (context) => const LoginPage(),
        ),
      );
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
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              const Spacer(),
              Image.asset(
                AppAssets.brandBadge,
                fit: BoxFit.cover,
                height: 300,
                width: 300,
                filterQuality: FilterQuality.high,
              ),
              const SizedBox(height: 80),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'جاري التحميل...',
                  style: textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFFD9AE48),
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
                      AppColors.primary,
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),
              Text(
                'تجربه نقل فاخره في انتظارك',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF806A34),
                ),
              ),
              const SizedBox(height: 12),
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
