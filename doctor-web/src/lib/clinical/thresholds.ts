import {
  AcuityTier,
  AmbulanceDispatchPlan,
  AnemiaTier,
  CohortPatientSummary,
  DigitalTwinForecast,
  FacilityReadinessSnapshot,
  MonsoonHazard,
  PphShockAssessment,
  PrescriptionAlert,
  SbarTriageBrief,
  VitalsReading,
} from '@/types/chiguru';

// ============================================================================
// Exact Clinical Thresholds (Preserved from doctor-desktop-app)
// ============================================================================

export const CLINICAL_THRESHOLDS = {
  /** P0 Alarm Chime repeat interval in milliseconds (6 seconds) */
  P0_ALARM_REPEAT_MS: 6000,
  /** Hypertension threshold (mmHg) */
  HTN_SYSTOLIC_MMHG: 140,
  SEVERE_HTN_SYSTOLIC_MMHG: 160,
  /** Hypoxia threshold (%) */
  LOW_SPO2_PERCENT: 94,
  /** Digital Twin Stealth Drift: bpDriftDelta >= 12 while currentSys < 140 */
  STEALTH_BP_DRIFT_DELTA: 12,
  /** Occult PPH Pre-Crash: systolicBp >= 100 && shockIndex >= 1.0 */
  PPH_OCCULT_SYSTOLIC_MIN: 100,
  PPH_SHOCK_INDEX_THRESHOLD: 1.0,
  /** WHO Blood Loss thresholds (mL) */
  WHO_BLOOD_LOSS_VAGINAL_ML: 500,
  WHO_BLOOD_LOSS_CESAREAN_ML: 1000,
  /** Cuffless PTT Arterial Stiffness Index spike */
  PTT_STIFFNESS_SPIKE: 1.4,
  /** EPDS Emergency Lock threshold */
  EPDS_EMERGENCY_LOCK_SCORE: 13,
  /** DIPSI / IADPSG GDM & Thyroid thresholds */
  GDM_FASTING_MG_DL: 95,
  GDM_POSTPRANDIAL_2H_MG_DL: 120,
  TSH_UPPER_MIU_L: 3.0,
  DIETARY_ADHERENCE_MIN_PERCENT: 70,
  /** Remote NST normal FHR band (bpm) */
  NST_FHR_LOW_BPM: 110,
  NST_FHR_HIGH_BPM: 160,
  /** Anemia classification (g/dL) */
  ANEMIA_SEVERE_HB: 7.0,
  ANEMIA_MODERATE_HB: 10.0,
  ANEMIA_MILD_HB: 11.0,
} as const;

export function classifyAnemiaTier(hbGdl: number): AnemiaTier {
  if (hbGdl < CLINICAL_THRESHOLDS.ANEMIA_SEVERE_HB) return 'Severe';
  if (hbGdl < CLINICAL_THRESHOLDS.ANEMIA_MODERATE_HB) return 'Moderate';
  if (hbGdl < CLINICAL_THRESHOLDS.ANEMIA_MILD_HB) return 'Mild';
  return 'Normal';
}

export function isStealthBpDrift(forecast: DigitalTwinForecast): boolean {
  return (
    forecast.bpDriftDelta >= CLINICAL_THRESHOLDS.STEALTH_BP_DRIFT_DELTA &&
    forecast.currentSystolicBp < CLINICAL_THRESHOLDS.HTN_SYSTOLIC_MMHG
  );
}

export function isOccultPphPreCrash(pph: PphShockAssessment): boolean {
  return (
    pph.systolicBp >= CLINICAL_THRESHOLDS.PPH_OCCULT_SYSTOLIC_MIN &&
    pph.shockIndex >= CLINICAL_THRESHOLDS.PPH_SHOCK_INDEX_THRESHOLD
  );
}

export function classifyCameraPpgPromotion(estimatedSystolicBp: number, estimatedSpo2: number): {
  riskScore: number;
  isAnomaly: boolean;
} {
  const isAnomaly =
    estimatedSystolicBp >= CLINICAL_THRESHOLDS.HTN_SYSTOLIC_MMHG ||
    estimatedSpo2 < CLINICAL_THRESHOLDS.LOW_SPO2_PERCENT;
  return {
    riskScore: isAnomaly ? 62.0 : 20.0,
    isAnomaly,
  };
}

// ============================================================================
// Rule-Based SBAR Fallback (Ported from SbarTriageBriefService.buildRuleBasedBrief)
// ============================================================================

