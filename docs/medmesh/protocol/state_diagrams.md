# MedMesh State Transition Specification

This document details the state machines governing the message lifecycle and device operations.

---

## 1. Message Lifecycle State Machine

Each `MeshMessage` transitions through specific security and network states from creation to ultimate delivery and garbage collection.

```mermaid
stateDiagram-v2
    [*] --> Queued : Patient AI generates SOS / Health Alert
    Queued --> Encrypted : MessageEncryptor generates Ephemeral X25519 & AES key
    Encrypted --> Stored : Saved to Isar DB (MessageState.stored)
    Stored --> Relayed : ConnectionScheduler handshakes with peer + sends chunked payload
    Relayed --> Delivered : Reaches doctor device
    Delivered --> Acknowledged : Doctor sends back Delivery ACK packet
    Acknowledged --> Deleted : Cleaned up during periodic database pruning
    Stored --> Deleted : TTL Expiration (24-48 hours depending on priority)
```

---

## 2. Device Scan Scheduler State Machine

Adjusts scanning window and duty cycles depending on battery thresholds and active alert priority.

```mermaid
stateDiagram-v2
    [*] --> Idle : App Initialized

    state DutyCycle {
        Idle --> Scanning : Timer triggers scan interval
        Scanning --> Discovered : Peer advertises MedMesh service UUID
        Discovered --> Syncing : Handshake + bloom filter inventory exchange
        Syncing --> Rest : Handshake complete / Disconnect
        Rest --> Scanning : Sleep interval elapsed
    }

    state EmergencyEscalation {
        DutyCycle --> SOS_Active : SOS / Critical Message queued
        SOS_Active --> DutyCycle : Alert cancelled / ACK received
    }
    
    state BatterySave {
        DutyCycle --> LowBatteryScan : Battery < 20%
        LowBatteryScan --> StopScanning : Battery < 5%
    }
```
