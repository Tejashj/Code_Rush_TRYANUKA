import { createClient, SupabaseClient } from '@supabase/supabase-js';
import { ChiguruSchema, MedMeshEmergencyPacket } from '@/types/chiguru';
import { classifyCameraPpgPromotion } from '@/lib/clinical/thresholds';

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL ?? '';
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ?? '';

export const hasSupabaseConfig = Boolean(
  supabaseUrl &&
    supabaseAnonKey &&
    (supabaseUrl.startsWith('http://') || supabaseUrl.startsWith('https://'))
);

let cachedClient: SupabaseClient | null = null;

export function getSupabaseClient(): SupabaseClient | null {
  if (!hasSupabaseConfig) return null;
  if (!cachedClient) {
    cachedClient = createClient(supabaseUrl, supabaseAnonKey, {
      realtime: { params: { eventsPerSecond: 5 } },
    });
  }
  return cachedClient;
}

export async function acknowledgeAlertInSupabase(
  alertId: string,
  doctorId = 'doc-ananya'
): Promise<boolean> {
  const client = getSupabaseClient();
  if (!client) return false;
  const { error } = await client
    .from(ChiguruSchema.medmeshAlertsTable)
    .update({
      acknowledged: true,
      acknowledged_by_doctor_id: doctorId,
      acknowledged_at: new Date().toISOString(),
    })
    .eq('alert_id', alertId);
  return !error;
}

export async function assignDoctorInSupabase(
  patientId: string,
  doctorId: string
): Promise<boolean> {
  const client = getSupabaseClient();
  if (!client) return false;
  const { error } = await client
    .from(ChiguruSchema.profilesTable)
    .update({ doctor_id: doctorId })
    .eq('id', patientId);
  return !error;
}

export async function promoteCameraPpgToVitalsInSupabase(params: {
  patientId: string;
  estimatedSystolicBp: number;
  estimatedDiastolicBp: number;
  heartRateBpm: number;
  estimatedSpo2: number;
}): Promise<boolean> {
  const client = getSupabaseClient();
  if (!client) return false;
  const { riskScore, isAnomaly } = classifyCameraPpgPromotion(
    params.estimatedSystolicBp,
    params.estimatedSpo2
  );
  const { error } = await client.from(ChiguruSchema.vitalsLogsTable).insert({
    id: `ppg-vit-${Date.now()}`,
    patient_id: params.patientId,
    systolic_bp: params.estimatedSystolicBp,
    diastolic_bp: params.estimatedDiastolicBp,
    heart_rate: params.heartRateBpm,
    spo2: params.estimatedSpo2,
    risk_score: riskScore,
    severity: isAnomaly ? 'high' : 'low',
    source: 'Camera PPG (Doctor Verified)',
    recorded_at: new Date().toISOString(),
  });
  return !error;
}

export async function insertPriorityAshaAlertInSupabase(
  packet: MedMeshEmergencyPacket
): Promise<boolean> {
  const client = getSupabaseClient();
  if (!client) return false;
  const { error } = await client.from(ChiguruSchema.medmeshAlertsTable).insert({
    alert_id: packet.alertId,
    patient_id: packet.patientId,
    district: packet.district,
    device_id: packet.deviceId,
    alert_type: packet.alertType,
    risk_score: packet.riskScore,
    severity: packet.severity,
    priority_tier: packet.priorityTier,
    systolic_bp: packet.systolicBp,
    diastolic_bp: packet.diastolicBp,
    heart_rate: packet.heartRate,
    spo2: packet.spo2,
    temperature: packet.temperature,
    hop_count: packet.hopCount,
    notes: packet.notes,
    acknowledged: packet.acknowledged,
    recorded_at: packet.recordedAt,
  });
  return !error;
}
