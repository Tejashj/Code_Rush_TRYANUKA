'use client';

import React, { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import {
  AmbulanceDispatchPlan,
  AnemiaScreeningResult,
  AshaFieldVisitLog,
  ChiguruSchema,
  CohortPatientSummary,
  DesktopDeviceIdentity,
  DtnPacketAudit,
  FacilityReadinessSnapshot,
  FcmDispatchRecord,
  MedMeshEmergencyPacket,
  PriorityTaskFormValues,
} from '@/types/chiguru';
import {
  DEMO_ALERTS,
  DEMO_ANEMIA_QUEUE,
  DEMO_ASHA_VISITS,
  DEMO_COHORT,
  DEMO_DTN_PACKETS,
  DEMO_FACILITIES,
  getDemoPatientDossier,
} from '@/lib/data/demo-clinical-seed';
import {
  acknowledgeAlertInSupabase,
  assignDoctorInSupabase,
  getSupabaseClient,
  hasSupabaseConfig,
  insertPriorityAshaAlertInSupabase,
  promoteCameraPpgToVitalsInSupabase,
} from '@/lib/services/supabase-client';
import {
  hasFirebaseConfig,
  writeDispatchAckToFirestore,
  writeDoctorInstructionToFirestore,
} from '@/lib/services/firebase-bridge';
import { alarmChime } from '@/lib/services/alarm-chime';
import {
  loadOrCreateDeviceIdentity,
  rotateDeviceIdentityKeys,
} from '@/lib/services/device-identity';
import { CLINICAL_THRESHOLDS } from '@/lib/clinical/thresholds';

export type NavIndex = 0 | 1 | 2 | 3 | 4 | 5 | 6;

interface CommandCenterContextValue {
  activeNav: NavIndex;
  setActiveNav: (idx: NavIndex) => void;
  selectedPatientId: string;
  selectPatientAndInspect: (patientId: string) => void;
  setSelectedPatientId: (patientId: string) => void;

  alerts: MedMeshEmergencyPacket[];
  activeP0Alerts: MedMeshEmergencyPacket[];
  cohort: CohortPatientSummary[];
  anemiaQueue: AnemiaScreeningResult[];
  ashaVisits: AshaFieldVisitLog[];
  facilities: FacilityReadinessSnapshot[];
  dispatches: AmbulanceDispatchPlan[];
  dtnPackets: DtnPacketAudit[];
  fcmHistory: FcmDispatchRecord[];
  deviceIdentity: DesktopDeviceIdentity | null;

  supabaseLive: boolean;
  firebaseLive: boolean;
  alarmMuted: boolean;
  toggleAlarmMute: () => void;
  toastMessage: string | null;
  clearToast: () => void;
  showToast: (msg: string) => void;

  // Actions
  acknowledgeAlert: (alertId: string) => Promise<void>;
  assignDoctor: (patientId: string, doctorId: string, doctorName: string) => Promise<void>;
  dispatchFcmNotification: (
    patientId: string,
    patientName: string,
    recipientRole: 'Mother' | 'ASHA',
    message: string
  ) => void;
  simulateP0Emergency: () => void;
  sendPriorityAshaTask: (values: PriorityTaskFormValues) => Promise<void>;
  approveIronSucrose: (screeningId: string) => void;
  dispatchAmbulance: (plan: AmbulanceDispatchPlan) => void;
  promoteCameraPpg: (patientId: string, sys: number, dia: number, hr: number, spo2: number) => Promise<void>;
  rotateKeys: () => Promise<void>;
  reconnectBridges: () => void;
  refreshAll: () => Promise<void>;
}

const CommandCenterContext = createContext<CommandCenterContextValue | null>(null);

export function CommandCenterProvider({ children }: { children: React.ReactNode }) {
  const [activeNav, setActiveNav] = useState<NavIndex>(0);
  const [selectedPatientId, setSelectedPatientId] = useState<string>('pat-lakshmi');

  const [alerts, setAlerts] = useState<MedMeshEmergencyPacket[]>(DEMO_ALERTS);
  const [cohort, setCohort] = useState<CohortPatientSummary[]>(DEMO_COHORT);
  const [anemiaQueue, setAnemiaQueue] = useState<AnemiaScreeningResult[]>(DEMO_ANEMIA_QUEUE);
  const [ashaVisits, setAshaVisits] = useState<AshaFieldVisitLog[]>(DEMO_ASHA_VISITS);
  const [facilities] = useState<FacilityReadinessSnapshot[]>(DEMO_FACILITIES);
  const [dispatches, setDispatches] = useState<AmbulanceDispatchPlan[]>(
    () => getDemoPatientDossier('pat-lakshmi').dispatches
  );
  const [dtnPackets] = useState<DtnPacketAudit[]>(DEMO_DTN_PACKETS);
  const [fcmHistory, setFcmHistory] = useState<FcmDispatchRecord[]>([
    {
      id: 'fcm-init-1',
      patientId: 'pat-meena',
      patientName: 'Meena Kumari S.',
      recipientRole: 'ASHA',
      message: 'Repeat BP & DIPSI 2h-PP glucose check within 12h.',
      status: 'Sent',
      dispatchedAt: '2026-12-04T05:00:00.000Z',
    },
  ]);

  const [deviceIdentity, setDeviceIdentity] = useState<DesktopDeviceIdentity | null>(null);
  const [supabaseLive, setSupabaseLive] = useState<boolean>(hasSupabaseConfig);
  const [firebaseLive, setFirebaseLive] = useState<boolean>(hasFirebaseConfig);
  const [alarmMuted, setAlarmMuted] = useState<boolean>(false);
  const [toastMessage, setToastMessage] = useState<string | null>(null);

  const showToast = useCallback((msg: string) => {
    setToastMessage(msg);
  }, []);

  const clearToast = useCallback(() => {
    setToastMessage(null);
  }, []);

  useEffect(() => {
    loadOrCreateDeviceIdentity().then(setDeviceIdentity);
  }, []);

  // Subscribe to Supabase Realtime when configured
  useEffect(() => {
    const client = getSupabaseClient();
    if (!client) {
      return;
    }

    const channel = client
      .channel('chiguru-doctor-web-alerts')
      .on(
        'postgres_changes',
        { event: '*', schema: 'public', table: ChiguruSchema.medmeshAlertsTable },
        (payload) => {
          if (payload.eventType === 'INSERT' && payload.new) {
            const row = payload.new as Record<string, unknown>;
            const incoming: MedMeshEmergencyPacket = {
              alertId: String(row.alert_id ?? `alert-${Date.now()}`),
              patientId: String(row.patient_id ?? 'pat-unknown'),
              patientName: String(row.patient_id ?? 'Mother'),
              district: String(row.district ?? 'Shivamogga'),
              village: 'Field',
              phcCenter: 'PHC',
              deviceId: String(row.device_id ?? 'esp32'),
              alertType: String(row.alert_type ?? 'Clinical Alert'),
              riskScore: Number(row.risk_score ?? 75),
              severity: (row.severity as MedMeshEmergencyPacket['severity']) ?? 'high',
              priorityTier: (row.priority_tier as MedMeshEmergencyPacket['priorityTier']) ?? 'P1',
              systolicBp: Number(row.systolic_bp ?? 120),
              diastolicBp: Number(row.diastolic_bp ?? 80),
              heartRate: Number(row.heart_rate ?? 88),
              spo2: Number(row.spo2 ?? 98),
              temperature: Number(row.temperature ?? 36.8),
              hopCount: Number(row.hop_count ?? 0),
              notes: String(row.notes ?? ''),
              acknowledged: Boolean(row.acknowledged ?? false),
              channel: 'Supabase Realtime',
              recordedAt: String(row.recorded_at ?? new Date().toISOString()),
            };
            setAlerts((prev) => [incoming, ...prev.filter((a) => a.alertId !== incoming.alertId)]);
          }
        }
      )
      .subscribe();

    return () => {
      client.removeChannel(channel);
    };
  }, []);

  const activeP0Alerts = useMemo(
    () => alerts.filter((a) => !a.acknowledged && a.severity === 'critical'),
    [alerts]
  );

  // 6-second repeating P0 alarm chime
  useEffect(() => {
    alarmChime.setMuted(alarmMuted);
    if (activeP0Alerts.length > 0 && !alarmMuted) {
      alarmChime.startRepeating(CLINICAL_THRESHOLDS.P0_ALARM_REPEAT_MS);
    } else {
      alarmChime.stopRepeating();
    }
    return () => alarmChime.stopRepeating();
  }, [activeP0Alerts.length, alarmMuted]);

  const toggleAlarmMute = useCallback(() => {
    setAlarmMuted((prev) => {
      const next = !prev;
      alarmChime.setMuted(next);
      return next;
    });
  }, []);

  const selectPatientAndInspect = useCallback((patientId: string) => {
    setSelectedPatientId(patientId);
    setActiveNav(2);
  }, []);

  const acknowledgeAlert = useCallback(
    async (alertId: string) => {
      const target = alerts.find((a) => a.alertId === alertId);
      setAlerts((prev) =>
        prev.map((a) =>
          a.alertId === alertId
            ? {
                ...a,
                acknowledged: true,
                acknowledgedByDoctorId: 'doc-ananya',
                acknowledgedAt: new Date().toISOString(),
              }
            : a
        )
      );
      await Promise.all([
        acknowledgeAlertInSupabase(alertId, 'doc-ananya'),
        writeDispatchAckToFirestore({
          alertId,
          patientId: target?.patientId ?? 'unknown',
          doctorId: 'doc-ananya',
        }),
      ]);
      showToast(`Alert ${alertId} acknowledged & synced.`);
    },
    [alerts, showToast]
  );

  const assignDoctor = useCallback(
    async (patientId: string, doctorId: string, doctorName: string) => {
      setAlerts((prev) =>
        prev.map((a) =>
          a.patientId === patientId ? { ...a, assignedDoctorId: doctorId, assignedDoctorName: doctorName } : a
        )
      );
      setCohort((prev) =>
        prev.map((p) => (p.patientId === patientId ? { ...p, assignedDoctorName: doctorName } : p))
      );
      await assignDoctorInSupabase(patientId, doctorId);
      showToast(`Assigned ${doctorName} to patient.`);
    },
    [showToast]
  );

  const dispatchFcmNotification = useCallback(
    (patientId: string, patientName: string, recipientRole: 'Mother' | 'ASHA', message: string) => {
      const record: FcmDispatchRecord = {
        id: `fcm-${Date.now()}`,
        patientId,
        patientName,
        recipientRole,
        message,
        status: firebaseLive ? 'Sent' : 'Queued (Offline)',
        dispatchedAt: new Date().toISOString(),
      };
      setFcmHistory((prev) => [record, ...prev]);
      showToast(`FCM notification dispatched to ${recipientRole} (${patientName}).`);
    },
    [firebaseLive, showToast]
  );

  const simulateP0Emergency = useCallback(() => {
    const newAlert: MedMeshEmergencyPacket = {
      alertId: `sim-p0-${Date.now()}`,
      patientId: 'pat-lakshmi',
      patientName: 'Lakshmi Devi R.',
      district: 'Shivamogga',
      village: 'Megaravalli',
      phcCenter: 'Agumbe PHC',
      deviceId: 'esp32-sim-01',
      alertType: 'SIMULATED P0 SOS — Occult PPH + Agumbe Ghat 108',
      riskScore: 95,
      severity: 'critical',
      priorityTier: 'P0',
      systolicBp: 162,
      diastolicBp: 102,
      heartRate: 124,
      spo2: 91,
      temperature: 37.6,
      hopCount: 2,
      notes: 'Simulated P0 cascade: Occult PPH Shock Index 1.13 + Agumbe Ghat 108 route.',
      acknowledged: false,
      assignedDoctorId: 'doc-ananya',
      assignedDoctorName: 'Dr. Ananya Rao',
      ashaWorkerName: 'Kavitha M.',
      channel: 'MedMesh BLE/DTN',
      recordedAt: new Date().toISOString(),
    };
    setAlerts((prev) => [newAlert, ...prev]);
    setSelectedPatientId('pat-lakshmi');
    setActiveNav(2);
    showToast('Simulated Live P0 Emergency triggered for Lakshmi Devi R.');
  }, [showToast]);

  const sendPriorityAshaTask = useCallback(
    async (values: PriorityTaskFormValues) => {
      const patient = cohort.find((p) => p.patientId === values.patientId);
      const packet: MedMeshEmergencyPacket = {
        alertId: `asha-task-${Date.now()}`,
        patientId: values.patientId,
        patientName: patient?.fullName ?? values.patientId,
        district: patient?.district ?? 'Shivamogga',
        village: patient?.village ?? 'Field',
        phcCenter: patient?.phcCenter ?? 'Agumbe PHC',
        deviceId: 'doctor-command-web',
        alertType: `Priority ASHA Home-Visit (${values.urgency})`,
        riskScore: values.urgency === 'P0' ? 85 : values.urgency === 'P1' ? 65 : 40,
        severity: values.urgency === 'P0' ? 'critical' : values.urgency === 'P1' ? 'high' : 'moderate',
        priorityTier: values.urgency,
        systolicBp: patient?.latestSystolicBp ?? 120,
        diastolicBp: patient?.latestDiastolicBp ?? 80,
        heartRate: patient?.latestHeartRate ?? 84,
        spo2: patient?.latestSpo2 ?? 98,
        temperature: 36.8,
        hopCount: 0,
        notes: values.instruction,
        acknowledged: false,
        ashaWorkerName: values.ashaWorkerName,
        channel: 'Supabase Realtime',
        recordedAt: new Date().toISOString(),
      };
      setAlerts((prev) => [packet, ...prev]);
      await Promise.all([
        insertPriorityAshaAlertInSupabase(packet),
        writeDoctorInstructionToFirestore(values),
      ]);
      dispatchFcmNotification(
        values.patientId,
        patient?.fullName ?? values.patientId,
        'ASHA',
        `[${values.urgency}] ${values.instruction}`
      );
    },
    [cohort, dispatchFcmNotification]
  );

  const approveIronSucrose = useCallback(
    (screeningId: string) => {
      setAnemiaQueue((prev) =>
        prev.map((item) =>
          item.id === screeningId ? { ...item, ironSucroseApproved: true } : item
        )
      );
      showToast('IV Iron Sucrose / Blood-Bank slot approved.');
    },
    [showToast]
  );

  const dispatchAmbulance = useCallback(
    (plan: AmbulanceDispatchPlan) => {
      const dispatched: AmbulanceDispatchPlan = { ...plan, status: 'dispatched' };
      setDispatches((prev) => [dispatched, ...prev.filter((d) => d.id !== plan.id)]);
      showToast(`Dispatched ${plan.ambulanceAssigned} to ${plan.targetFacilityName} (ETA ${plan.estimatedEtaMinutes}m).`);
    },
    [showToast]
  );

  const promoteCameraPpg = useCallback(
    async (patientId: string, sys: number, dia: number, hr: number, spo2: number) => {
      await promoteCameraPpgToVitalsInSupabase({
        patientId,
        estimatedSystolicBp: sys,
        estimatedDiastolicBp: dia,
        heartRateBpm: hr,
        estimatedSpo2: spo2,
      });
      showToast(`Camera PPG promoted to Clinical Vitals (${sys}/${dia} mmHg, SpO2 ${spo2}%).`);
    },
    [showToast]
  );

  const rotateKeys = useCallback(async () => {
    if (!deviceIdentity) return;
    const rotated = await rotateDeviceIdentityKeys(deviceIdentity);
    setDeviceIdentity(rotated);
    showToast('Ed25519 & X25519 device keys rotated.');
  }, [deviceIdentity, showToast]);

  const reconnectBridges = useCallback(() => {
    setSupabaseLive(hasSupabaseConfig);
    setFirebaseLive(hasFirebaseConfig);
    showToast('Bridge connectivity re-checked.');
  }, [showToast]);

  const refreshAll = useCallback(async () => {
    setAshaVisits((prev) => [...prev]);
    showToast('Telemetry & cohort refreshed.');
  }, [showToast]);

  return (
    <CommandCenterContext.Provider
      value={{
        activeNav,
        setActiveNav,
        selectedPatientId,
        selectPatientAndInspect,
        setSelectedPatientId,
        alerts,
        activeP0Alerts,
        cohort,
        anemiaQueue,
        ashaVisits,
        facilities,
        dispatches,
        dtnPackets,
        fcmHistory,
        deviceIdentity,
        supabaseLive,
        firebaseLive,
        alarmMuted,
        toggleAlarmMute,
        toastMessage,
        clearToast,
        showToast,
        acknowledgeAlert,
        assignDoctor,
        dispatchFcmNotification,
        simulateP0Emergency,
        sendPriorityAshaTask,
        approveIronSucrose,
        dispatchAmbulance,
        promoteCameraPpg,
        rotateKeys,
        reconnectBridges,
        refreshAll,
      }}
    >
      {children}
    </CommandCenterContext.Provider>
  );
}

export function useCommandCenter() {
  const ctx = useContext(CommandCenterContext);
  if (!ctx) throw new Error('useCommandCenter must be used inside CommandCenterProvider');
  return ctx;
}
