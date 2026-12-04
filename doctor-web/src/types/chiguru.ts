import { z } from 'zod';

// ============================================================================
// Enums & Constants (Ported from packages/chiguru_shared)
// ============================================================================

export type RiskSeverity = 'low' | 'moderate' | 'high' | 'critical';

export const RiskSeveritySchema = z.enum(['low', 'moderate', 'high', 'critical']);

export function riskSeverityFromScore(score0To100: number): RiskSeverity {
  const clamped = Math.max(0, Math.min(100, score0To100));
  if (clamped >= 80) return 'critical';
  if (clamped >= 50) return 'high';
  if (clamped >= 25) return 'moderate';
  return 'low';
}

export function riskSeverityDisplayLabel(severity: RiskSeverity): string {
  switch (severity) {
    case 'low':
      return 'LOW RISK';
    case 'moderate':
      return 'MODERATE RISK';
    case 'high':
      return 'HIGH RISK';
    case 'critical':
      return 'CRITICAL RISK';
  }
}

export function riskSeverityPriorityTier(severity: RiskSeverity): 'P0' | 'P1' | 'P2' | 'P3' {
  switch (severity) {
    case 'critical':
      return 'P0';
    case 'high':
      return 'P1';
    case 'moderate':
      return 'P2';
    case 'low':
      return 'P3';
  }
}

export type ChiguruUserRole = 'patient' | 'asha_worker' | 'doctor';

export const ChiguruSchema = {
  profilesTable: 'profiles',
  ashaAssignmentsTable: 'asha_assignments',
  vitalsLogsTable: 'vitals_logs',
  epdsAssessmentsTable: 'epds_assessments',
  subjectiveCheckinsTable: 'subjective_checkins',
  prescriptionsTable: 'prescriptions',
  medmeshAlertsTable: 'medmesh_alerts',
  appointmentsTable: 'appointments',
  dailyLogsTable: 'daily_logs',
  biometricDataTable: 'biometric_data',
  digitalTwinForecastsTable: 'digital_twin_forecasts',
  voiceTriageLogsTable: 'voice_triage_logs',
  anemiaScreeningsTable: 'anemia_screenings',
  cameraPpgLogsTable: 'camera_ppg_logs',
  dopplerNstStripsTable: 'doppler_nst_strips',
  kickContractionLogsTable: 'kick_contraction_logs',
  pphShockAssessmentsTable: 'pph_shock_assessments',
  cufflessPttLogsTable: 'cuffless_ptt_logs',
  bloodLossLogsTable: 'blood_loss_logs',
  postnatalVisionScreeningsTable: 'postnatal_vision_screenings',
  ambulanceDispatchesTable: 'ambulance_dispatches',
  facilityReadinessTable: 'facility_readiness',
  metabolicGlycemicLogsTable: 'metabolic_glycemic_logs',
  ashaFieldVisitsTable: 'asha_field_visits',
  clinicalReferralPacketsTable: 'clinical_referral_packets',
  fetalWombTwinsTable: 'fetal_womb_twin_snapshots',
  maternalHrLogsTable: 'maternal_hr_logs',
  hrAnomalyAlertsTable: 'hr_anomaly_alerts',
  patientDocumentsBucket: 'patient_documents',
  liveAlertsRoot: 'live_alerts',
  fcmTokensRoot: 'fcm_tokens',
  careAppointmentsTable: 'care_appointments',
  labTestBookingsTable: 'lab_test_bookings',
  maternalImmunizationsTable: 'maternal_immunizations',
  specialistAgentLogsTable: 'specialist_agent_logs',
  phcStockoutHeatmapTable: 'phc_stockout_heatmap',
} as const;

// ============================================================================
// Core Patient & Alert Models
// ============================================================================

export interface MaternalProfile {
  id: string;
  fullName: string;
  role: ChiguruUserRole;
  phoneNumber?: string;
  district: string;
  village: string;
  phcCenter: string;
  gestationalWeek: number;
  ashaWorkerId?: string;
  ashaWorkerName?: string;
  doctorId?: string;
  assignedDoctorName?: string;
  fcmToken?: string;
}

