# MedMesh STRIDE Threat Model

MedMesh enforces a **Zero-Trust Network Architecture** because relay nodes are untrusted third-party devices. 

---

## STRIDE Threat Analysis

### 1. Spoofing
- **Threat**: Attackers could advertise fake doctor or relay services to intercept alerts.
- **Mitigation**: All devices must share their static public keys during the handshaking step. The patient application pins the Doctor's public key upon setup. Relays cannot intercept payloads due to end-to-end encryption.

### 2. Tampering
- **Threat**: Intermediate relays could modify vital fields or health values.
- **Mitigation**: Authenticated encryption via **AES-256-GCM** ensures any modification to the ciphertext is detected immediately during decryption (AEAD tag validation will fail, throwing an error). Furthermore, the entire message metadata is protected by an Ed25519 signature of the sender.

### 3. Repudiation
- **Threat**: A patient app claims they didn't send an alert, or a doctor claims they never received it.
- **Mitigation**: Every message is signed using the sender's private Ed25519 key, providing non-repudiation. Receipts are signed by the doctor.

### 4. Information Disclosure
- **Threat**: Relays read patient information, vitals, or medical conditions.
- **Mitigation**: Only the ciphertext, TTL, destination ID, and priority are readable by relays. Patient name, vitals, and diagnostic details are hidden inside the encrypted payload. Relays have no access to private X25519 keys of the doctor.

### 5. Denial of Service (DoS)
- **Threat**: Malicious nodes flood the network with fake messages to exhaust storage or battery.
- **Mitigation**:
  - **Duplicate suppression** via Bloom filters and SeenMessageCache.
  - **TTL constraints**: Messages are automatically pruned when expired.
  - **Maximum hop count** limits propagation of stale messages.

### 6. Elevation of Privilege
- **Threat**: Relay nodes attempt to register as Doctor nodes to read decrypted payloads.
- **Mitigation**: Only known doctor keys configured in the patient registry can be used as recipient keys. A doctor node cannot decrypt messages unless they possess the corresponding private X25519 key.
