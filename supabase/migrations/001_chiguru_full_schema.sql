-- ============================================================================
-- Chiguru Maternal Health Platform — Master Unified Supabase Schema (Phase 9B)
-- Idempotent PostgreSQL migration for Mother/ASHA App, Doctor Desktop App,
-- and Teammate 1 HR Anomaly Agent microservice.
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. Core Profiles & ASHA Assignments
CREATE TABLE IF NOT EXISTS public.profiles (
  id TEXT PRIMARY KEY,
  full_name TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'mother',
  phone_number TEXT,
  district TEXT,
  village TEXT,
  phc_center TEXT,
  gestational_week INTEGER,
  asha_worker_id TEXT,
  doctor_id TEXT,
  fcm_token TEXT,
  avatar_path TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.asha_assignments (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  asha_worker_id TEXT NOT NULL,
  patient_id TEXT NOT NULL,
  assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  active BOOLEAN NOT NULL DEFAULT TRUE
);

-- 2. Phase 1: Vitals, EPDS, Subjective Check-ins, Prescriptions, MedMesh, Digital Twin, Voice Triage
CREATE TABLE IF NOT EXISTS public.vitals_logs (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  systolic_bp DOUBLE PRECISION,
  diastolic_bp DOUBLE PRECISION,
  heart_rate DOUBLE PRECISION,
  spo2 DOUBLE PRECISION,
  temperature DOUBLE PRECISION,
  body_weight DOUBLE PRECISION,
  blood_glucose DOUBLE PRECISION,
  risk_score DOUBLE PRECISION NOT NULL DEFAULT 0,
  severity TEXT NOT NULL DEFAULT 'low',
  source TEXT DEFAULT 'sensor',
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.epds_assessments (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  total_score INTEGER NOT NULL,
  self_harm_flag BOOLEAN NOT NULL DEFAULT FALSE,
  risk_tier TEXT NOT NULL DEFAULT 'low',
  answers JSONB NOT NULL DEFAULT '[]'::jsonb,
  assessed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.subjective_checkins (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  headache_severity INTEGER DEFAULT 0,
  visual_blurring BOOLEAN NOT NULL DEFAULT FALSE,
  epigastric_pain BOOLEAN NOT NULL DEFAULT FALSE,
  pedal_edema BOOLEAN NOT NULL DEFAULT FALSE,
  fetal_movements_reduced BOOLEAN NOT NULL DEFAULT FALSE,
  composite_score DOUBLE PRECISION NOT NULL DEFAULT 0,
  notes TEXT,
  checked_in_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.prescriptions (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  prescribed_by_doctor_id TEXT,
  medication_name TEXT NOT NULL,
  dosage TEXT,
  frequency TEXT,
  trimester_safety_tier TEXT NOT NULL DEFAULT 'safe',
  fda_category TEXT,
  safety_warning TEXT,
  acknowledged BOOLEAN NOT NULL DEFAULT FALSE,
  prescribed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.medmesh_alerts (
  alert_id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  district TEXT,
  device_id TEXT NOT NULL,
  alert_type TEXT NOT NULL,
  risk_score DOUBLE PRECISION NOT NULL DEFAULT 0,
  severity TEXT NOT NULL DEFAULT 'high',
  priority_tier TEXT NOT NULL DEFAULT 'P1',
  systolic_bp DOUBLE PRECISION,
  diastolic_bp DOUBLE PRECISION,
  heart_rate DOUBLE PRECISION,
  spo2 DOUBLE PRECISION,
  temperature DOUBLE PRECISION,
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  hop_count INTEGER NOT NULL DEFAULT 0,
  notes TEXT,
  acknowledged BOOLEAN NOT NULL DEFAULT FALSE,
  acknowledged_by_doctor_id TEXT,
  acknowledged_at TIMESTAMPTZ,
  assigned_doctor_id TEXT,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.digital_twin_forecasts (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  computed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  preeclampsia_risk_72h DOUBLE PRECISION NOT NULL DEFAULT 0,
  preterm_risk_72h DOUBLE PRECISION NOT NULL DEFAULT 0,
  personal_bp_baseline_systolic DOUBLE PRECISION NOT NULL DEFAULT 115,
  personal_bp_baseline_diastolic DOUBLE PRECISION NOT NULL DEFAULT 75,
  bp_drift_delta DOUBLE PRECISION NOT NULL DEFAULT 0,
  active_modality_count INTEGER NOT NULL DEFAULT 1,
  total_modality_count INTEGER NOT NULL DEFAULT 6,
  contributing_factors JSONB NOT NULL DEFAULT '[]'::jsonb,
  trajectory_points JSONB NOT NULL DEFAULT '[]'::jsonb
);

CREATE TABLE IF NOT EXISTS public.voice_triage_logs (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  language_code TEXT NOT NULL DEFAULT 'kn',
  transcript TEXT NOT NULL,
  english_summary TEXT NOT NULL,
  detected_red_flags JSONB NOT NULL DEFAULT '[]'::jsonb,
  urgency_score DOUBLE PRECISION NOT NULL DEFAULT 0,
  priority_tier TEXT NOT NULL DEFAULT 'P2'
);

-- 3. Phase 2: Anemia CV & Camera PPG
CREATE TABLE IF NOT EXISTS public.anemia_screenings (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  scanned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  capture_site TEXT NOT NULL,
  estimated_hb_gdl DOUBLE PRECISION NOT NULL,
  anemia_tier TEXT NOT NULL,
  confidence_score DOUBLE PRECISION NOT NULL DEFAULT 0,
  white_balance_calibrated BOOLEAN NOT NULL DEFAULT FALSE,
  needs_iron_sucrose_referral BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS public.camera_ppg_logs (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  heart_rate_bpm DOUBLE PRECISION NOT NULL,
  hrv_rmssd_ms DOUBLE PRECISION NOT NULL DEFAULT 0,
  estimated_spo2 DOUBLE PRECISION NOT NULL DEFAULT 98,
  estimated_systolic_bp DOUBLE PRECISION,
  estimated_diastolic_bp DOUBLE PRECISION,
  signal_quality_index DOUBLE PRECISION NOT NULL DEFAULT 0,
  waveform_samples JSONB NOT NULL DEFAULT '[]'::jsonb
);

-- 4. Phase 3: Doppler NST & Fetal Kick / Contraction Monitor
CREATE TABLE IF NOT EXISTS public.doppler_nst_strips (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  baseline_fhr_bpm DOUBLE PRECISION NOT NULL,
  short_term_variability_ms DOUBLE PRECISION NOT NULL DEFAULT 0,
  accelerations_count INTEGER NOT NULL DEFAULT 0,
  decelerations_count INTEGER NOT NULL DEFAULT 0,
  nst_classification TEXT NOT NULL,
  fhr_trace_bpm JSONB NOT NULL DEFAULT '[]'::jsonb,
  is_simulated_source BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS public.kick_contraction_logs (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  session_start TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  duration_minutes INTEGER NOT NULL DEFAULT 60,
  fetal_kick_count INTEGER NOT NULL DEFAULT 0,
  contraction_count INTEGER NOT NULL DEFAULT 0,
  avg_contraction_interval_sec DOUBLE PRECISION NOT NULL DEFAULT 0,
  avg_contraction_duration_sec DOUBLE PRECISION NOT NULL DEFAULT 0,
  labor_stage_inference TEXT NOT NULL DEFAULT 'false_labor',
  reduced_movement_alert BOOLEAN NOT NULL DEFAULT FALSE
);

-- 5. Phase 4: PPH Compensatory Reserve & Cuffless PTT
CREATE TABLE IF NOT EXISTS public.pph_shock_assessments (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  assessed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  heart_rate_bpm DOUBLE PRECISION NOT NULL,
  systolic_bp DOUBLE PRECISION NOT NULL,
  shock_index DOUBLE PRECISION NOT NULL,
  ppg_perfusion_index DOUBLE PRECISION NOT NULL DEFAULT 1.0,
  dicrotic_notch_present BOOLEAN NOT NULL DEFAULT TRUE,
  compensatory_reserve_score DOUBLE PRECISION NOT NULL DEFAULT 100,
  risk_tier TEXT NOT NULL DEFAULT 'stable',
  estimated_minutes_to_decompensation INTEGER
);

CREATE TABLE IF NOT EXISTS public.cuffless_ptt_logs (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  ptt_milliseconds DOUBLE PRECISION NOT NULL,
  pulse_wave_velocity_ms DOUBLE PRECISION NOT NULL,
  estimated_systolic_bp DOUBLE PRECISION NOT NULL,
  estimated_diastolic_bp DOUBLE PRECISION NOT NULL,
  arterial_stiffness_index DOUBLE PRECISION NOT NULL DEFAULT 0,
  calibration_source TEXT NOT NULL DEFAULT 'camera_ppg'
);

-- 6. Phase 5: Quantitative Blood Loss & Postnatal Vision Screening
CREATE TABLE IF NOT EXISTS public.blood_loss_logs (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  captured_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  estimated_volume_ml DOUBLE PRECISION NOT NULL,
  cumulative_24h_ml DOUBLE PRECISION NOT NULL,
  lochia_stage TEXT NOT NULL DEFAULT 'rubra',
  reference_calibrated BOOLEAN NOT NULL DEFAULT FALSE,
  pph_alert_triggered BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS public.postnatal_vision_screenings (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  scanned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  screening_type TEXT NOT NULL,
  bilirubin_mg_dl DOUBLE PRECISION,
  jaundice_zone TEXT NOT NULL DEFAULT 'none',
  wound_status TEXT NOT NULL DEFAULT 'healing_normal',
  confidence_score DOUBLE PRECISION NOT NULL DEFAULT 0,
  referral_needed BOOLEAN NOT NULL DEFAULT FALSE
);

-- 7. Phase 6: Chiguru Monsoon Ambulance Dispatch & Facility Readiness
CREATE TABLE IF NOT EXISTS public.ambulance_dispatches (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  alert_id TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  origin_village TEXT NOT NULL,
  target_facility_name TEXT NOT NULL,
  facility_tier TEXT NOT NULL,
  estimated_eta_minutes INTEGER NOT NULL,
  monsoon_hazard_level TEXT NOT NULL DEFAULT 'clear',
  route_notes TEXT NOT NULL DEFAULT '',
  ambulance_assigned TEXT NOT NULL DEFAULT '108 ALS',
  status TEXT NOT NULL DEFAULT 'recommended'
);

CREATE TABLE IF NOT EXISTS public.facility_readiness (
  facility_id TEXT PRIMARY KEY,
  facility_name TEXT NOT NULL,
  taluk TEXT NOT NULL,
  available_delivery_beds INTEGER NOT NULL DEFAULT 0,
  available_nicu_warmers INTEGER NOT NULL DEFAULT 0,
  o_negative_units INTEGER NOT NULL DEFAULT 0,
  mgso4_vials_ready INTEGER NOT NULL DEFAULT 0,
  blood_bank_active BOOLEAN NOT NULL DEFAULT FALSE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 8. Phase 7: Metabolic GDM & ASHA Field Visits
CREATE TABLE IF NOT EXISTS public.metabolic_glycemic_logs (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  fasting_glucose_mg_dl DOUBLE PRECISION NOT NULL,
  postprandial_1h_mg_dl DOUBLE PRECISION,
  postprandial_2h_mg_dl DOUBLE PRECISION NOT NULL,
  ogtt_75g_flag BOOLEAN NOT NULL DEFAULT FALSE,
  tsh_miu_l DOUBLE PRECISION,
  gdm_risk_tier TEXT NOT NULL DEFAULT 'normal',
  dietary_adherence_score DOUBLE PRECISION
);

CREATE TABLE IF NOT EXISTS public.asha_field_visits (
  id TEXT PRIMARY KEY,
  asha_worker_id TEXT NOT NULL,
  asha_worker_name TEXT NOT NULL,
  patient_id TEXT NOT NULL,
  patient_name TEXT NOT NULL,
  village TEXT NOT NULL,
  visited_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  sync_transport TEXT NOT NULL DEFAULT 'supabase_direct',
  completed_screenings JSONB NOT NULL DEFAULT '[]'::jsonb,
  doctor_instruction_acked BOOLEAN NOT NULL DEFAULT FALSE,
  notes TEXT DEFAULT ''
);

-- 9. Phase 8: Official RCH / NHM Clinical Referral Packets
CREATE TABLE IF NOT EXISTS public.clinical_referral_packets (
  packet_id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  patient_name TEXT NOT NULL,
  gestational_weeks INTEGER NOT NULL,
  origin_facility TEXT NOT NULL,
  destination_facility TEXT NOT NULL,
  urgency_tier TEXT NOT NULL,
  sbar_summary TEXT NOT NULL,
  latest_vitals_summary TEXT NOT NULL,
  active_risk_flags JSONB NOT NULL DEFAULT '[]'::jsonb,
  transport_plan_id TEXT NOT NULL,
  generated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  authorized_doctor_name TEXT NOT NULL
);

-- 10. Teammate 1: ESP32 / Wearable Maternal HR Logs & HR Anomaly Agent Alerts
CREATE TABLE IF NOT EXISTS public.maternal_hr_logs (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  patient_id TEXT NOT NULL,
  device_id TEXT DEFAULT 'esp32_pulse_node',
  bpm DOUBLE PRECISION NOT NULL,
  signal_quality DOUBLE PRECISION DEFAULT 1.0,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.hr_anomaly_alerts (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  patient_id TEXT NOT NULL,
  current_bpm DOUBLE PRECISION NOT NULL,
  baseline_bpm_7d DOUBLE PRECISION NOT NULL DEFAULT 78.0,
  trend_direction TEXT NOT NULL DEFAULT 'rising',
  anomaly_score DOUBLE PRECISION NOT NULL DEFAULT 0.0,
  pattern_type TEXT NOT NULL DEFAULT 'HR_SPIKE',
  explanation TEXT NOT NULL DEFAULT '',
  heart_rate_bpm DOUBLE PRECISION,
  baseline_hr_bpm DOUBLE PRECISION,
  z_score DOUBLE PRECISION DEFAULT 0.0,
  anomaly_type TEXT,
  severity TEXT NOT NULL DEFAULT 'high',
  summary TEXT,
  acknowledged BOOLEAN NOT NULL DEFAULT FALSE,
  acknowledged_by_doctor_id TEXT,
  acknowledged_at TIMESTAMPTZ,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 11. Phase 11: 4D Longitudinal Fetal & Womb Digital Twin Snapshots
CREATE TABLE IF NOT EXISTS public.fetal_womb_twin_snapshots (
  id TEXT PRIMARY KEY,
  patient_id TEXT NOT NULL,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  gestational_weeks INTEGER NOT NULL,
  estimated_fetal_weight_grams DOUBLE PRECISION NOT NULL,
  growth_percentile DOUBLE PRECISION NOT NULL DEFAULT 50.0,
  biparietal_diameter_mm DOUBLE PRECISION NOT NULL,
  head_circumference_mm DOUBLE PRECISION NOT NULL,
  abdominal_circumference_mm DOUBLE PRECISION NOT NULL,
  femur_length_mm DOUBLE PRECISION NOT NULL,
  fetal_heart_rate_bpm DOUBLE PRECISION NOT NULL,
  placental_perfusion_score DOUBLE PRECISION NOT NULL DEFAULT 0.85,
  amniotic_fluid_index_cm DOUBLE PRECISION NOT NULL DEFAULT 12.0,
  fetal_presentation TEXT NOT NULL DEFAULT 'cephalic',
  uterine_tone_state TEXT NOT NULL DEFAULT 'relaxed',
  movement_activity_level DOUBLE PRECISION NOT NULL DEFAULT 0.75,
  clinical_stage_notes TEXT NOT NULL DEFAULT '',
  is_projected_forecast BOOLEAN NOT NULL DEFAULT FALSE
);

-- ============================================================================
-- Indexes for low-latency Doctor Command Center & ASHA cohort queries
-- ============================================================================
CREATE INDEX IF NOT EXISTS idx_vitals_logs_patient_time ON public.vitals_logs (patient_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_epds_patient_time ON public.epds_assessments (patient_id, assessed_at DESC);
CREATE INDEX IF NOT EXISTS idx_subjective_patient_time ON public.subjective_checkins (patient_id, checked_in_at DESC);
CREATE INDEX IF NOT EXISTS idx_medmesh_alerts_patient_time ON public.medmesh_alerts (patient_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_digital_twin_patient_time ON public.digital_twin_forecasts (patient_id, computed_at DESC);
CREATE INDEX IF NOT EXISTS idx_voice_triage_patient_time ON public.voice_triage_logs (patient_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_anemia_patient_time ON public.anemia_screenings (patient_id, scanned_at DESC);
CREATE INDEX IF NOT EXISTS idx_camera_ppg_patient_time ON public.camera_ppg_logs (patient_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_doppler_nst_patient_time ON public.doppler_nst_strips (patient_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_kick_contraction_patient_time ON public.kick_contraction_logs (patient_id, session_start DESC);
CREATE INDEX IF NOT EXISTS idx_pph_shock_patient_time ON public.pph_shock_assessments (patient_id, assessed_at DESC);
CREATE INDEX IF NOT EXISTS idx_cuffless_ptt_patient_time ON public.cuffless_ptt_logs (patient_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_blood_loss_patient_time ON public.blood_loss_logs (patient_id, captured_at DESC);
CREATE INDEX IF NOT EXISTS idx_postnatal_vision_patient_time ON public.postnatal_vision_screenings (patient_id, scanned_at DESC);
CREATE INDEX IF NOT EXISTS idx_ambulance_dispatches_patient_time ON public.ambulance_dispatches (patient_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_metabolic_patient_time ON public.metabolic_glycemic_logs (patient_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_asha_visits_patient_time ON public.asha_field_visits (patient_id, visited_at DESC);
CREATE INDEX IF NOT EXISTS idx_referral_packets_patient_time ON public.clinical_referral_packets (patient_id, generated_at DESC);
CREATE INDEX IF NOT EXISTS idx_maternal_hr_logs_patient_time ON public.maternal_hr_logs (patient_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_hr_anomaly_alerts_patient_time ON public.hr_anomaly_alerts (patient_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_fetal_womb_twin_patient_time ON public.fetal_womb_twin_snapshots (patient_id, gestational_weeks ASC, recorded_at DESC);

-- ============================================================================
-- Supabase Realtime Publication Setup (Idempotent)
-- ============================================================================
DO $$
DECLARE
  tbl TEXT;
  realtime_tables TEXT[] := ARRAY[
    'profiles',
    'vitals_logs',
    'epds_assessments',
    'subjective_checkins',
    'prescriptions',
    'medmesh_alerts',
    'digital_twin_forecasts',
    'voice_triage_logs',
    'anemia_screenings',
    'camera_ppg_logs',
    'doppler_nst_strips',
    'kick_contraction_logs',
    'pph_shock_assessments',
    'cuffless_ptt_logs',
    'blood_loss_logs',
    'postnatal_vision_screenings',
    'ambulance_dispatches',
    'facility_readiness',
    'metabolic_glycemic_logs',
    'asha_field_visits',
    'clinical_referral_packets',
    'maternal_hr_logs',
    'hr_anomaly_alerts',
    'fetal_womb_twin_snapshots'
  ];
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    FOREACH tbl IN ARRAY realtime_tables LOOP
      IF NOT EXISTS (
        SELECT 1
        FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime'
          AND schemaname = 'public'
          AND tablename = tbl
      ) THEN
        EXECUTE format('ALTER PUBLICATION supabase_realtime ADD TABLE public.%I', tbl);
      END IF;
    END LOOP;
  END IF;
END $$;