export function buildRuleBasedSbarBrief(params: {
  patient: CohortPatientSummary;
  latestVitals?: VitalsReading;
  forecast?: DigitalTwinForecast;
  epdsScore?: number;
  selfHarmFlag?: boolean;
  prescriptions?: PrescriptionAlert[];
  triggeredSos?: boolean;
}): SbarTriageBrief {
  const { patient, latestVitals, forecast, epdsScore = 0, selfHarmFlag = false, prescriptions = [], triggeredSos = false } = params;
  const sys = latestVitals?.systolicBp ?? patient.latestSystolicBp;
  const dia = latestVitals?.diastolicBp ?? patient.latestDiastolicBp;
  const spo2 = latestVitals?.spo2 ?? patient.latestSpo2;
  const hr = latestVitals?.heartRate ?? patient.latestHeartRate;
  const isEmergencyLocked = epdsScore >= CLINICAL_THRESHOLDS.EPDS_EMERGENCY_LOCK_SCORE || selfHarmFlag;
  const highRiskRx = prescriptions.filter(
    (rx) => rx.trimesterSafetyTier === 'AVOID' || rx.trimesterSafetyTier === 'CONTRAINDICATED'
  );

  const situationParts: string[] = [
    `${patient.fullName} (${patient.gestationalWeek}w GA, ${patient.phcCenter})`,
  ];
  if (triggeredSos || patient.hasActiveP0) situationParts.push('ACTIVE P0 SOS TRIGGERED');
  if (sys >= CLINICAL_THRESHOLDS.SEVERE_HTN_SYSTOLIC_MMHG) situationParts.push(`Severe HTN (${sys}/${dia} mmHg)`);
  else if (sys >= CLINICAL_THRESHOLDS.HTN_SYSTOLIC_MMHG) situationParts.push(`Elevated BP (${sys}/${dia} mmHg)`);
  if (spo2 < CLINICAL_THRESHOLDS.LOW_SPO2_PERCENT) situationParts.push(`Hypoxia (SpO2 ${spo2}%)`);

  const background = `Village: ${patient.village}, ASHA: ${patient.ashaWorkerName}. Baseline BP ${
    forecast ? `${forecast.personalBpBaselineSystolic}/${forecast.personalBpBaselineDiastolic}` : 'N/A'
  } mmHg; Latest Hb ${patient.latestHbGdl.toFixed(1)} g/dL; EPDS ${epdsScore}${isEmergencyLocked ? ' (EMERGENCY LOCK)' : ''}.`;

  const assessmentFlags: string[] = [];
  if (forecast && isStealthBpDrift(forecast)) {
    assessmentFlags.push(`Stealth BP Drift (+${forecast.bpDriftDelta} mmHg above personal baseline)`);
  }
  if (forecast && forecast.preeclampsiaRisk72h >= 80) {
    assessmentFlags.push(`Critical 72h Preeclampsia Risk (${forecast.preeclampsiaRisk72h}%)`);
  } else if (forecast && forecast.preeclampsiaRisk72h >= 60) {
    assessmentFlags.push(`High 72h Preeclampsia Risk (${forecast.preeclampsiaRisk72h}%)`);
  }
  if (highRiskRx.length > 0) {
    assessmentFlags.push(`${highRiskRx.length} Teratogenic/Avoid Rx Flag(s)`);
  }
  if (assessmentFlags.length === 0) {
    assessmentFlags.push(`Current HR ${hr} bpm, SpO2 ${spo2}%, Risk Score ${patient.riskScore}/100`);
  }

  const recommendation =
    triggeredSos || sys >= CLINICAL_THRESHOLDS.SEVERE_HTN_SYSTOLIC_MMHG || isEmergencyLocked
      ? 'Immediate PHC/FRU physician review, MgSO4/PPH readiness check, and dispatch 108 ambulance with ASHA escort.'
      : 'Schedule priority ASHA home visit within 12 hours, repeat BP/SpO2, and review medication safety.';

  return {
    situation: situationParts.join(' — '),
    background,
    assessment: assessmentFlags.join('; '),
    recommendation,
    source: 'Rule-Based Fallback',
    generatedAt: new Date().toISOString(),
  };
}

// ============================================================================
// Terrain & Monsoon Referral Routing (Ported from ChiguruReferralRouterService)
// ============================================================================

export function inferReferralAcuity(params: {
  gestationalWeek: number;
  riskScore: number;
  systolicBp: number;
  bilirubinMgDl?: number;
  pphPreCrash?: boolean;
  cumulativeBloodLossMl?: number;
  hbGdl: number;
}): AcuityTier {
  if (
    (params.gestationalWeek < 34 && params.riskScore >= 60) ||
    (params.bilirubinMgDl !== undefined && params.bilirubinMgDl >= 15.0)
  ) {
    return 'neonatalNicu';
  }
  if (
    params.pphPreCrash ||
    (params.cumulativeBloodLossMl !== undefined && params.cumulativeBloodLossMl >= 500.0) ||
    params.hbGdl < 7.0
  ) {
    return 'hemorrhageBloodBank';
  }
  if (params.systolicBp >= 140 || params.riskScore >= 70) {
    return 'preeclampsiaMgso4';
  }
  return 'standardPhc';
}

