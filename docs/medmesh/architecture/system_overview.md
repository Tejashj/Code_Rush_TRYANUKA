# MedMesh System Architecture

## Overview

MedMesh is an infrastructure-free, delay-tolerant mesh communication framework for rural maternal healthcare. It enables encrypted emergency alerts to propagate between devices via Bluetooth Low Energy without Internet, cellular, or Wi-Fi infrastructure.

---

## 7-Layer Architecture

```mermaid
graph TD
    A["Presentation Layer — PatientApp | RelayApp | DoctorDashboard"]
    B["Application Layer — MedMeshApi | AlertService | SessionManager"]
    C["Mesh Networking Layer — RelayNetworkEngine | PeerHandshake | ConnectionScheduler"]
    D["Synchronization Layer — SyncProtocol | BloomFilter | SeenMessageCache"]
    E["Routing Engine — Hybrid (PRoPHET + Epidemic) | SprayAndWait | RoutingTable"]
    F["Security Layer — CryptoEngine | PKI | NonceManager | MessageEncryptor"]
    G["Storage Layer — Isar DB | MessageRepository | PeerRepository"]
    H["Platform Layer — BleTransport | BackgroundService | BatteryOptimizer"]
    I["Transport — Bluetooth LE 5.0 | Wi-Fi Aware (planned)"]

    A --> B --> C --> D --> E --> F --> G --> H --> I
```

---

## Component Interaction Sequence

```mermaid
sequenceDiagram
    participant AI as Maternal AI
    participant API as MedMeshApi
    participant Enc as MessageEncryptor
    participant Queue as MessageQueue
    participant Engine as RelayNetworkEngine
    participant BLE as BleScanner
    participant Peer as RelayDevice
    participant Doctor as DoctorDevice

    AI->>API: raiseAlert(AlertPayload)
    API->>Enc: encryptMessage(plaintext)
    Enc-->>API: MeshMessage encrypted
    API->>Queue: enqueue SOS
    API->>Engine: activateSosMode()
    Engine->>BLE: startScanning sosScanInterval
    BLE-->>Engine: PeerInfo discovered
    Engine->>Peer: handshake + transfer
    Peer->>Doctor: relay N hops
    Doctor->>API: receiveAlerts stream
    API-->>Doctor: AlertPayload decrypted
```

---

## Privacy by Design

Relay devices see ONLY:
- `message_id` — opaque UUID
- `ciphertext` — encrypted blob (unreadable)
- `ttl` — expiry timestamp
- `priority` — routing hint only
- `dest_id` — destination device ID

Relay devices NEVER see:
- Patient name or ID
- Vitals (BP, HR, SpO2, temperature)
- Medical condition or history
- Location data

---

## Routing Decision Tree

```mermaid
flowchart TD
    M[Incoming Message] --> P{Priority?}
    P -->|SOS / CRITICAL| E[Epidemic: flood ALL peers]
    P -->|HIGH| EL[Epidemic + hop limit]
    P -->|MEDIUM / NORMAL| PR[PRoPHET: P-peer greater than P-us]
    P -->|LOW| SW[Spray-and-Wait: L=2]
    E --> S[Store and Forward]
    EL --> S
    PR --> S
    SW --> S
    S --> TTL{TTL expired?}
    TTL -->|Yes| D[Delete]
    TTL -->|No| W[Wait for next BLE encounter]
    W --> S
```

---

## Monorepo Structure

```
medmesh/
├── packages/medmesh_sdk/       ← Core SDK
│   └── lib/src/
│       ├── domain/             ← Models, Interfaces, Enums
│       ├── security/           ← CryptoEngine, PKI
│       ├── storage/            ← Isar + repositories
│       ├── ble/                ← BLE transport
│       ├── routing/            ← All routing strategies
│       ├── messages/           ← Queue, factory, dedup
│       ├── network/            ← RelayNetworkEngine
│       ├── priority/           ← Priority + battery
│       ├── background/         ← Foreground service
│       └── api/                ← MedMeshApi facade
├── apps/
│   ├── patient_app/            ← Flutter Android
│   ├── relay_app/              ← Flutter Android
│   └── doctor_dashboard/       ← Flutter Desktop
├── tests/
│   ├── unit/
│   ├── integration/
│   └── simulation/
└── docs/
```
