import { FirebaseApp, getApps, initializeApp } from 'firebase/app';
import {
  doc,
  Firestore,
  getFirestore,
  setDoc,
} from 'firebase/firestore';

const firebaseConfig = {
  apiKey: process.env.NEXT_PUBLIC_FIREBASE_API_KEY ?? '',
  authDomain: process.env.NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN ?? '',
  projectId: process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID ?? '',
  storageBucket: process.env.NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET ?? '',
  messagingSenderId: process.env.NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID ?? '',
  appId: process.env.NEXT_PUBLIC_FIREBASE_APP_ID ?? '',
};

export const hasFirebaseConfig = Boolean(
  firebaseConfig.apiKey && firebaseConfig.projectId
);

let cachedApp: FirebaseApp | null = null;
let cachedDb: Firestore | null = null;

export function getFirestoreClient(): Firestore | null {
  if (!hasFirebaseConfig) return null;
  if (!cachedApp) {
    cachedApp = getApps().length > 0 ? getApps()[0] : initializeApp(firebaseConfig);
  }
  if (!cachedDb) {
    cachedDb = getFirestore(cachedApp);
  }
  return cachedDb;
}

export async function writeDispatchAckToFirestore(params: {
  alertId: string;
  patientId: string;
  doctorId: string;
}): Promise<boolean> {
  const db = getFirestoreClient();
  if (!db) return false;
  try {
    await setDoc(doc(db, 'dispatch_acks', params.alertId), {
      alert_id: params.alertId,
      patient_id: params.patientId,
      doctor_id: params.doctorId,
      acknowledged_at: new Date().toISOString(),
    });
    return true;
  } catch {
    return false;
  }
}

export async function writeDoctorInstructionToFirestore(params: {
  patientId: string;
  ashaWorkerName: string;
  urgency: string;
  instruction: string;
}): Promise<boolean> {
  const db = getFirestoreClient();
  if (!db) return false;
  try {
    const id = `instr-${params.patientId}-${Date.now()}`;
    await setDoc(doc(db, 'doctor_instructions', id), {
      id,
      patient_id: params.patientId,
      asha_worker_name: params.ashaWorkerName,
      urgency: params.urgency,
      instruction: params.instruction,
      created_at: new Date().toISOString(),
    });
    return true;
  } catch {
    return false;
  }
}