export interface MedMeshEmergencyPacket {
  alertId: string;
  patientId: string;
  patientName: string;
  district: string;
  village: string;
  phcCenter: string;
  deviceId: string;
  alertType: string;
  riskScore: number;
  severity: RiskSeverity;
  priorityTier: 'P0' | 'P1' | 'P2' | 'P3';
  systolicBp: number;
  diastolicBp: number;
  heartRate: number;
  spo2: number;
  temperature: number;
  latitude?: number;
  longitude?: number;
  hopCount: number;
  notes: string;
  acknowledged: boolean;
  acknowledgedByDoctorId?: string;
  acknowledgedAt?: string;
  assignedDoctorId?: string;
  assignedDoctorName?: string;
  ashaWorkerName?: string;
  channel: 'Supabase Realtime' | 'Firebase RTDB' | 'MedMesh BLE/DTN' | 'ESP32 Edge';
  recordedAt: string;
}

export interface CohortPatientSummary {
  patientId: string;
  fullName: string;
  age: number;
  gestationalWeek: number;
  phcCenter: string;
  village: string;
  district: string;
  ashaWorkerName: string;
  assignedDoctorName: string;
  riskScore: number;
  severity: RiskSeverity;
  latestSystolicBp: number;
  latestDiastolicBp: number;
  latestHeartRate: number;
  latestSpo2: number;
  latestHbGdl: number;
  latestEpdsScore: number;
  hasActiveP0: boolean;
  lastSyncAt: string;
}

// ============================================================================
// Clinical Telemetry & Inspector Models
// ============================================================================

export interface VitalsReading {
  id: string;
  patientId: string;
  systolicBp: number;
  diastolicBp: number;
  heartRate: number;
  spo2: number;
  temperature: number;
  bodyWeight?: number;
  bloodGlucose?: number;
  riskScore: number;
  severity: RiskSeverity;
  source: string;
  recordedAt: string;
}

export interface EpdsRecord {
  id: string;
  patientId: string;
  totalScore: number;
  selfHarmFlag: boolean;
  riskTier: string;
  assessedAt: string;
}

export interface SubjectiveCheckin {
  id: string;
  patientId: string;
  headacheSeverity: number; // 0-10
  visualBlurring: boolean;
  scotoma: boolean;
  diplopiaPhotopsia: boolean;
  epigastricPain: boolean;
  pedalEdema: boolean;
  fetalMovementsReduced: boolean;
  airHungerIntuition: boolean;
  compositeScore: number;
  notes: string;
  checkedInAt: string;
}

export interface PrescriptionAlert {
  id: string;
  patientId: string;
  medicationName: string;
  dosage: string;
  frequency: string;
  trimesterSafetyTier: 'SAFE' | 'CAUTION' | 'AVOID' | 'CONTRAINDICATED';
  fdaCategory: string;
  safetyWarning: string;
  acknowledged: boolean;
  prescribedAt: string;
}

export interface DigitalTwinTrajectoryPoint {
  hourOffset: number;
  preeclampsiaRisk: number;
  pretermRisk: number;
}

export interface DigitalTwinForecast {
  id: string;
  patientId: string;
  computedAt: string;
  preeclampsiaRisk72h: number;
  pretermRisk72h: number;
  personalBpBaselineSystolic: number;
  personalBpBaselineDiastolic: number;
  currentSystolicBp: number;
  bpDriftDelta: number;
  activeModalityCount: number;
  totalModalityCount: number;
  contributingFactors: string[];
  trajectoryPoints: DigitalTwinTrajectoryPoint[];
}

export interface HrAnomalyAlert {
  id: string;
  patientId: string;
  currentBpm: number;
  baselineBpm7d: number;
  trendDirection: 'rising' | 'falling' | 'stable';
  anomalyScore: number;
  zScore: number;
  patternType: string;
  explanation: string;
  severity: RiskSeverity;
  acknowledged: boolean;
  recordedAt: string;
}

