# MedMesh Developer Guide

Welcome to the MedMesh developer guide. This document explains the codebase, how to use the SDK, and how to write custom components.

---

## 1. Using the SDK Public API

The SDK public API surface is exposed entirely through `MedMeshApi`. 

### Initialization
```dart
import 'package:medmesh_sdk/medmesh_sdk.dart';

final api = MedMeshApi.instance;
await api.initialize(
  identity: myIdentity,
  keyRegistry: myKeyRegistry,
  encryptor: myEncryptor,
  decryptor: myDecryptor,
  messageRepo: myMessageRepo,
  engine: myNetworkEngine,
  doctorDeviceId: 'doctor-device-uuid',
);
```

### Raising an SOS Alert
```dart
final payload = AlertPayload(
  alertId: 'alert-uuid',
  patientId: 'patient-uuid',
  vitals: {'heartRate': 120, 'bloodPressure': '140/90'},
  riskCategory: 'High',
  timestamp: DateTime.now(),
);

// Triggers aggressive scanning and epidemic routing
await api.raiseAlert(payload);
```

---

## 2. Implementing a Custom Routing Strategy

You can add new routing engines by implementing the `IRoutingStrategy` interface:

```dart
abstract class IRoutingStrategy {
  String get algorithmName;

  /// Select which messages should be forwarded to the encountered peer
  List<MeshMessage> selectMessagesForPeer({
    required PeerInfo peer,
    required List<MeshMessage> localStore,
    required Set<String> peerKnownIds,
  });

  /// Hook triggered after an encounter completes
  Future<void> onEncounter(PeerInfo peer);

  /// Hook triggered when a delivery ACK is received
  Future<void> onAcknowledgement(String messageId, String deliveredTo);
}
```

Register the new strategy in `RoutingEngine`'s constructor and enums inside `packages/medmesh_sdk/lib/src/domain/enums/routing_algorithm.dart`.

---

## 3. Database Migration / Schema Changes

When changing storage schemas under `packages/medmesh_sdk/lib/src/storage/schemas/`:
1. Run build runner to regenerate schema helper files:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
2. Verify that unit tests pass.
