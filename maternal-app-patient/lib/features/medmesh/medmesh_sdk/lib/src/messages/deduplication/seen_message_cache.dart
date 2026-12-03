import 'package:logging/logging.dart';

/// LRU cache of recently seen message IDs.
///
/// Used alongside [BloomFilter] for exact duplicate detection.
/// The bloom filter provides O(1) probabilistic lookup across all stored
/// messages; this cache provides exact O(1) lookup for recently forwarded IDs.
class SeenMessageCache {

  final int maxSize;

  /// LRU-ordered set of message IDs
  final _cache = <String, DateTime>{};

  /// How long to remember a message ID
  final Duration retention;

  SeenMessageCache({
    this.maxSize = 1000,
    this.retention = const Duration(hours: 48),
  });

  /// Mark a message ID as seen
  void markSeen(String messageId) {
    _cache[messageId] = DateTime.now().toUtc();
    _evictIfNeeded();
  }

  /// Returns true if this message ID has been seen recently
  bool hasSeen(String messageId) {
    final ts = _cache[messageId];
    if (ts == null) return false;

    // Check if the cached entry has expired
    if (DateTime.now().toUtc().difference(ts) > retention) {
      _cache.remove(messageId);
      return false;
    }
    return true;
  }

  void _evictIfNeeded() {
    while (_cache.length > maxSize) {
      // Remove oldest entry (LinkedHashMap preserves insertion order)
      final oldestKey = _cache.keys.first;
      _cache.remove(oldestKey);
    }

    // Also prune expired entries periodically
    final now = DateTime.now().toUtc();
    _cache.removeWhere((_, ts) => now.difference(ts) > retention);
  }

  int get size => _cache.length;

  void clear() => _cache.clear();
}
