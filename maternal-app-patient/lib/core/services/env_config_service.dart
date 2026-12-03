import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class EnvConfigService {
  static Future<void> load() async {
    await dotenv.load(fileName: '.env');
  }

  static String _env(String key) {
    if (!dotenv.isInitialized) return '';
    return dotenv.env[key]?.trim() ?? '';
  }

  static String get supabaseUrl => _env('SUPABASE_URL');

  static String get supabaseAnonKey => _env('SUPABASE_ANON_KEY');

  static bool get hasSupabaseConfig =>
      _isValidUrl(supabaseUrl) && supabaseAnonKey.isNotEmpty;

  /// Optional AI Gateway base URL configurable via `.env` (`AI_GATEWAY_BASE_URL`).
  /// Defaults to `http://10.0.2.2:8001` on Android emulator and
  /// `http://localhost:8001` on Web / other targets.
  static String get aiGatewayBaseUrl {
    final configured = _env('AI_GATEWAY_BASE_URL');
    if (configured.isNotEmpty && _isValidUrl(configured)) {
      return configured.endsWith('/')
          ? configured.substring(0, configured.length - 1)
          : configured;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8001';
    }
    return 'http://localhost:8001';
  }

  static bool _isValidUrl(String value) => Uri.tryParse(value)?.hasScheme ?? false;
}
