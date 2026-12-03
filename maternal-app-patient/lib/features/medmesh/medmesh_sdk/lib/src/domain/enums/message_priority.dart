/// Priority levels for mesh messages.
/// Higher priority messages receive preferential treatment:
/// - Higher scan frequency
/// - Lower TTL reduction rate
/// - Higher replication count
/// - First in queue
enum MessagePriority {
  /// Normal informational messages
  low(0),

  /// Standard health updates
  normal(1),

  /// Elevated concern messages
  medium(2),

  /// High-risk health events
  high(3),

  /// Critical condition alerts
  critical(4),

  /// Life-threatening emergency — always processed first, maximum replication
  sos(5);

  final int level;
  const MessagePriority(this.level);

  /// Returns scan interval multiplier (lower = more frequent scanning)
  double get scanIntervalMultiplier => switch (this) {
        MessagePriority.sos => 0.1,
        MessagePriority.critical => 0.2,
        MessagePriority.high => 0.4,
        MessagePriority.medium => 0.6,
        MessagePriority.normal => 1.0,
        MessagePriority.low => 1.5,
      };

  /// Returns the maximum hop count (TTL) allowed for this priority
  int get maxHops => switch (this) {
        MessagePriority.sos => 100,
        MessagePriority.critical => 50,
        MessagePriority.high => 30,
        MessagePriority.medium => 20,
        MessagePriority.normal => 15,
        MessagePriority.low => 10,
      };

  /// Returns the maximum replication count for epidemic routing
  int get maxReplications => switch (this) {
        MessagePriority.sos => -1, // unlimited
        MessagePriority.critical => 20,
        MessagePriority.high => 10,
        MessagePriority.medium => 5,
        MessagePriority.normal => 3,
        MessagePriority.low => 2,
      };

  /// Returns TTL in hours for this priority
  int get ttlHours => switch (this) {
        MessagePriority.sos => 168, // 7 days
        MessagePriority.critical => 72,
        MessagePriority.high => 48,
        MessagePriority.medium => 24,
        MessagePriority.normal => 12,
        MessagePriority.low => 6,
      };
}
