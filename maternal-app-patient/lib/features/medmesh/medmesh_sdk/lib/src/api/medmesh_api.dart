import 'dart:convert';
import 'dart:typed_data';
import 'package:logging/logging.dart';
import 'package:uuid/uuid.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/mesh_message.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/alert_payload.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_priority.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/enums/message_state.dart';
import '../messages/message_factory.dart';
import '../security/message_encryptor.dart';
import '../security/message_decryptor.dart';
import '../security/pki/device_identity.dart';
import '../security/pki/public_key_registry.dart';
import '../storage/repositories/message_repository.dart';
import '../network/relay_network_engine.dart';

/// **MedMesh Public API**
///
/// This is the ONLY interface the maternal healthcare AI needs to use.
/// All mesh networking, encryption, routing, and storage is handled internally.
///
/// Usage (patient device):
/// ```dart
/// final api = MedMeshApi.instance;
/// await api.initialize(role: PeerRole.patient, doctorDeviceId: 'doctor-uuid');
///
/// // When AI detects SOS condition:
/// await api.sendEmergency(AlertPayload(...));
///
/// // Normal health update:
/// await api.sendHealthUpdate(AlertPayload(...));
/// ```
///
/// Usage (doctor device):
/// ```dart
/// api.receiveAlerts().listen((alert) {
///   print('Alert received: ${alert.riskCategory}');
/// });
/// ```
class MedMeshApi {
  static final _log = Logger('MedMeshApi');
  static MedMeshApi? _instance;

  static MedMeshApi get instance {
    _instance ??= MedMeshApi._();
    return _instance!;
  }

  MedMeshApi._();

  DeviceIdentity? _identity;
  PublicKeyRegistry? _keyRegistry;
  MessageEncryptor? _encryptor;
  MessageDecryptor? _decryptor;
  MessageRepository? _messageRepo;
  RelayNetworkEngine? _engine;
  String? _doctorDeviceId;

  bool _initialized = false;
  bool get isInitialized => _initialized;

  /// Initialize the MedMesh API.
  ///
  /// Must be called once before any other API method.
  /// [identity] is this device's cryptographic identity.
  /// [doctorDeviceId] is the doctor's device ID for routing.
  Future<void> initialize({
    required DeviceIdentity identity,
    required PublicKeyRegistry keyRegistry,
    required MessageEncryptor encryptor,
    required MessageDecryptor decryptor,
    required MessageRepository messageRepo,
    required RelayNetworkEngine engine,
    String? doctorDeviceId,
  }) async {
    _identity = identity;
    _keyRegistry = keyRegistry;
    _encryptor = encryptor;
    _decryptor = decryptor;
    _messageRepo = messageRepo;
    _engine = engine;
    _doctorDeviceId = doctorDeviceId;
    _initialized = true;
    _log.info('MedMeshApi initialized for device: ${identity.deviceId}');
  }

  void _assertInitialized() {
    if (!_initialized) {
      throw StateError('MedMeshApi not initialized. Call initialize() first.');
    }
  }

  // ─── Patient-Side API ──────────────────────────────────────────────────────

  /// Raise an SOS emergency alert — highest priority, maximum replication.
  ///
  /// Call this when the AI detects a life-threatening condition.
  /// The mesh network will immediately switch to maximum scan mode.
  Future<String> raiseAlert(AlertPayload payload) async {
    _assertInitialized();
    return _sendAlert(payload, MessagePriority.sos);
  }

  /// Send an emergency (critical priority) alert.
  Future<String> sendEmergency(AlertPayload payload) async {
    _assertInitialized();
    return _sendAlert(payload, MessagePriority.critical);
  }

  /// Send a routine health update (normal priority).
  Future<String> sendHealthUpdate(AlertPayload payload) async {
    _assertInitialized();
    return _sendAlert(payload, MessagePriority.normal);
  }

  /// Broadcast a message to all known doctors in the network.
  Future<List<String>> broadcast(AlertPayload payload,
      {MessagePriority priority = MessagePriority.medium}) async {
    _assertInitialized();
    final ids = <String>[];
    for (final deviceId in _keyRegistry!.knownDevices) {
      final id = await _sendAlertToDevice(payload, priority, deviceId);
      ids.add(id);
    }
    return ids;
  }

  /// Cancel a previously sent alert (marks it as expired immediately).
  Future<void> cancelAlert(String messageId) async {
    _assertInitialized();
    final message = await _messageRepo!.findById(messageId);
    if (message != null) {
      final cancelled = message.withState(MessageState.expired);
      await _messageRepo!.save(cancelled);
      _log.info('Alert cancelled: $messageId');
    }
  }

  // ─── Doctor-Side API ───────────────────────────────────────────────────────

  /// Stream of decrypted alert payloads received by this device.
  /// Only works on the device designated as the destination.
  Stream<AlertPayload> receiveAlerts() {
    _assertInitialized();
    return _messageRepo!.incomingMessages
        .where((m) => m.destinationDeviceId == _identity!.deviceId)
        .asyncMap(_decryptToPayload)
        .where((p) => p != null)
        .cast<AlertPayload>();
  }

  /// Acknowledge receipt of a message.
  Future<void> acknowledge(String messageId) async {
    _assertInitialized();
    final message = await _messageRepo!.findById(messageId);
    if (message != null) {
      await _messageRepo!.save(message.withState(MessageState.acknowledged));
      _log.info('Acknowledged message: $messageId');
    }
  }

  // ─── Internal ─────────────────────────────────────────────────────────────

  Future<String> _sendAlert(
      AlertPayload payload, MessagePriority priority) async {
    final destId = _doctorDeviceId;
    if (destId == null) throw StateError('No doctor device ID configured');
    return _sendAlertToDevice(payload, priority, destId);
  }

  Future<String> _sendAlertToDevice(
    AlertPayload payload,
    MessagePriority priority,
    String destinationDeviceId,
  ) async {
    // Create the base message
    var message = MessageFactory.createAlertMessage(
      sourceDeviceId: _identity!.deviceId,
      destinationDeviceId: destinationDeviceId,
      priority: priority,
    );

    // Serialize the payload
    final plaintext = utf8.encode(jsonEncode(payload.toJson()));

    // Encrypt and sign
    message = await _encryptor!.encryptMessage(
      message: message,
      plaintext: Uint8List.fromList(plaintext),
    );

    // Store in local queue
    final queued = message.withState(MessageState.queued);
    await _messageRepo!.save(queued);

    // Activate SOS mode if needed
    if (priority == MessagePriority.sos ||
        priority == MessagePriority.critical) {
      await _engine!.activateSosMode();
    }

    _log.info(
      'Alert queued: ${message.id} [${priority.name}] → $destinationDeviceId',
    );
    return message.id;
  }

  Future<AlertPayload?> _decryptToPayload(MeshMessage message) async {
    try {
      final result = await _decryptor!.decryptMessage(message);
      if (!result.success) {
        _log.warning('Decryption failed for ${message.id}: ${result.errorReason}');
        return null;
      }
      final json = jsonDecode(utf8.decode(result.plaintext!)) as Map<String, dynamic>;
      return AlertPayload.fromJson(json);
    } catch (e) {
      _log.severe('Payload decryption error for ${message.id}: $e');
      return null;
    }
  }
}
