/// MedMesh SDK — Infrastructure-Free Secure Delay-Tolerant Mesh Communication
///
/// Public API surface. Import only this file in consuming apps:
/// ```dart
/// import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/medmesh_sdk.dart';
/// ```


// ─── Public API ────────────────────────────────────────────────────────────
export 'src/api/medmesh_api.dart';

// ─── Domain Models ─────────────────────────────────────────────────────────
export 'src/domain/models/mesh_message.dart';
export 'src/domain/models/peer_info.dart';
export 'src/domain/models/alert_payload.dart';
export 'src/domain/models/delivery_receipt.dart';
export 'src/domain/models/encounter_record.dart';
export 'src/domain/models/routing_entry.dart';

// ─── Enums ─────────────────────────────────────────────────────────────────
export 'src/domain/enums/message_priority.dart';
export 'src/domain/enums/message_state.dart';
export 'src/domain/enums/peer_role.dart';
export 'src/domain/enums/routing_algorithm.dart';

// ─── Interfaces ────────────────────────────────────────────────────────────
export 'src/domain/interfaces/i_crypto_engine.dart';
export 'src/domain/interfaces/i_message_store.dart';
export 'src/domain/interfaces/i_peer_store.dart';
export 'src/domain/interfaces/i_routing_strategy.dart';
export 'src/domain/interfaces/i_transport.dart';

// ─── Security ──────────────────────────────────────────────────────────────
export 'src/security/crypto_engine.dart';
export 'src/security/key_pair_manager.dart';
export 'src/security/message_encryptor.dart';
export 'src/security/message_decryptor.dart';
export 'src/security/nonce_manager.dart';
export 'src/security/pki/device_identity.dart';
export 'src/security/pki/public_key_registry.dart';

// ─── Storage ───────────────────────────────────────────────────────────────
export 'src/storage/isar_database.dart';
export 'src/storage/repositories/message_repository.dart';
export 'src/storage/repositories/peer_repository.dart';

// ─── BLE ───────────────────────────────────────────────────────────────────
export 'src/ble/ble_scanner.dart';
export 'src/ble/peer_session.dart';
export 'src/ble/constants/ble_constants.dart';

// ─── Routing ───────────────────────────────────────────────────────────────
export 'src/routing/routing_engine.dart';
export 'src/routing/strategies/epidemic_routing.dart';
export 'src/routing/strategies/spray_and_wait.dart';
export 'src/routing/strategies/prophet_routing.dart';
export 'src/routing/strategies/hybrid_routing.dart';

// ─── Messages ──────────────────────────────────────────────────────────────
export 'src/messages/message_factory.dart';
export 'src/messages/message_queue.dart';
export 'src/messages/expiry_manager.dart';
export 'src/messages/deduplication/bloom_filter.dart';
export 'src/messages/deduplication/seen_message_cache.dart';

// ─── Network ───────────────────────────────────────────────────────────────
export 'src/network/relay_network_engine.dart';
export 'src/network/connection_scheduler.dart';

// ─── Priority & Battery ────────────────────────────────────────────────────
export 'src/priority/priority_engine.dart';
export 'src/priority/battery_optimizer.dart';

// ─── Background ────────────────────────────────────────────────────────────
export 'src/background/mesh_background_service.dart';
