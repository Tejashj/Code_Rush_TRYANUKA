/// Message lifecycle states in the DTN mesh network.
/// Messages transition through these states from creation to final disposition.
enum MessageState {
  /// Initial state — message created but not yet processed
  created,

  /// Message has been encrypted and signed
  encrypted,

  /// Message is in the priority queue waiting for a relay opportunity
  queued,

  /// Message is persisted in local storage (carry phase)
  stored,

  /// Message has been forwarded to at least one peer
  forwarded,

  /// Message has been received by this device from a peer
  received,

  /// An ACK has been received for this message
  acknowledged,

  /// Message confirmed delivered to the final destination
  delivered,

  /// Message TTL has expired — will be deleted
  expired,

  /// Message permanently deleted from storage
  deleted,
}