export interface VoiceTriageResult {
  id: string;
  patientId: string;
  recordedAt: string;
  languageCode: 'kn' | 'hi' | 'en';
  transcript: string;
  englishSummary: string;
  detectedRedFlags: string[];
  urgencyScore: number;
  priorityTier: 'P0' | 'P1' | 'P2' | 'P3';
  autoSosTriggered: boolean;
}

export interface PphShockAssessment {
  id: string;
  patientId: string;
  assessedAt: string;
  heartRateBpm: number;
  systolicBp: number;
  shockIndex: number;
  ppgPerfusionIndex: number;
  dicroticNotchPresent: boolean;
  compensatoryReserveScore: number; // 0-100
  riskTier: string;
  estimatedMinutesToDecompensation?: number;
}

export interface BloodLossGravimetricLog {
  id: string;
  patientId: string;
  capturedAt: string;
  estimatedVolumeMl: number;
  cumulative24hMl: number;
  lochiaStage: string;
  deliveryMode: 'vaginal' | 'cesarean';
  referenceCalibrated: boolean;
  pphAlertTriggered: boolean;
}

export interface PostnatalVisionScreening {
  id: string;
  patientId: string;
  scannedAt: string;
  screeningType: 'newborn_jaundice' | 'csection_incision';
  bilirubinMgDl?: number;
  jaundiceZone?: string;
  woundStatus?: 'healing_well' | 'erythema_mild' | 'suspected_infection';
  confidenceScore: number;
  referralNeeded: boolean;
}

export interface CufflessPttReading {
  id: string;
  patientId: string;
  recordedAt: string;
  pttMilliseconds: number;
  pulseWaveVelocityMs: number;
  estimatedSystolicBp: number;
  estimatedDiastolicBp: number;
  arterialStiffnessIndex: number;
  calibrationSource: string;
}

export interface DopplerNstResult {
  id: string;
  patientId: string;
  recordedAt: string;
  baselineFhrBpm: number;
  shortTermVariabilityMs: number;
  accelerationsCount: number;
  decelerationsCount: number;
  nstClassification: 'Reactive' | 'Non-Reactive' | 'Atypical' | 'Pathological';
  fhrTraceBpm: number[];
  isSimulatedSource: boolean;
}

export interface FetalKickContractionLog {
  id: string;
  patientId: string;
  sessionStart: string;
  durationMinutes: number;
  fetalKickCount: number;
  contractionCount: number;
  avgContractionIntervalSec: number;
  avgContractionDurationSec: number;
  laborStageInference: string;
  reducedMovementAlert: boolean;
}

export interface CameraPpgReading {
  id: string;
  patientId: string;
  recordedAt: string;
  heartRateBpm: number;
  hrvRmssdMs: number;
  estimatedSpo2: number;
  estimatedSystolicBp: number;
  estimatedDiastolicBp: number;
  signalQualityIndex: number;
  waveformSamples: number[];
  promotedToVitals?: boolean;
}

export type AnemiaTier = 'Severe' | 'Moderate' | 'Mild' | 'Normal';

export interface AnemiaScreeningResult {
  id: string;
  patientId: string;
  patientName: string;
  phcCenter: string;
  gestationalWeek: number;
  scannedAt: string;
  captureSite: 'conjunctiva' | 'nailbed' | 'palm';
  estimatedHbGdl: number;
  anemiaTier: AnemiaTier;
  confidenceScore: number;
  whiteBalanceCalibrated: boolean;
  needsIronSucroseReferral: boolean;
  ironSucroseApproved?: boolean;
}

