import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Desktop environment configuration loader with safe offline fallback.
abstract final class EnvConfig {
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // Running in test or unconfigured offline environment: fall back to defaults.
    }
    _loaded = true;
  }

  static String get supabaseUrl => _env('SUPABASE_URL');
  static String get supabaseAnonKey => _env('SUPABASE_ANON_KEY');
  static String get firebaseRtdbUrl => _env('FIREBASE_RTDB_URL');
  static String get firebaseAuthToken => _env('FIREBASE_AUTH_TOKEN');
  static String get firebaseProjectId => _env('FIREBASE_PROJECT_ID');
  static String get fcmAccessToken => _env('FCM_ACCESS_TOKEN');

  static String get geminiApiKey => _env('GEMINI_API_KEY');
  static String get geminiBaseUrl {
    final val = _env('GEMINI_BASE_URL');
    return val.isNotEmpty
        ? val
        : 'https://generativelanguage.googleapis.com/v1beta/models';
  }

  static String get geminiModel {
    final val = _env('GEMINI_MODEL');
    return val.isNotEmpty ? val : 'gemini-flash-latest';
  }

  static String get groqApiKey => _env('GROQ_API_KEY');
  static String get groqModel {
    final val = _env('GROQ_MODEL');
    return val.isNotEmpty ? val : 'llama-3.3-70b-versatile';
  }

  static bool get hasSupabaseConfig =>
      (Uri.tryParse(supabaseUrl)?.hasScheme ?? false) &&
      supabaseAnonKey.isNotEmpty;

  static bool get hasFirebaseRtdbConfig =>
      Uri.tryParse(firebaseRtdbUrl)?.hasScheme ?? false;

  static bool get hasFcmConfig =>
      firebaseProjectId.isNotEmpty && fcmAccessToken.isNotEmpty;

  static bool get hasGeminiConfig => geminiApiKey.isNotEmpty;
  static bool get hasGroqConfig => groqApiKey.isNotEmpty;

  static String _env(String key) {
    if (!dotenv.isInitialized) return '';
    return (dotenv.env[key] ?? '').trim();
  }
}
