# MedMesh Offline Database Schema

MedMesh uses **Isar** as its local, high-performance, offline-first encrypted database. 

Below is the database schema specification.

---

## 1. Message Schema (`MeshMessage`)

Stores all encrypted payloads (both queued for relay, carrier transit, or received locally).

### Table Structure
- **id** (`String`, Primary Key): UUID of the message.
- **protocolVersion** (`Int`): Protocol version (default: 1).
- **sourceDeviceId** (`String`, Indexed): The device that created the alert.
- **destinationDeviceId** (`String`, Indexed): The doctor/recipient device ID.
- **priority** (`String`): Priority level enum (`sos`, `critical`, `high`, `medium`, `normal`, `low`).
- **state** (`String`): Lifecycle state (`queued`, `encrypted`, `stored`, `relayed`, `delivered`, `acknowledged`, `expired`).
- **hopCount** (`Int`): Number of hops traversed.
- **maxHops** (`Int`): TTL limit in hops.
- **createdAt** (`DateTime`): Time of creation.
- **expiresAt** (`DateTime`, Indexed): Expire time (for automatic deletion).
- **updatedAt** (`DateTime`): Last modified time.
- **encryptedPayload** (`List<Byte>`): The AES-256-GCM ciphertext.
- **signature** (`List<Byte>`): Ed25519 digital signature.
- **ephemeralPublicKey** (`List<Byte>`): Ephemeral X25519 public key.
- **nonce** (`List<Byte>`): 12-byte random nonce.
- **payloadChecksum** (`String`): SHA-256 checksum of ciphertext.
- **replicationCount** (`Int`): Remaining replicates for Spray-and-Wait routing.

### Indexes
- Single Index on `sourceDeviceId`
- Single Index on `destinationDeviceId`
- Single Index on `expiresAt` (for fast TTL pruning)

---

## 2. Peer Schema (`PeerInfo`)

Tracks encountered peer nodes, roles, and metrics to optimize routing decisions.

### Table Structure
- **deviceId** (`String`, Primary Key): UUID of the peer device.
- **role** (`String`): Peer role (`patient`, `relay`, `doctor`).
- **signingPublicKey** (`List<Byte>`): Ed25519 signing public key.
- **encryptionPublicKey** (`List<Byte>`): X25519 encryption public key.
- **lastEncountered** (`DateTime`): Timestamp of the last encounter.
- **batteryPercent** (`Int`): Peer's battery level (0-100).
- **hasUnusedAcks** (`Bool`): Indicator for pending acknowledgement sync.

---

## 3. Routing Table Schema (`RoutingEntry`)

Holds predictability values for PRoPHET routing calculations.

### Table Structure
- **destinationDeviceId** (`String`, Primary Key): Peer device ID.
- **deliveryPredictability** (`Double`): Predictability value `P(us, dest) ∈ [0, 1]`.
- **lastUpdated** (`DateTime`): Timestamp of the last predictability update.
- **encounterCount** (`Int`): Total count of direct encounters.

---

## 4. Encounter Record Schema (`EncounterRecord`)

Logged logs of direct BLE link meetings for diagnostic analytics.

### Table Structure
- **id** (`Int`, Auto-increment): Primary key.
- **peerDeviceId** (`String`): UUID of the encountered peer.
- **timestamp** (`DateTime`): Time of connection.
- **durationMs** (`Int`): Handshake connection duration.
- **messagesTransferred** (`Int`): Count of messages sent/received.
