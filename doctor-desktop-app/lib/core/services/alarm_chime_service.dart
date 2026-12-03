import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Desktop-safe audible alarm chime for unacknowledged P0 emergencies.
/// Uses Flutter's [SystemSound] plus non-blocking OS alert fallbacks without
/// requiring native audio plugin CMake dependencies.
class AlarmChimeService {
  Timer? _repeatTimer;
  bool _muted = false;
  int _chimesPlayed = 0;

  bool get isMuted => _muted;
  bool get isRinging => _repeatTimer?.isActive ?? false;
  int get chimesPlayed => _chimesPlayed;

  void setMuted(bool muted) {
    _muted = muted;
    if (muted) {
      stopAlarm();
    }
  }

  /// Triggers an immediate chime and optionally repeats every 6 seconds while
  /// an unacknowledged P0 alert remains active.
  Future<void> triggerP0Chime({bool repeat = true}) async {
    if (_muted) return;
    await playOnce();
    if (repeat && !(_repeatTimer?.isActive ?? false)) {
      _repeatTimer = Timer.periodic(const Duration(seconds: 6), (_) {
        if (!_muted) {
          unawaited(playOnce());
        }
      });
    }
  }

  Future<void> playOnce() async {
    if (_muted) return;
    _chimesPlayed++;
    try {
      await SystemSound.play(SystemSoundType.alert);
    } catch (_) {
      // Safe in headless widget tests.
    }
    if (kIsWeb) return;
    try {
      if (Platform.isWindows) {
        unawaited(
          Process.run('rundll32', ['user32.dll,MessageBeep', '0x00000010'])
              .catchError((_) => ProcessResult(0, 0, '', '')),
        );
      } else if (Platform.isMacOS) {
        unawaited(
          Process.run('afplay', ['/System/Library/Sounds/Sosumi.aiff'])
              .catchError((_) => ProcessResult(0, 0, '', '')),
        );
      } else if (Platform.isLinux) {
        unawaited(
          Process.run('paplay', ['/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga'])
              .catchError((_) => ProcessResult(0, 0, '', '')),
        );
      }
    } catch (_) {
      // Never crash clinical UI if OS sound utility is unavailable.
    }
  }

  void stopAlarm() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
  }

  void dispose() {
    stopAlarm();
  }
}
