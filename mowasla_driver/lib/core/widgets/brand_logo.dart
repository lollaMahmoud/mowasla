import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../constants/app_assets.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.height = 120,
    this.showGlow = true,
  });

  final double height;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0x22E67812),
            Color(0x11000000),
          ],
        ),
        border: Border.all(color: AppColors.border),
        boxShadow: showGlow
            ? const [
                BoxShadow(
                  color: Color(0x33E67812),
                  blurRadius: 32,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Image.asset(
        AppAssets.logo,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return SizedBox(
            height: height,
            child: const Center(
              child: Icon(
                Icons.local_taxi_rounded,
                size: 56,
                color: AppColors.primary,
              ),
            ),
          );
        },
      ),
    );
  }
}
