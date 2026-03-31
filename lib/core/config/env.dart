/// Environment configuration using compile-time constants
/// API keys are provided via --dart-define flags at build time
///
/// Usage: flutter run --dart-define=GEMINI_API_KEY=your_key_here
abstract class Env {
  /// Google Gemini AI API key for AI-powered features
  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  /// SendGrid API key for email notifications
  static const String sendgridApiKey = String.fromEnvironment(
    'SENDGRID_API_KEY',
    defaultValue: '',
  );

  /// Google Maps API key for location features
  static const String mapsApiKey = String.fromEnvironment(
    'MAPS_API_KEY',
    defaultValue: '',
  );

  /// Check if running in production mode
  static bool get isProduction => const bool.fromEnvironment('dart.vm.product');

  /// Validate that all required API keys are present
  static bool get isConfigured {
    return geminiApiKey.isNotEmpty &&
        sendgridApiKey.isNotEmpty &&
        mapsApiKey.isNotEmpty;
  }

  /// Get missing API key names for debugging
  static List<String> get missingKeys {
    final missing = <String>[];
    if (geminiApiKey.isEmpty) missing.add('GEMINI_API_KEY');
    if (sendgridApiKey.isEmpty) missing.add('SENDGRID_API_KEY');
    if (mapsApiKey.isEmpty) missing.add('MAPS_API_KEY');
    return missing;
  }
}
