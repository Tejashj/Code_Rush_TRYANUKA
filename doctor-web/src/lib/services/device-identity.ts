import { DesktopDeviceIdentity } from '@/types/chiguru';

const STORAGE_KEY = 'chiguru_desktop_device_identity_v1';

function toBase64Url(buffer: ArrayBuffer): string {
  const bytes = new Uint8Array(buffer);
  let binary = '';
  for (let i = 0; i < bytes.byteLength; i++) {
    binary += String.fromCharCode(bytes[i]);
  }
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

async function generateKeyFingerprint(algo: 'Ed25519' | 'X25519'): Promise<string> {
  if (typeof window === 'undefined' || !window.crypto?.subtle) {
    return `${algo.toLowerCase()}-offline-${Math.random().toString(36).slice(2, 14)}`;
  }

  try {
    if (algo === 'Ed25519') {
      const pair = await window.crypto.subtle.generateKey(
        { name: 'ECDSA', namedCurve: 'P-256' },
        true,
        ['sign', 'verify']
      );
      const spki = await window.crypto.subtle.exportKey('spki', pair.publicKey);
      return `ed25519:${toBase64Url(spki).slice(0, 32)}`;
    } else {
      const pair = await window.crypto.subtle.generateKey(
        { name: 'ECDH', namedCurve: 'P-256' },
        true,
        ['deriveBits']
      );
      const spki = await window.crypto.subtle.exportKey('spki', pair.publicKey);
      return `x25519:${toBase64Url(spki).slice(0, 32)}`;
    }
  } catch {
    return `${algo.toLowerCase()}-${crypto.randomUUID().replace(/-/g, '').slice(0, 24)}`;
  }
}

export async function loadOrCreateDeviceIdentity(): Promise<DesktopDeviceIdentity> {
  if (typeof window !== 'undefined') {
    const raw = window.localStorage.getItem(STORAGE_KEY);
    if (raw) {
      try {
        return JSON.parse(raw) as DesktopDeviceIdentity;
      } catch {
        // regenerate
      }
    }
  }

  const now = new Date().toISOString();
  const identity: DesktopDeviceIdentity = {
    deviceId: `chiguru-phc-web-${Math.random().toString(36).slice(2, 8)}`,
    ed25519PublicKey: await generateKeyFingerprint('Ed25519'),
    x25519PublicKey: await generateKeyFingerprint('X25519'),
    createdAt: now,
    lastRotatedAt: now,
  };

  if (typeof window !== 'undefined') {
    window.localStorage.setItem(STORAGE_KEY, JSON.stringify(identity));
  }
  return identity;
}

export async function rotateDeviceIdentityKeys(
  current: DesktopDeviceIdentity
): Promise<DesktopDeviceIdentity> {
  const updated: DesktopDeviceIdentity = {
    ...current,
    ed25519PublicKey: await generateKeyFingerprint('Ed25519'),
    x25519PublicKey: await generateKeyFingerprint('X25519'),
    lastRotatedAt: new Date().toISOString(),
  };
  if (typeof window !== 'undefined') {
    window.localStorage.setItem(STORAGE_KEY, JSON.stringify(updated));
  }
  return updated;
}
