# MedMesh BLE Protocol Specification

## Service Registration

| Field | Value |
|---|---|
| Service UUID | `6ba00001-0001-11ee-be56-0242ac120002` |
| Protocol Version | 1 |
| Target MTU | 512 bytes |
| Min RSSI Threshold | -85 dBm |
| Max Concurrent Connections | 3 |

---

## GATT Characteristic Layout

| # | UUID | Name | Properties | Payload |
|---|---|---|---|---|
| 1 | `...0002` | Device Advertisement | READ, NOTIFY | role(1) + proto(1) + deviceId(36) + sigKey(32) + encKey(32) |
| 2 | `...0003` | Capability Exchange | READ, WRITE | battery(1) + maxMtu(2) + features(4 bitmask) |
| 3 | `...0004` | Message Inventory | READ, WRITE | Bloom filter bytes (256 bytes) |
| 4 | `...0005` | Message Transfer | WRITE, INDICATE | Chunked serialized MeshMessage |
| 5 | `...0006` | ACK Transfer | WRITE | message_id bytes (UTF-8) |

---

## Feature Bitmask

| Bit | Value | Feature |
|---|---|---|
| 0 | `0x01` | End-to-End Encryption |
| 1 | `0x02` | Compression (reserved) |
| 2 | `0x04` | Priority Routing |
| 3 | `0x08` | Bloom Filter Sync |
| 4 | `0x10` | PRoPHET Routing |

Default: `0x1D` (Encryption + Priority + Bloom + PRoPHET)

---

## 7-Step Handshake Protocol

```mermaid
sequenceDiagram
    participant A as Device A (Initiator)
    participant B as Device B (Responder)

    Note over A,B: Step 1: Advertisement
    B->>A: BLE Advertisement (meshServiceUuid)

    Note over A,B: Step 2: Discovery
    A->>B: GATT Connect + MTU Negotiate (512)

    Note over A,B: Step 3: Authentication
    A->>B: Read DeviceAdvertChar (deviceId, role, pubKeys)
    B->>A: Read DeviceAdvertChar (deviceId, role, pubKeys)

    Note over A,B: Step 4: Capability Exchange
    A->>B: Write CapabilityChar (battery, MTU, features)
    B->>A: Read CapabilityChar

    Note over A,B: Step 5: Message Inventory
    A->>B: Write InventoryChar (Bloom filter of A's known IDs)
    A->>B: Read InventoryChar (B's Bloom filter)

    Note over A,B: Step 6: Transfer Missing Messages
    A->>B: Write TransferChar (messages B doesn't have)
    B->>A: Write TransferChar (messages A doesn't have)

    Note over A,B: Step 7: Acknowledgement + Disconnect
    A->>B: Write AckChar (messageId) for delivered messages
    A->>B: GATT Disconnect
```

---

## Timing Budget

| Step | Target Time |
|---|---|
| BLE Connect + MTU | ≤ 1.5s |
| Auth + Capability | ≤ 0.5s |
| Bloom filter exchange | ≤ 0.2s |
| Transfer (1 message ~500 bytes) | ≤ 1.0s |
| ACK + Disconnect | ≤ 0.3s |
| **Total (1 message)** | **≤ 3.5s** |

---

## Adaptive Scan Schedule

| Priority | Scan Window | Rest Interval |
|---|---|---|
| SOS | 10s | 5s |
| CRITICAL | 5s | 10s |
| HIGH | 4s | 14s |
| MEDIUM | 3s | 18s |
| NORMAL | 2s | 30s |
| LOW | 2s | 45s |
| Idle | 1s | 120s |

> Exponential backoff multiplier (1.0×–8.0×) applied on connection failures.
