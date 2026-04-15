import 'package:flutter/material.dart';

import '../core/constants/app_strings.dart';
import '../features/splash/presentation/pages/splash_page.dart';
import 'theme/app_theme.dart';

class MowaslaDriverApp extends StatelessWidget {
  const MowaslaDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashPage(),
    );
  }
}
