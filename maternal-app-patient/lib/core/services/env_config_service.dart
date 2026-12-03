import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class EnvConfigService {
  static Future<void> load() async {
    await dotenv.load(fileName: '.env');
  }

  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';

  static String get supabaseAnonKey =>
      dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  static bool get hasSupabaseConfig =>
      _isValidUrl(supabaseUrl) && supabaseAnonKey.isNotEmpty;

  static bool _isValidUrl(String value) => Uri.tryParse(value)?.hasScheme ?? false;
}
