-- ============================================================================
-- Chiguru Maternal Health Platform — Care Orchestrator Additive Schema (002)
-- Idempotent PostgreSQL migration for:
--   1. Care Appointments
--   2. Lab Test Bookings
--   3. Maternal Immunizations
--   4. Welfare Schemes (Thayi Card, PMMVY, JSY, 108 Nagu-Magu)
--   5. Multi-Agent Specialist Concierge Logs
--   6. Regional Chiguru PHC Stockout & Risk Heatmap
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. Care Appointments
CREATE TABLE IF NOT EXISTS public.care_appointments (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  patient_id TEXT NOT NULL,
  doctor_id TEXT,
  facility_name TEXT NOT NULL,
  scheduled_at TIMESTAMPTZ NOT NULL,
  consultation_type TEXT NOT NULL DEFAULT 'in_person_phc'
    CHECK (consultation_type IN ('in_person_phc', 'teleconsult', 'urgent_referral')),
  status TEXT NOT NULL DEFAULT 'requested'
    CHECK (status IN ('requested', 'confirmed', 'completed', 'cancelled')),
  attached_vitals_summary TEXT,
  doctor_notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Lab Test Bookings
CREATE TABLE IF NOT EXISTS public.lab_test_bookings (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  patient_id TEXT NOT NULL,
  ordered_by_doctor_id TEXT,
  test_panel_name TEXT NOT NULL,
  collection_mode TEXT NOT NULL DEFAULT 'phc_lab'
    CHECK (collection_mode IN ('phc_lab', 'asha_home_sample')),
  scheduled_date TIMESTAMPTZ NOT NULL,
  status TEXT NOT NULL DEFAULT 'booked'
    CHECK (status IN ('booked', 'sample_collected', 'processing', 'result_ready')),
  result_summary TEXT,
  abnormal_flag BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Maternal Immunizations
CREATE TABLE IF NOT EXISTS public.maternal_immunizations (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  patient_id TEXT NOT NULL,
  vaccine_code TEXT NOT NULL
    CHECK (vaccine_code IN ('TT_1', 'TT_2', 'TT_BOOSTER', 'TDAP', 'INFLUENZA')),
  due_gestational_week INTEGER NOT NULL CHECK (due_gestational_week BETWEEN 1 AND 44),
  status TEXT NOT NULL DEFAULT 'upcoming'
    CHECK (status IN ('upcoming', 'due_now', 'administered', 'overdue')),
  administered_date TIMESTAMPTZ,
  administered_by_facility TEXT,
  batch_number TEXT,
  sms_reminder_drafted TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Welfare Scheme Eligibility & Tracking (Karnataka Thayi Card, PMMVY, JSY, 108 Nagu-Magu)
CREATE TABLE IF NOT EXISTS public.welfare_scheme_enrollments (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  patient_id TEXT NOT NULL,
  scheme_code TEXT NOT NULL
    CHECK (scheme_code IN ('THAYI_CARD', 'PMMVY', 'JSY', 'NAGU_MAGU_108')),
  eligibility_status TEXT NOT NULL DEFAULT 'eligible'
    CHECK (eligibility_status IN ('eligible', 'pending_docs', 'enrolled', 'disbursed', 'ineligible')),
  required_documents JSONB NOT NULL DEFAULT '[]'::jsonb,
  submitted_documents JSONB NOT NULL DEFAULT '[]'::jsonb,
  beneficiary_reference_id TEXT,
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Multi-Agent Specialist Concierge Sessions & Logs
CREATE TABLE IF NOT EXISTS public.specialist_agent_logs (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  patient_id TEXT NOT NULL,
  session_id TEXT NOT NULL,
  agent_persona TEXT NOT NULL
    CHECK (agent_persona IN (
      'mental_health_epds',
      'nutrition_chiguru',
      'prenatal_yoga',
      'medication_explainer',
      'lactation_postpartum',
      'welfare_schemes'
    )),
  language TEXT NOT NULL DEFAULT 'en'
    CHECK (language IN ('kn', 'hi', 'en')),
  user_query TEXT NOT NULL,
  agent_response TEXT NOT NULL,
  safety_guardrail_triggered BOOLEAN NOT NULL DEFAULT FALSE,
  escalated_to_doctor BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Regional Chiguru PHC Stockout & Risk Heatmap
CREATE TABLE IF NOT EXISTS public.phc_stockout_heatmap (
  facility_id TEXT PRIMARY KEY,
  facility_name TEXT NOT NULL,
  taluk TEXT NOT NULL,
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  active_high_risk_count INTEGER NOT NULL DEFAULT 0,
  iron_folate_stock_status TEXT NOT NULL DEFAULT 'adequate'
    CHECK (iron_folate_stock_status IN ('adequate', 'low', 'stockout')),
  oxytocin_stock_status TEXT NOT NULL DEFAULT 'adequate'
    CHECK (oxytocin_stock_status IN ('adequate', 'low', 'stockout')),
  mgso4_stock_status TEXT NOT NULL DEFAULT 'adequate'
    CHECK (mgso4_stock_status IN ('adequate', 'low', 'stockout')),
  blood_units_available INTEGER NOT NULL DEFAULT 0,
  composite_stress_score DOUBLE PRECISION NOT NULL DEFAULT 0
    CHECK (composite_stress_score >= 0 AND composite_stress_score <= 100),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================================
-- Indexes (Idempotent)
-- ============================================================================
CREATE INDEX IF NOT EXISTS idx_care_appointments_patient_time
  ON public.care_appointments (patient_id, scheduled_at DESC);
CREATE INDEX IF NOT EXISTS idx_care_appointments_doctor_status
  ON public.care_appointments (doctor_id, status, scheduled_at ASC);

CREATE INDEX IF NOT EXISTS idx_lab_test_bookings_patient_time
  ON public.lab_test_bookings (patient_id, scheduled_date DESC);
CREATE INDEX IF NOT EXISTS idx_lab_test_bookings_abnormal
  ON public.lab_test_bookings (abnormal_flag, status, scheduled_date DESC);

CREATE INDEX IF NOT EXISTS idx_maternal_immunizations_patient_week
  ON public.maternal_immunizations (patient_id, due_gestational_week ASC);

CREATE INDEX IF NOT EXISTS idx_welfare_schemes_patient
  ON public.welfare_scheme_enrollments (patient_id, scheme_code);

CREATE INDEX IF NOT EXISTS idx_specialist_agent_logs_patient_session
  ON public.specialist_agent_logs (patient_id, session_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_specialist_agent_logs_escalated
  ON public.specialist_agent_logs (escalated_to_doctor, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_phc_stockout_heatmap_taluk_score
  ON public.phc_stockout_heatmap (taluk, composite_stress_score DESC);

-- ============================================================================
-- Supabase Realtime Publication Setup (Idempotent)
-- ============================================================================
DO $$
DECLARE
  tbl TEXT;
  realtime_tables TEXT[] := ARRAY[
    'care_appointments',
    'lab_test_bookings',
    'maternal_immunizations',
    'welfare_scheme_enrollments',
    'specialist_agent_logs',
    'phc_stockout_heatmap'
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
