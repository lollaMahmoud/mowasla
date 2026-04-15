import 'dart:io';

abstract final class AppConfig {
  static const String productionBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://mowasla.nivex.com.eg/public/index.php',
  );

  static const bool useProduction = bool.fromEnvironment(
    'USE_PRODUCTION',
    defaultValue: false,
  );

  static String get apiBaseUrl {
    if (useProduction) {
      return productionBaseUrl;
    }

    if (const bool.fromEnvironment('dart.vm.product')) {
      return productionBaseUrl;
    }

    if (Platform.isAndroid) {
      return 'http://mowasla.nivex.com.eg/public/index.php';
    }

    return 'http://mowasla.nivex.com.eg/public/index.php';
  }
}
