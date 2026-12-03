import 'dart:typed_data';
import 'dart:math';
import 'dart:convert';

/// Space-efficient Bloom filter for duplicate message detection.
///
/// Used during the BLE handshake to exchange which message IDs
/// each device already has, without sending the full ID list.
///
/// Parameters (k=3 hash functions, m=2048 bits):
/// - False positive rate: ~1% for up to 200 elements
/// - Size: 256 bytes (tiny BLE payload)
///
/// Protocol usage:
///   1. Before handshake: serialize filter to 256 bytes
///   2. Send to peer via [BleConstants.inventoryCharUuid]
///   3. Peer checks: for each local message ID, if NOT in bloom → need to send
class BloomFilter {
  /// Bit array size (must be divisible by 8)
  final int _bitSize;

  /// Number of hash functions
  final int _k;

  /// The bit array stored as bytes
  final Uint8List _bits;

  /// Number of items added to the filter
  int _count = 0;

  /// Creates a bloom filter with [bitSize] bits and [k] hash functions.
  /// Default: 2048 bits, 3 hash functions → ~1% FPR for 200 items
  BloomFilter({int bitSize = 2048, int k = 3})
      : _bitSize = bitSize,
        _k = k,
        _bits = Uint8List((bitSize / 8).ceil());

  /// Creates a bloom filter from serialized bytes (received from peer)
  factory BloomFilter.fromBytes(Uint8List bytes, {int k = 3}) {
    final filter = BloomFilter(bitSize: bytes.length * 8, k: k);
    filter._bits.setAll(0, bytes);
    return filter;
  }

  /// Add a message ID to the filter
  void add(String messageId) {
    for (final bitIndex in _hashIndices(messageId)) {
      final byteIndex = bitIndex ~/ 8;
      final bitOffset = bitIndex % 8;
      _bits[byteIndex] |= (1 << bitOffset);
    }
    _count++;
  }

  /// Check if a message ID might be in the filter.
  /// Returns true if POSSIBLY present, false if DEFINITELY absent.
  bool mightContain(String messageId) {
    for (final bitIndex in _hashIndices(messageId)) {
      final byteIndex = bitIndex ~/ 8;
      final bitOffset = bitIndex % 8;
      if ((_bits[byteIndex] & (1 << bitOffset)) == 0) {
        return false; // Definitely not present
      }
    }
    return true; // Possibly present (may be false positive)
  }

  /// Returns bit indices for [item] using k independent hash functions.
  /// Uses double-hashing: H(i, x) = H1(x) + i * H2(x) mod m
  List<int> _hashIndices(String item) {
    final bytes = utf8.encode(item);

    // Two independent hashes
    final h1 = _fnv1aHash(bytes);
    final h2 = _murmurHash(bytes);

    return List.generate(
      _k,
      (i) => ((h1 + i * h2).abs()) % _bitSize,
    );
  }

  int _fnv1aHash(List<int> bytes) {
    var hash = 2166136261;
    for (final b in bytes) {
      hash = (hash ^ b) * 16777619;
    }
    return hash;
  }

  int _murmurHash(List<int> bytes) {
    var h = 0xDEADBEEF;
    for (int i = 0; i < bytes.length; i++) {
      h = (h ^ bytes[i]) * 0x5bd1e995;
      h ^= h >> 15;
    }
    return h ^ (h >> 13);
  }

  /// Serialize the filter to bytes for BLE transmission
  Uint8List toBytes() => Uint8List.fromList(_bits);

  /// Number of items added
  int get count => _count;

  /// Size in bytes
  int get sizeBytes => _bits.length;

  /// Estimated false positive rate for current load
  double get falsePositiveRate {
    if (_count == 0) return 0.0;
    return pow(
      1 - exp(-_k * _count / _bitSize),
      _k.toDouble(),
    ).toDouble();
  }
}