const HAZARD_PENALTY_MINUTES: Record<MonsoonHazard, number> = {
  clear: 0,
  moderate_rain: 15,
  landslide_ghat: 35,
  flooded_bridge: 45,
};

export function recommendReferralPlan(params: {
  patient: CohortPatientSummary;
  acuity: AcuityTier;
  facilities: FacilityReadinessSnapshot[];
  hazard?: MonsoonHazard;
  baseEtaMinutes?: number;
}): AmbulanceDispatchPlan {
  const hazard = params.hazard ?? 'clear';
  const baseEta = params.baseEtaMinutes ?? 22;

  const targetTier: FacilityReadinessSnapshot['tier'] =
    params.acuity === 'neonatalNicu' || params.acuity === 'hemorrhageBloodBank'
      ? 'districtTertiaryNicu'
      : params.acuity === 'preeclampsiaMgso4'
      ? 'chcFirstReferral'
      : 'phc';

  const facility =
    params.facilities.find((f) => f.tier === targetTier) ??
    params.facilities[0] ?? {
      facilityId: 'fac-district',
      facilityName: 'District General Hospital & NICU',
      taluk: 'District HQ',
      tier: 'districtTertiaryNicu',
      availableDeliveryBeds: 4,
      availableNicuWarmers: 3,
      oNegativeUnits: 4,
      mgso4VialsReady: 18,
      bloodBankActive: true,
      updatedAt: new Date().toISOString(),
    };

  const tierExtra =
    facility.tier === 'districtTertiaryNicu' ? 25 : facility.tier === 'chcFirstReferral' ? 10 : 0;
  const totalEta = baseEta + HAZARD_PENALTY_MINUTES[hazard] + tierExtra;
  const ambulanceAssigned =
    hazard !== 'clear' ? '108-4WD-Monsoon-ALS-02' : '108-ALS-PHC-01';

  return {
    id: `disp-${params.patient.patientId}-${Date.now()}`,
    patientId: params.patient.patientId,
    patientName: params.patient.fullName,
    createdAt: new Date().toISOString(),
    originVillage: params.patient.village,
    targetFacilityName: facility.facilityName,
    facilityTier: facility.tier,
    estimatedEtaMinutes: totalEta,
    monsoonHazardLevel: hazard,
    routeNotes:
      hazard === 'clear'
        ? 'All-weather highway clear; direct FRU/NICU corridor.'
        : `Monsoon hazard (${hazard.replace('_', ' ')}): 4WD ALS unit assigned (+${HAZARD_PENALTY_MINUTES[hazard]}m terrain buffer).`,
    ambulanceAssigned,
    status: 'recommended',
  };
}

// ============================================================================
// Hadlock EFW Reference Curves (10th, 50th, 90th percentile in grams)
// ============================================================================

export const HADLOCK_EFW_CURVE = [
  { week: 20, p10: 275, p50: 331, p90: 399 },
  { week: 24, p10: 556, p50: 670, p90: 808 },
  { week: 28, p10: 980, p50: 1180, p90: 1420 },
  { week: 32, p10: 1580, p50: 1898, p90: 2280 },
  { week: 36, p10: 2300, p50: 2750, p90: 3280 },
  { week: 40, p10: 2950, p50: 3480, p90: 4100 },
];

// ============================================================================
// NHM Monthly Line-List CSV Export
// ============================================================================

export function buildNhmLineListCsv(cohort: CohortPatientSummary[]): string {
  const headers = [
    'Patient ID',
    'Mother Name',
    'Age',
    'Gestational Week',
    'PHC Center',
    'Village',
    'ASHA Worker',
    'Risk Score',
    'Severity',
    'Latest BP (mmHg)',
    'SpO2 (%)',
    'Hb (g/dL)',
    'EPDS Score',
    'Active P0',
  ];
  const rows = cohort.map((p) => [
    p.patientId,
    `"${p.fullName}"`,
    p.age,
    p.gestationalWeek,
    `"${p.phcCenter}"`,
    `"${p.village}"`,
    `"${p.ashaWorkerName}"`,
    p.riskScore,
    p.severity.toUpperCase(),
    `${p.latestSystolicBp}/${p.latestDiastolicBp}`,
    p.latestSpo2,
    p.latestHbGdl.toFixed(1),
    p.latestEpdsScore,
    p.hasActiveP0 ? 'YES' : 'NO',
  ]);
  return [headers.join(','), ...rows.map((r) => r.join(','))].join('\n');
}
