import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('window')
external JSObject get _jsWindow;

/// Web SpeechRecognition + hybrid text-voice bridge.
class VoiceTriageBridge {
  JSObject? _recognition;
  bool _isListening = false;

  bool get isListening => _isListening;

  bool get isSpeechSupported {
    try {
      return _jsWindow.has('SpeechRecognition') ||
          _jsWindow.has('webkitSpeechRecognition');
    } catch (_) {
      return false;
    }
  }

  Future<bool> startListening({
    required String languageCode,
    required void Function(String partialOrFinal, bool isFinal) onTranscript,
    void Function(String error)? onError,
  }) async {
    final locale = switch (languageCode) {
      'kn' => 'kn-IN',
      'hi' => 'hi-IN',
      _ => 'en-IN',
    };

    try {
      final ctor = _jsWindow.getProperty<JSFunction?>(
        (_jsWindow.has('SpeechRecognition')
                ? 'SpeechRecognition'
                : 'webkitSpeechRecognition')
            .toJS,
      );
      if (ctor == null) {
        onError?.call(
          'Browser SpeechRecognition unavailable — type or tap vernacular chips below.',
        );
        return false;
      }

      final rec = ctor.callAsConstructor<JSObject>();
      rec.setProperty('lang'.toJS, locale.toJS);
      rec.setProperty('interimResults'.toJS, true.toJS);
      rec.setProperty('continuous'.toJS, true.toJS);

      rec.setProperty(
        'onresult'.toJS,
        ((JSObject event) {
          try {
            final results = event.getProperty<JSObject>('results'.toJS);
            final len =
                (results.getProperty<JSNumber>('length'.toJS)).toDartInt;
            final buf = StringBuffer();
            bool anyFinal = false;
            for (int i = 0; i < len; i++) {
              final item = results.callMethod<JSObject>('item'.toJS, i.toJS);
              final isFinal =
                  (item.getProperty<JSBoolean>('isFinal'.toJS)).toDart;
              if (isFinal) anyFinal = true;
              final alt = item.callMethod<JSObject>('item'.toJS, 0.toJS);
              final t =
                  (alt.getProperty<JSString>('transcript'.toJS)).toDart;
              if (buf.isNotEmpty) buf.write(' ');
              buf.write(t);
            }
            onTranscript(buf.toString(), anyFinal);
          } catch (_) {}
        }).toJS,
      );

      rec.setProperty(
        'onerror'.toJS,
        ((JSObject err) {
          _isListening = false;
          onError?.call('Mic capture stopped — you can type or tap chips.');
        }).toJS,
      );

      rec.callMethod<JSAny?>('start'.toJS);
      _recognition = rec;
      _isListening = true;
      return true;
    } catch (_) {
      _isListening = false;
      onError?.call(
        'Web Speech API not active in this browser — use vernacular chips or type.',
      );
      return false;
    }
  }

  Future<void> stopListening() async {
    _isListening = false;
    try {
      _recognition?.callMethod<JSAny?>('stop'.toJS);
    } catch (_) {}
    _recognition = null;
  }
}
