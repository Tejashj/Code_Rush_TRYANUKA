-- ============================================================================
-- Chiguru Maternal Health Platform — ESP32 FSR & Heart Rate Telemetry (003)
-- Idempotent PostgreSQL migration for storing validated AD8232 ECG BPM and
-- single-zone FSR pressure readings captured via MaternalMonitoringScreen.
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE IF NOT EXISTS public.esp32_fsr_hr_logs (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  patient_id TEXT NOT NULL,
  recorded_by_user_id TEXT,
  device_id TEXT NOT NULL DEFAULT 'esp32_fsr_monitor',
  uptime_ms BIGINT NOT NULL DEFAULT 0,
  bpm INTEGER CHECK (bpm IS NULL OR (bpm >= 35 AND bpm <= 220)),
  bpm_valid BOOLEAN NOT NULL DEFAULT FALSE,
  lead_off BOOLEAN NOT NULL DEFAULT TRUE,
  ecg_raw INTEGER,
  ecg_signal INTEGER,
  fsr_raw INTEGER CHECK (fsr_raw IS NULL OR fsr_raw > 0),
  fsr_baseline INTEGER,
  fsr_level INTEGER CHECK (fsr_level IS NULL OR (fsr_level >= 0 AND fsr_level <= 100)),
  fsr_pressed BOOLEAN NOT NULL DEFAULT FALSE,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_esp32_fsr_hr_logs_patient_time
  ON public.esp32_fsr_hr_logs (patient_id, recorded_at DESC);

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    IF NOT EXISTS (
      SELECT 1
      FROM pg_publication_tables
      WHERE pubname = 'supabase_realtime'
        AND schemaname = 'public'
        AND tablename = 'esp32_fsr_hr_logs'
    ) THEN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.esp32_fsr_hr_logs;
    END IF;
  END IF;
END $$;
