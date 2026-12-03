# MedMesh Public API Reference

## Overview

`MedMeshApi` is the **single integration point** for the maternal healthcare AI system. Import the SDK and call these methods — all networking, encryption, routing, and storage is handled internally.

```dart
import 'package:medmesh_sdk/medmesh_sdk.dart';
```

---

## Initialization

### `MedMeshApi.initialize()`

Must be called once during app startup before any other API method.

```dart
await MedMeshApi.instance.initialize(
  identity: myDeviceIdentity,     // DeviceIdentity (generated on first launch)
  keyRegistry: keyRegistry,       // PublicKeyRegistry (populated during handshakes)
  encryptor: messageEncryptor,
  decryptor: messageDecryptor,
  messageRepo: messageRepository,
  engine: relayNetworkEngine,
  doctorDeviceId: 'doctor-device-uuid',  // Target doctor's device ID
);
```

---

## Patient-Side API

### `raiseAlert(AlertPayload) → Future<String>`

Send an **SOS emergency alert** — highest priority, maximum replication, activates SOS scan mode.

Call when the AI detects a life-threatening condition.

```dart
final alertId = await MedMeshApi.instance.raiseAlert(
  AlertPayload(
    alertId: uuid.v4(),
    patientSessionId: 'session-abc123',  // anonymized
    riskScore: 0.97,
    riskCategory: 'CRITICAL — Pre-eclampsia detected',
    priority: MessagePriority.sos,
    recordedAt: DateTime.now().toUtc(),
    modelVersion: 'v2.1.0',
    systolicBp: 168.0,
    diastolicBp: 112.0,
    heartRate: 118.0,
    spo2: 93.1,
    temperature: 38.4,
    notes: 'Autoencoder MSE: 0.089 (threshold: 0.05)',
  ),
);
```

**Returns**: message UUID (for cancellation / status tracking)

---

### `sendEmergency(AlertPayload) → Future<String>`

Send a **CRITICAL priority** alert. Same as `raiseAlert` but CRITICAL instead of SOS.

---

### `sendHealthUpdate(AlertPayload) → Future<String>`

Send a **NORMAL priority** health update. Uses duty-cycled BLE scanning.

```dart
await MedMeshApi.instance.sendHealthUpdate(AlertPayload(
  riskScore: 0.12,
  riskCategory: 'LOW — Vitals within normal range',
  priority: MessagePriority.normal,
  ...
));
```

---

### `broadcast(AlertPayload, {priority}) → Future<List<String>>`

Send to **all known doctors** in the key registry.

```dart
final ids = await MedMeshApi.instance.broadcast(payload,
  priority: MessagePriority.high,
);
```

---

### `cancelAlert(String messageId) → Future<void>`

Mark a previously sent alert as expired (will be deleted from all stores).

```dart
await MedMeshApi.instance.cancelAlert(alertId);
```

---

## Doctor-Side API

### `receiveAlerts() → Stream<AlertPayload>`

**Reactive stream** of decrypted alert payloads destined for this device.

```dart
MedMeshApi.instance.receiveAlerts().listen((alert) {
  print('New alert: ${alert.riskCategory}');
  print('Risk: ${alert.riskScore}');
  print('HR: ${alert.heartRate} BPM');

  if (alert.priority == MessagePriority.sos) {
    showSosAlarm(alert);
  }
});
```

Only alerts encrypted for this device's public key are decrypted and emitted. All others pass through silently.

---

### `acknowledge(String messageId) → Future<void>`

Mark an alert as acknowledged by the doctor.

```dart
await MedMeshApi.instance.acknowledge(alertId);
```

---

## AlertPayload Fields

| Field | Type | Required | Description |
|---|---|---|---|
| `alertId` | String | ✅ | UUID v4 |
| `patientSessionId` | String | ✅ | Anonymized session token |
| `riskScore` | double | ✅ | 0.0 – 1.0 (AI output) |
| `riskCategory` | String | ✅ | Human-readable risk label |
| `priority` | MessagePriority | ✅ | sos / critical / high / medium / normal / low |
| `recordedAt` | DateTime | ✅ | UTC timestamp of vitals recording |
| `modelVersion` | String | ✅ | AI model version string |
| `systolicBp` | double? | — | mmHg |
| `diastolicBp` | double? | — | mmHg |
| `heartRate` | double? | — | BPM |
| `spo2` | double? | — | Percentage |
| `temperature` | double? | — | Celsius |
| `fetalMovements` | int? | — | Count per hour |
| `notes` | String? | — | AI context notes |

---

## Integration Example (Maternal AI Bridge)

```dart
// In maternal_vitals_anomaly app — VitalsBridge
class VitalsBridge {
  final MedMeshApi _api = MedMeshApi.instance;

  Future<void> onAnomalyDetected({
    required double mse,
    required double reconstructionError,
    required VitalsReading vitals,
  }) async {
    final riskScore = (reconstructionError / 0.2).clamp(0.0, 1.0);
    final priority = riskScore > 0.9
        ? MessagePriority.sos
        : riskScore > 0.7
            ? MessagePriority.critical
            : riskScore > 0.5
                ? MessagePriority.high
                : MessagePriority.normal;

    final payload = AlertPayload(
      alertId: const Uuid().v4(),
      patientSessionId: vitals.sessionId,
      riskScore: riskScore,
      riskCategory: _buildRiskCategory(riskScore),
      priority: priority,
      recordedAt: vitals.timestamp,
      modelVersion: 'autoencoder-v2.1.0',
      systolicBp: vitals.systolicBp,
      diastolicBp: vitals.diastolicBp,
      heartRate: vitals.heartRate,
      spo2: vitals.spo2,
      temperature: vitals.temperature,
      notes: 'MSE: ${mse.toStringAsFixed(4)} '
             '(threshold: 0.05). '
             'Reconstruction error: ${reconstructionError.toStringAsFixed(4)}',
    );

    if (priority == MessagePriority.sos) {
      await _api.raiseAlert(payload);
    } else {
      await _api.sendEmergency(payload);
    }
  }
}
```
