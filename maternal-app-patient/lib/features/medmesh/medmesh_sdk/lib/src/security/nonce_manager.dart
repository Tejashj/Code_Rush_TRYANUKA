import 'dart:typed_data';
import 'package:logging/logging.dart';
import 'package:synchronized/synchronized.dart';

/// Nonce manager for AES-GCM nonce tracking and replay attack prevention.
///
/// Security properties:
/// - Each nonce is 96 bits (12 bytes), randomly generated
/// - Nonces are tracked in a time-windowed cache (±5 minutes of message creation)
/// - Any message with a seen nonce is rejected (replay prevention)
/// - Nonces are paired with message timestamps to bound the cache size
class NonceManager {
  static final _log = Logger('NonceManager');

  /// Time window for replay prevention (messages older than this are rejected)
  static const _replayWindow = Duration(minutes: 5);

  /// Cache of seen nonces: nonce_hex → received timestamp
  final Map<String, DateTime> _seenNonces = {};

  final _lock = Lock();

  /// Validate a nonce + timestamp pair.
  ///
  /// Returns true if the nonce is fresh (not seen before, within time window).
  /// Returns false if this is a replay (nonce already seen or too old).
  Future<bool> validate({
    required Uint8List nonce,
    required DateTime messageTimestamp,
  }) async {
    return _lock.synchronized(() {
      final now = DateTime.now().toUtc();

      // Reject messages outside the replay window
      final age = now.difference(messageTimestamp).abs();
      if (age > _replayWindow) {
        _log.warning(
          'Rejecting message: timestamp outside replay window (age: ${age.inSeconds}s)',
        );
        return false;
      }

      final nonceHex = _toHex(nonce);

      if (_seenNonces.containsKey(nonceHex)) {
        _log.warning('Replay attack detected: nonce already seen ($nonceHex)');
        return false;
      }

      // Mark as seen
      _seenNonces[nonceHex] = now;

      // Purge expired entries (keep cache bounded)
      _purgeExpired(now);

      return true;
    });
  }

  /// Record a nonce as seen (call after validation passes)
  Future<void> markSeen(Uint8List nonce) async {
    await _lock.synchronized(() {
      _seenNonces[_toHex(nonce)] = DateTime.now().toUtc();
    });
  }

  void _purgeExpired(DateTime now) {
    _seenNonces.removeWhere(
      (_, ts) => now.difference(ts) > _replayWindow * 2,
    );
  }

  String _toHex(Uint8List bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  /// Number of tracked nonces
  int get trackedCount => _seenNonces.length;
}