export interface MetabolicGlycemicLog {
  id: string;
  patientId: string;
  recordedAt: string;
  fastingGlucoseMgDl: number;
  postprandial1hMgDl: number;
  postprandial2hMgDl: number;
  ogtt75gFlag: boolean;
  tshMiuL: number;
  gdmRiskTier: 'Normal' | 'Borderline' | 'GDM High Risk';
  dietaryAdherenceScore: number;
}

export type FetalPresentation = 'Cephalic' | 'Breech' | 'Transverse';

export interface FetalWombTwinSnapshot {
  id: string;
  patientId: string;
  recordedAt: string;
  gestationalWeeks: number;
  estimatedFetalWeightGrams: number;
  growthPercentile: number;
  biparietalDiameterMm: number;
  headCircumferenceMm: number;
  abdominalCircumferenceMm: number;
  femurLengthMm: number;
  fetalHeartRateBpm: number;
  placentalPerfusionScore: number;
  amnioticFluidIndexCm: number;
  fetalPresentation: FetalPresentation;
  uterineToneState: string;
  movementActivityLevel: string;
  clinicalStageNotes: string;
  isProjectedForecast: boolean;
}

// ============================================================================
// ASHA, Referral, Analytics & Gateway Models
// ============================================================================

export interface AshaFieldVisitLog {
  id: string;
  ashaWorkerId: string;
  ashaWorkerName: string;
  patientId: string;
  patientName: string;
  village: string;
  visitedAt: string;
  syncTransport: 'Supabase Live' | 'MedMesh BLE' | 'Offline Queue';
  completedScreenings: string[];
  doctorInstructionAcked: boolean;
  notes: string;
}

export type MonsoonHazard = 'clear' | 'moderate_rain' | 'landslide_ghat' | 'flooded_bridge';

export type AcuityTier =
  | 'neonatalNicu'
  | 'hemorrhageBloodBank'
  | 'preeclampsiaMgso4'
  | 'standardPhc';

export interface FacilityReadinessSnapshot {
  facilityId: string;
  facilityName: string;
  taluk: string;
  tier: 'phc' | 'chcFirstReferral' | 'districtTertiaryNicu';
  availableDeliveryBeds: number;
  availableNicuWarmers: number;
  oNegativeUnits: number;
  mgso4VialsReady: number;
  bloodBankActive: boolean;
  updatedAt: string;
}

export interface AmbulanceDispatchPlan {
  id: string;
  patientId: string;
  patientName: string;
  alertId?: string;
  createdAt: string;
  originVillage: string;
  targetFacilityName: string;
  facilityTier: string;
  estimatedEtaMinutes: number;
  monsoonHazardLevel: MonsoonHazard;
  routeNotes: string;
  ambulanceAssigned: string;
  status: 'recommended' | 'dispatched' | 'en_route' | 'arrived';
}

export interface SbarTriageBrief {
  situation: string;
  background: string;
  assessment: string;
  recommendation: string;
  source: 'Gemini' | 'Groq' | 'Rule-Based Fallback';
  generatedAt: string;
}

export interface DesktopDeviceIdentity {
  deviceId: string;
  ed25519PublicKey: string;
  x25519PublicKey: string;
  createdAt: string;
  lastRotatedAt: string;
}

export interface DtnPacketAudit {
  packetId: string;
  patientId: string;
  sourceNode: string;
  hopCount: number;
  payloadType: string;
  verifiedSignature: boolean;
  receivedAt: string;
}

export interface FcmDispatchRecord {
  id: string;
  patientId: string;
  patientName: string;
  recipientRole: 'Mother' | 'ASHA';
  message: string;
  status: 'Sent' | 'Queued (Offline)';
  dispatchedAt: string;
}

export const PriorityTaskFormSchema = z.object({
  patientId: z.string().min(1, 'Patient is required'),
  ashaWorkerName: z.string().min(1, 'ASHA worker name is required'),
  urgency: z.enum(['P0', 'P1', 'P2']),
  instruction: z.string().min(5, 'Instruction must be at least 5 characters'),
});

export type PriorityTaskFormValues = z.infer<typeof PriorityTaskFormSchema>;
