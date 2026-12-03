# MedMesh Security Model & Threat Analysis

## Cryptographic Design

### Key Material Per Device

| Key | Algorithm | Size | Purpose |
|---|---|---|---|
| Signing Private Key | Ed25519 | 32 bytes | Sign outgoing messages |
| Signing Public Key | Ed25519 | 32 bytes | Distributed to peers for verification |
| Encryption Private Key | X25519 | 32 bytes | ECDH decryption of incoming messages |
| Encryption Public Key | X25519 | 32 bytes | Distributed to peers for encryption |

### Hybrid Encryption Flow

```
Patient → Encrypt for Doctor:

1. Generate ephemeral X25519 keypair (per-message)
2. ECDH(ephemeral_priv, doctor_x25519_pub) → shared_secret
3. HKDF-SHA256(shared_secret, nonce, "medmesh-aes-key") → aes_key (256-bit)
4. AES-256-GCM.Encrypt(plaintext, aes_key, nonce) → (ciphertext, mac)
5. Output: [ephemeral_pub(32) | nonce(12) | ciphertext | mac(16)]
6. Ed25519.Sign(message_id || nonce || sha256(ciphertext)) → signature

Relay → Store opaque blob (cannot decrypt):
  { message_id, ttl, priority, dest_id, ciphertext_blob, signature }

Doctor → Decrypt:
1. Extract ephemeral_pub from blob
2. ECDH(doctor_x25519_priv, ephemeral_pub) → shared_secret
3. HKDF-SHA256 → aes_key
4. Verify SHA-256(ciphertext) == payloadChecksum
5. Ed25519.Verify(signature, patient_signing_pub)
6. AES-256-GCM.Decrypt(ciphertext, aes_key, nonce) → plaintext
```

---

## Threat Model

### Threats and Mitigations

| Threat | Mitigation |
|---|---|
| **Eavesdropping** | All payloads AES-256-GCM encrypted; relay sees only ciphertext |
| **Message Tampering** | AES-GCM AEAD provides integrity (any bit flip → authentication failure) |
| **Replay Attacks** | NonceManager: 96-bit random nonce + 5-minute timestamp window |
| **Impersonation** | Ed25519 signature verified before decryption; only known public keys trusted |
| **Spoofing** | BLE service UUID filter + public key pinning during handshake |
| **Unauthorized Relay** | Relays cannot decrypt; they only carry the encrypted blob |
| **Man-in-the-Middle** | X25519 ECDH + Ed25519 signature chain prevents MITM |
| **Packet Injection** | Signature verification rejects unsigned messages |
| **DoS (storage flood)** | TTL enforcement + storage limits; expired messages auto-deleted |
| **Duplicate Flood** | Bloom filter + SeenMessageCache reject duplicates at O(1) cost |

---

## Out-of-Scope Threats

| Threat | Reason |
|---|---|
| Physical device compromise | Requires device encryption (OS-level) |
| Side-channel attacks | Out of scope for v1 |
| Nation-state attackers | Ed25519 + AES-256 provides post-quantum resistance path via X-Wing later |

---

## Key Storage

Private keys are stored in **Isar** with a separate encryption layer:
- Encryption key derived from Android Keystore-backed hardware key
- Keys never leave the device in plaintext
- Public keys are freely shareable (exchanged during BLE handshake)

---

## Relay Privacy Guarantee

A relay device stores the following per message:

```
{
  "id": "uuid-v4",
  "ttl": "2026-07-28T10:30:00Z",
  "priority": "CRITICAL",
  "dest_id": "doctor-device-uuid",
  "ciphertext": "<256 bytes of random-looking encrypted data>",
  "signature": "<64 bytes Ed25519 signature>"
}
```

**No patient name, no vitals, no condition, no location.**

Even if a relay device is compromised and an attacker reads its Isar database, they learn only that encrypted medical alerts exist — nothing about patient identity or health status.
