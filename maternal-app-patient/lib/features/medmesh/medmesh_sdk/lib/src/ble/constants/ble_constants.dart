/// MedMesh BLE Protocol Constants
///
/// Custom GATT service and characteristic UUIDs for the MedMesh mesh network.
/// These UUIDs are registered and unique to MedMesh devices.
///
/// BLE Protocol Summary:
/// - Scan filter: MESH_SERVICE_UUID (only connect to MedMesh devices)
/// - Handshake: Advertisement → Discovery → Auth → Capability → Inventory → Transfer → ACK
/// - MTU: Negotiate up to 512 bytes for faster transfer
/// - Connection timeout: 8 seconds
/// - Max concurrent connections: 3 (battery optimization)
class BleConstants {
  BleConstants._();

  // ─── Service UUID ─────────────────────────────────────────────────────────
  /// Primary MedMesh GATT service UUID.
  /// All MedMesh devices advertise this service for discovery filtering.
  static const String meshServiceUuid =
      '6ba00001-0001-11ee-be56-0242ac120002';

  // ─── Characteristic UUIDs ─────────────────────────────────────────────────

  /// Device advertisement characteristic.
  /// Contains: deviceId (UUID) | role (1 byte) | protocolVersion (2 bytes)
  /// | signingPublicKey (32 bytes) | encryptionPublicKey (32 bytes)
  /// Properties: READ, NOTIFY
  static const String deviceAdvertCharUuid =
      '6ba00001-0002-11ee-be56-0242ac120002';

  /// Capability exchange characteristic.
  /// Contains: batteryLevel (1 byte) | maxMtu (2 bytes) | features (4 bytes bitmask)
  /// Properties: READ, WRITE
  static const String capabilityCharUuid =
      '6ba00001-0003-11ee-be56-0242ac120002';

  /// Message inventory characteristic.
  /// Write: Bloom filter of locally known message IDs (for efficient diff)
  /// Read: Peer's response bloom filter
  /// Properties: READ, WRITE
  static const String inventoryCharUuid =
      '6ba00001-0004-11ee-be56-0242ac120002';

  /// Message transfer characteristic.
  /// Write: Binary serialized [MeshMessage] (chunked if > MTU)
  /// Indicate: Transfer completion acknowledgement
  /// Properties: WRITE, INDICATE
  static const String transferCharUuid =
      '6ba00001-0005-11ee-be56-0242ac120002';

  /// ACK characteristic.
  /// Write: Message ID of delivered message (for delivery receipts)
  /// Properties: WRITE
  static const String ackCharUuid =
      '6ba00001-0006-11ee-be56-0242ac120002';

  // ─── Protocol Parameters ──────────────────────────────────────────────────

  /// Maximum time to complete a full handshake + transfer session
  static const Duration connectionTimeout = Duration(seconds: 10);

  /// Time to wait for GATT characteristic response
  static const Duration operationTimeout = Duration(seconds: 5);

  /// Target MTU size (negotiate with peer, BLE 5.0 supports up to 512)
  static const int targetMtu = 512;

  /// Maximum concurrent active BLE connections (balance battery vs. coverage)
  static const int maxConcurrentConnections = 3;

  /// Minimum RSSI threshold to attempt connection (avoid weak connections)
  static const int minRssiThreshold = -85; // dBm

  /// Base scan window duration (adaptive — reduced by battery optimizer)
  static const Duration baseScanWindow = Duration(seconds: 5);

  /// Base scan rest interval (adaptive)
  static const Duration baseScanInterval = Duration(seconds: 30);

  /// SOS mode scan window (maximum frequency for emergencies)
  static const Duration sosScanWindow = Duration(seconds: 10);

  /// SOS mode rest interval
  static const Duration sosScanInterval = Duration(seconds: 5);

  // ─── Protocol Version ─────────────────────────────────────────────────────
  static const int protocolVersion = 1;

  // ─── Feature Bitmask ──────────────────────────────────────────────────────
  static const int featureEncryption = 0x01;
  static const int featureCompression = 0x02;
  static const int featurePriorityRouting = 0x04;
  static const int featureBloomFilter = 0x08;
  static const int featureProphet = 0x10;

  /// Default feature set for all MedMesh devices
  static const int defaultFeatures =
      featureEncryption | featurePriorityRouting | featureBloomFilter | featureProphet;
}
