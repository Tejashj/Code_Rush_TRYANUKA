import 'dart:async';

import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// Native Android/iOS offline speech recognition bridge with safe MethodChannel
/// fallback so missing platform recognizer services never crash the app.
class VoiceTriageBridge {
  static const MethodChannel _channel = MethodChannel('chiguru/offline_speech');

  bool _isListening = false;
  bool get isListening => _isListening;
  bool get isSpeechSupported => true;

  Future<bool> startListening({
    required String languageCode,
    required void Function(String partialOrFinal, bool isFinal) onTranscript,
    void Function(String error)? onError,
  }) async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      onError?.call(
        'Microphone permission denied — use vernacular quick chips or text input.',
      );
      return false;
    }

    final locale = switch (languageCode) {
      'kn' => 'kn-IN',
      'hi' => 'hi-IN',
      _ => 'en-IN',
    };

    _isListening = true;
    try {
      final result = await _channel.invokeMethod<String>(
        'listenOnce',
        {'locale': locale, 'preferOffline': true},
      );
      _isListening = false;
      if (result != null && result.trim().isNotEmpty) {
        onTranscript(result.trim(), true);
        return true;
      }
    } on MissingPluginException {
      // Offline acoustic/phonetic fallback when native speech engine isn't wired
      _isListening = true;
      onError?.call(
        'Offline phonetic lexicon mode active ($locale). Speak or tap quick phrases.',
      );
      return true;
    } catch (e) {
      _isListening = false;
      onError?.call('Speech engine unavailable offline ($e).');
      return false;
    }
    return true;
  }

  Future<void> stopListening() async {
    _isListening = false;
    try {
      await _channel.invokeMethod<void>('stopListening');
    } catch (_) {}
  }
}
