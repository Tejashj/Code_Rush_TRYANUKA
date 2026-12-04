'use client';

import React, { useEffect, useMemo, useState } from 'react';
import dynamic from 'next/dynamic';
import {
  CartesianGrid,
  Line,
  LineChart,
  ReferenceArea,
  ReferenceLine,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import {
  AlertTriangle,
  CheckCircle2,
  Download,
  FileText,
  Maximize2,
  Minimize2,
  Pause,
  Play,
  RefreshCw,
  Send,
  X,
} from 'lucide-react';
import { useCommandCenter } from '@/context/CommandCenterContext';
import { getDemoPatientDossier } from '@/lib/data/demo-clinical-seed';
import {
  buildRuleBasedSbarBrief,
  CLINICAL_THRESHOLDS,
  HADLOCK_EFW_CURVE,
  inferReferralAcuity,
  isOccultPphPreCrash,
  isStealthBpDrift,
  recommendReferralPlan,
} from '@/lib/clinical/thresholds';
import { FetalPresentation, SbarTriageBrief } from '@/types/chiguru';

const FetalWomb3DViewport = dynamic(
  () => import('./inspector/FetalWomb3DViewport').then((m) => m.FetalWomb3DViewport),
  {
    ssr: false,
    loading: () => (
      <div className="flex h-60 items-center justify-center rounded-md border border-[#E8EDF3] bg-[#F7F9FC] text-xs text-[#718096]">
        Loading 3D Fetal Twin...
      </div>
    ),
  }
);

type InspectorTab = 'overview' | 'vitals' | 'fetal' | 'postnatal' | 'labs';

const CHART_TOOLTIP = {
  backgroundColor: '#FFFFFF',
  borderColor: '#E8EDF3',
  borderRadius: '6px',
  color: '#172B4D',
  fontSize: '12px',
};

export function PatientInspectorView() {
  const {
    cohort,
    anemiaQueue,
    facilities,
    selectedPatientId,
    setSelectedPatientId,
    dispatchFcmNotification,
    dispatchAmbulance,
    promoteCameraPpg,
    showToast,
  } = useCommandCenter();

  const patient = useMemo(
    () => cohort.find((p) => p.patientId === selectedPatientId) ?? cohort[0],
    [cohort, selectedPatientId]
  );

  const dossier = useMemo(() => getDemoPatientDossier(patient.patientId), [patient.patientId]);
  const patientAnemia = useMemo(
    () => anemiaQueue.filter((a) => a.patientId === patient.patientId),
    [anemiaQueue, patient.patientId]
  );

  const [activeTab, setActiveTab] = useState<InspectorTab>('overview');
  const [sbar, setSbar] = useState<SbarTriageBrief>(() =>
    buildRuleBasedSbarBrief({
      patient,
      latestVitals: dossier.vitals[dossier.vitals.length - 1],
      forecast: dossier.forecast,
      epdsScore: dossier.epds[dossier.epds.length - 1]?.totalScore,
      prescriptions: dossier.prescriptions,
      triggeredSos: patient.hasActiveP0,
    })
  );
  const [sbarLoading, setSbarLoading] = useState(false);

  const [replayWeek, setReplayWeek] = useState(dossier.fetalTwin.gestationalWeeks);
  const [isPlaying, setIsPlaying] = useState(false);
  const [uterineOpacity, setUterineOpacity] = useState(0.28);
  const [presentation, setPresentation] = useState<FetalPresentation>(
    dossier.fetalTwin.fetalPresentation
  );
  const [showGhost, setShowGhost] = useState(true);
  const [fullscreen3D, setFullscreen3D] = useState(false);

  const [ppgZoom5s, setPpgZoom5s] = useState(false);
  const [hrAcked, setHrAcked] = useState(false);
  const [nstAcked, setNstAcked] = useState(false);
  const [referralSlipOpen, setReferralSlipOpen] = useState(false);

  const [prevPatientId, setPrevPatientId] = useState(patient.patientId);
  if (prevPatientId !== patient.patientId) {
    setPrevPatientId(patient.patientId);
    setReplayWeek(dossier.fetalTwin.gestationalWeeks);
    setPresentation(dossier.fetalTwin.fetalPresentation);
    setHrAcked(dossier.hrAnomaly.acknowledged);
    setNstAcked(false);
    setSbar(
      buildRuleBasedSbarBrief({
        patient,
        latestVitals: dossier.vitals[dossier.vitals.length - 1],
        forecast: dossier.forecast,
        epdsScore: dossier.epds[dossier.epds.length - 1]?.totalScore,
        prescriptions: dossier.prescriptions,
        triggeredSos: patient.hasActiveP0,
      })
    );
  }

  useEffect(() => {
    if (!isPlaying) return;
    const id = setInterval(() => {
      setReplayWeek((w) => (w >= 40 ? 20 : w + 1));
    }, 800);
    return () => clearInterval(id);
  }, [isPlaying]);

  const referralPlan = useMemo(() => {
    const acuity = inferReferralAcuity({
      gestationalWeek: patient.gestationalWeek,
      riskScore: patient.riskScore,
      systolicBp: patient.latestSystolicBp,
      bilirubinMgDl: dossier.postnatalVision[0]?.bilirubinMgDl,
      pphPreCrash: isOccultPphPreCrash(dossier.pph),
      cumulativeBloodLossMl: dossier.bloodLoss[dossier.bloodLoss.length - 1]?.cumulative24hMl,
      hbGdl: patient.latestHbGdl,
    });
    return recommendReferralPlan({
      patient,
      acuity,
      facilities,
      hazard: patient.phcCenter.includes('Agumbe') ? 'moderate_rain' : 'clear',
    });
  }, [patient, dossier, facilities]);

  const handleGenerateSbar = async () => {
    setSbarLoading(true);
    try {
      const res = await fetch('/api/sbar', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          patient,
          latestVitals: dossier.vitals[dossier.vitals.length - 1],
          forecast: dossier.forecast,
          epdsScore: dossier.epds[dossier.epds.length - 1]?.totalScore,
          prescriptions: dossier.prescriptions,
          triggeredSos: patient.hasActiveP0,
        }),
      });
      if (res.ok) {
        const data = (await res.json()) as SbarTriageBrief;
        setSbar(data);
        showToast(`SBAR brief refreshed (${data.source}).`);
      }
    } finally {
      setSbarLoading(false);
    }
  };

  const downloadReferralHtml = () => {
    const html = `<!DOCTYPE html><html><head><title>RCH Referral Slip - ${patient.fullName}</title><style>body{font-family:sans-serif;padding:32px;max-width:720px;margin:auto}h1{color:#172B4D}table{width:100%;border-collapse:collapse;margin-top:16px}td,th{border:1px solid #cbd5e1;padding:8px;text-align:left}</style></head><body><h1>Official RCH Maternal Referral Handover Slip</h1><p><strong>Patient:</strong> ${patient.fullName} (${patient.gestationalWeek}w GA) | <strong>PHC:</strong> ${patient.phcCenter}</p><table><tr><th>Target Facility</th><td>${referralPlan.targetFacilityName}</td></tr><tr><th>Ambulance</th><td>${referralPlan.ambulanceAssigned} (ETA ${referralPlan.estimatedEtaMinutes} min)</td></tr><tr><th>SBAR Situation</th><td>${sbar.situation}</td></tr><tr><th>SBAR Assessment</th><td>${sbar.assessment}</td></tr><tr><th>SBAR Recommendation</th><td>${sbar.recommendation}</td></tr></table></body></html>`;
    const blob = new Blob([html], { type: 'text/html' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `RCH_Referral_${patient.patientId}.html`;
    a.click();
    URL.revokeObjectURL(url);
    showToast('Printable RCH Referral HTML downloaded.');
  };

  const latestEpds = dossier.epds[dossier.epds.length - 1];
  const epdsLocked =
    (latestEpds?.totalScore ?? 0) >= CLINICAL_THRESHOLDS.EPDS_EMERGENCY_LOCK_SCORE ||
    latestEpds?.selfHarmFlag;

  const ppgChartData = useMemo(() => {
    const samples = ppgZoom5s
      ? dossier.ppg.waveformSamples.slice(0, 30)
      : dossier.ppg.waveformSamples;
    return samples.map((val, idx) => ({ idx, val }));
  }, [dossier.ppg.waveformSamples, ppgZoom5s]);

  const nstChartData = useMemo(
    () => dossier.nst.fhrTraceBpm.map((fhr, min) => ({ min: `${min * 0.5}m`, fhr })),
    [dossier.nst.fhrTraceBpm]
  );

  return (
    <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
      {/* Left Cohort Selector */}
      <aside className="h-fit rounded-lg border border-[#E8EDF3] bg-white p-2 lg:sticky lg:top-0 lg:col-span-3">
        <div className="px-2.5 py-2 text-[11px] font-semibold uppercase tracking-wider text-[#718096]">
          Cohort ({cohort.length})
        </div>
        <div className="divide-y divide-[#E8EDF3]">
          {cohort.map((m) => (
            <button
              key={m.patientId}
              onClick={() => setSelectedPatientId(m.patientId)}
              className={`w-full px-2.5 py-2.5 text-left transition-colors ${
                m.patientId === patient.patientId
                  ? 'bg-[#EFF6FF]'
                  : 'hover:bg-[#F7F9FC]'
              }`}
            >
              <div className="flex items-center justify-between text-xs">
                <span
                  className={`font-semibold ${
                    m.patientId === patient.patientId ? 'text-[#2563EB]' : 'text-[#172B4D]'
                  }`}
                >
                  {m.fullName}
                </span>
                <span
                  className={`font-semibold ${
                    m.severity === 'critical'
                      ? 'text-[#DC2626]'
                      : m.severity === 'high'
                      ? 'text-[#D97706]'
                      : 'text-[#718096]'
                  }`}
                >
                  {m.riskScore}
                </span>
              </div>
              <div className="mt-0.5 text-[11px] text-[#718096]">
                {m.gestationalWeek}w • {m.phcCenter}
              </div>
            </button>
          ))}
        </div>
      </aside>

      {/* Right Clinical Workbench */}
      <div className="space-y-5 lg:col-span-9">
        {/* Compact Patient Summary Header */}
        <div className="rounded-lg border border-[#E8EDF3] bg-white p-4">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <div className="flex items-center gap-2.5">
                <h2 className="text-base font-semibold text-[#172B4D]">{patient.fullName}</h2>
                <span
                  className={`rounded px-2 py-0.5 text-[11px] font-semibold uppercase ${
                    patient.severity === 'critical'
                      ? 'bg-red-50 text-[#DC2626]'
                      : patient.severity === 'high'
                      ? 'bg-amber-50 text-[#D97706]'
                      : 'bg-green-50 text-[#16A34A]'
                  }`}
                >
                  {patient.severity} ({patient.riskScore}/100)
                </span>
              </div>
              <p className="mt-0.5 text-xs text-[#718096]">
                {patient.gestationalWeek}w GA • {patient.phcCenter} ({patient.village}) • ASHA:{' '}
                {patient.ashaWorkerName}
              </p>
            </div>

            <div className="flex flex-wrap gap-2 text-xs">
              <button
                onClick={() =>
                  dispatchFcmNotification(
                    patient.patientId,
                    patient.fullName,
                    'Mother',
                    'Doctor Care Note: Please monitor BP and rest in left lateral position.'
                  )
                }
                className="inline-flex items-center gap-1.5 rounded-md border border-[#E8EDF3] bg-white px-3 py-1.5 font-medium text-[#172B4D] hover:bg-[#F7F9FC]"
              >
                <Send className="h-3.5 w-3.5 text-[#718096]" />
                FCM Care Note
              </button>
              <button
                onClick={() => setReferralSlipOpen(true)}
                className="inline-flex items-center gap-1.5 rounded-md bg-[#2563EB] px-3 py-1.5 font-medium text-white hover:bg-blue-700"
              >
                <FileText className="h-3.5 w-3.5" />
                RCH Referral Slip
              </button>
            </div>
          </div>

          {/* Section Tabs */}
          <div className="mt-4 flex flex-wrap gap-5 border-t border-[#E8EDF3] pt-3 text-xs">
            {(
              [
                ['overview', 'Overview & SBAR'],
                ['vitals', 'Vitals & Digital Twin'],
                ['fetal', 'Fetal & Labor'],
                ['postnatal', 'Postnatal & PPH'],
                ['labs', 'Labs, Anemia & Rx'],
              ] as [InspectorTab, string][]
            ).map(([key, label]) => (
              <button
                key={key}
                onClick={() => setActiveTab(key)}
                className={`border-b-2 pb-1 font-medium transition-colors ${
                  activeTab === key
                    ? 'border-[#2563EB] text-[#2563EB]'
                    : 'border-transparent text-[#718096] hover:text-[#172B4D]'
                }`}
              >
                {label}
              </button>
            ))}
          </div>
        </div>

        {/* TAB 1: OVERVIEW & SBAR (Panels B, D, G, J) */}
        {activeTab === 'overview' && (
          <div className="space-y-5">
            {/* B. Referral Dispatch */}
            <section className="rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <div>
                  <h3 className="text-sm font-semibold text-[#172B4D]">Referral & Dispatch Plan</h3>
                  <p className="mt-1 text-[#4A5568]">
                    Target: <strong>{referralPlan.targetFacilityName}</strong> • Unit:{' '}
                    <strong>{referralPlan.ambulanceAssigned}</strong> • ETA:{' '}
                    <strong className="text-[#D97706]">{referralPlan.estimatedEtaMinutes} min</strong>{' '}
                    • Hazard: <span className="uppercase">{referralPlan.monsoonHazardLevel.replace('_', ' ')}</span>
                  </p>
                  <p className="mt-0.5 text-[#718096]">{referralPlan.routeNotes}</p>
                </div>
                <div className="flex gap-2">
                  <button
                    onClick={downloadReferralHtml}
                    className="inline-flex items-center gap-1 rounded-md border border-[#E8EDF3] px-2.5 py-1.5 font-medium text-[#4A5568] hover:bg-[#F7F9FC]"
                  >
                    <Download className="h-3.5 w-3.5" />
                    HTML
                  </button>
                  <button
                    onClick={() => dispatchAmbulance(referralPlan)}
                    className="rounded-md bg-[#DC2626] px-3 py-1.5 font-medium text-white hover:bg-red-700"
                  >
                    Dispatch 108 & Reserve Bed
                  </button>
                </div>
              </div>
            </section>

            {/* D. SBAR Triage Brief */}
            <section className="rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
              <div className="mb-3 flex flex-wrap items-center justify-between gap-2">
                <div className="flex items-center gap-2">
                  <h3 className="text-sm font-semibold text-[#172B4D]">SBAR Triage Brief</h3>
                  <span className="text-[11px] text-[#718096]">({sbar.source})</span>
                </div>
                <div className="flex gap-2">
                  <button
                    onClick={handleGenerateSbar}
                    disabled={sbarLoading}
                    className="inline-flex items-center gap-1 rounded-md border border-[#E8EDF3] px-2.5 py-1 font-medium text-[#4A5568] hover:bg-[#F7F9FC]"
                  >
                    <RefreshCw className={`h-3 w-3 ${sbarLoading ? 'animate-spin' : ''}`} />
                    Refresh SBAR
                  </button>
                  <button
                    onClick={() =>
                      dispatchFcmNotification(
                        patient.patientId,
                        patient.fullName,
                        'ASHA',
                        sbar.recommendation
                      )
                    }
                    className="rounded-md bg-[#2563EB] px-3 py-1 font-medium text-white hover:bg-blue-700"
                  >
                    Dispatch to ASHA
                  </button>
                </div>
              </div>
              <div className="grid grid-cols-1 gap-3 md:grid-cols-2">
                <div className="border-l-2 border-[#2563EB] pl-3">
                  <div className="font-semibold text-[#172B4D]">Situation</div>
                  <p className="mt-0.5 text-[#4A5568]">{sbar.situation}</p>
                </div>
                <div className="border-l-2 border-[#0D9488] pl-3">
                  <div className="font-semibold text-[#172B4D]">Background</div>
                  <p className="mt-0.5 text-[#4A5568]">{sbar.background}</p>
                </div>
                <div className="border-l-2 border-[#D97706] pl-3">
                  <div className="font-semibold text-[#172B4D]">Assessment</div>
                  <p className="mt-0.5 text-[#4A5568]">{sbar.assessment}</p>
                </div>
                <div className="border-l-2 border-[#DC2626] pl-3">
                  <div className="font-semibold text-[#172B4D]">Recommendation</div>
                  <p className="mt-0.5 text-[#4A5568]">{sbar.recommendation}</p>
                </div>
              </div>
            </section>

            {/* G. Voice Triage & J. Subjective Preeclampsia */}
            <div className="grid grid-cols-1 gap-5 md:grid-cols-2">
              <section className="rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
                <h3 className="mb-3 text-sm font-semibold text-[#172B4D]">
                  Subjective Preeclampsia Check-in
                </h3>
                <div className="grid grid-cols-2 gap-y-2 text-[#4A5568]">
                  <div>Headache: <strong className="text-[#172B4D]">{dossier.subjective.headacheSeverity}/10</strong></div>
                  <div>Scotoma: <strong className="text-[#172B4D]">{dossier.subjective.scotoma ? 'YES' : 'No'}</strong></div>
                  <div>Diplopia: <strong className="text-[#172B4D]">{dossier.subjective.diplopiaPhotopsia ? 'YES' : 'No'}</strong></div>
                  <div>Pedal Edema: <strong className="text-[#172B4D]">{dossier.subjective.pedalEdema ? 'YES' : 'No'}</strong></div>
                  <div>Air Hunger: <strong className="text-[#172B4D]">{dossier.subjective.airHungerIntuition ? 'YES' : 'No'}</strong></div>
                  <div>Composite Score: <strong className="text-[#172B4D]">{dossier.subjective.compositeScore}</strong></div>
                </div>
              </section>

              <section className="rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
                <h3 className="mb-3 text-sm font-semibold text-[#172B4D]">
                  Vernacular Voice Triage
                </h3>
                {dossier.voiceTriage.map((vt) => (
                  <div key={vt.id} className="space-y-1">
                    <div className="flex items-center justify-between">
                      <span className="uppercase text-[#2563EB]">Lang: {vt.languageCode}</span>
                      {vt.autoSosTriggered && (
                        <span className="font-semibold text-[#DC2626]">AUTO-SOS TRIGGERED</span>
                      )}
                    </div>
                    <p className="font-medium text-[#172B4D]">{vt.transcript}</p>
                    <p className="text-[#718096]">{vt.englishSummary}</p>
                  </div>
                ))}
              </section>
            </div>
          </div>
        )}

        {/* TAB 2: VITALS & DIGITAL TWIN (Panels E, F, H, N, Q) */}
        {activeTab === 'vitals' && (
          <div className="space-y-5">
            <div className="grid grid-cols-1 gap-5 xl:grid-cols-2">
              <section className="rounded-lg border border-[#E8EDF3] bg-white p-4">
                <div className="mb-3 flex items-center justify-between">
                  <h3 className="text-sm font-semibold text-[#172B4D]">Digital Twin 72h Trajectory</h3>
                  {isStealthBpDrift(dossier.forecast) && (
                    <span className="text-xs font-semibold text-[#D97706]">
                      Stealth BP Drift (+{dossier.forecast.bpDriftDelta} mmHg)
                    </span>
                  )}
                </div>
                <div className="h-44 w-full">
                  <ResponsiveContainer width="100%" height="100%">
                    <LineChart data={dossier.forecast.trajectoryPoints}>
                      <CartesianGrid strokeDasharray="3 3" stroke="#E8EDF3" />
                      <XAxis dataKey="hourOffset" stroke="#718096" fontSize={11} />
                      <YAxis domain={[0, 100]} stroke="#718096" fontSize={11} />
                      <Tooltip contentStyle={CHART_TOOLTIP} />
                      <Line type="monotone" dataKey="preeclampsiaRisk" stroke="#DC2626" strokeWidth={2} name="Preeclampsia %" />
                      <Line type="monotone" dataKey="pretermRisk" stroke="#2563EB" strokeWidth={2} name="Preterm %" />
                    </LineChart>
                  </ResponsiveContainer>
                </div>
              </section>

              <section className="rounded-lg border border-[#E8EDF3] bg-white p-4">
                <h3 className="mb-3 text-sm font-semibold text-[#172B4D]">Vitals Telemetry (BP & SpO2)</h3>
                <div className="h-44 w-full">
                  <ResponsiveContainer width="100%" height="100%">
                    <LineChart data={dossier.vitals}>
                      <CartesianGrid strokeDasharray="3 3" stroke="#E8EDF3" />
                      <XAxis dataKey="source" hide />
                      <YAxis stroke="#718096" fontSize={11} />
                      <Tooltip contentStyle={CHART_TOOLTIP} />
                      <ReferenceLine y={CLINICAL_THRESHOLDS.HTN_SYSTOLIC_MMHG} stroke="#DC2626" strokeDasharray="3 3" />
                      <Line type="monotone" dataKey="systolicBp" stroke="#DC2626" strokeWidth={2} name="Systolic BP" />
                      <Line type="monotone" dataKey="spo2" stroke="#0D9488" strokeWidth={2} name="SpO2 %" />
                    </LineChart>
                  </ResponsiveContainer>
                </div>
              </section>
            </div>

            <div className="grid grid-cols-1 gap-5 xl:grid-cols-3">
              {/* F. HR Anomaly */}
              <section className="rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
                <h3 className="mb-2 text-sm font-semibold text-[#172B4D]">HR Anomaly Agent</h3>
                <div className="font-medium text-[#172B4D]">
                  {dossier.hrAnomaly.patternType} (Z-Score {dossier.hrAnomaly.zScore})
                </div>
                <p className="mt-1 text-[#718096]">{dossier.hrAnomaly.explanation}</p>
                <button
                  onClick={() => {
                    setHrAcked(true);
                    showToast('HR Trend Alert acknowledged.');
                  }}
                  disabled={hrAcked}
                  className="mt-3 rounded-md border border-[#E8EDF3] px-2.5 py-1 font-medium text-[#172B4D] hover:bg-[#F7F9FC] disabled:opacity-50"
                >
                  {hrAcked ? 'HR Alert Acknowledged' : 'Acknowledge HR Alert'}
                </button>
              </section>

              {/* N. Cuffless PTT */}
              <section className="rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
                <div className="mb-2 flex items-center justify-between">
                  <h3 className="text-sm font-semibold text-[#172B4D]">Cuffless PTT</h3>
                  {dossier.ptt[0].arterialStiffnessIndex >= CLINICAL_THRESHOLDS.PTT_STIFFNESS_SPIKE && (
                    <span className="font-semibold text-[#DC2626]">Stiffness &ge; 1.4</span>
                  )}
                </div>
                <div className="grid grid-cols-2 gap-y-1.5 text-[#4A5568]">
                  <div>PTT: <strong className="text-[#172B4D]">{dossier.ptt[0].pttMilliseconds} ms</strong></div>
                  <div>PWV: <strong className="text-[#172B4D]">{dossier.ptt[0].pulseWaveVelocityMs} m/s</strong></div>
                  <div>Derived BP: <strong className="text-[#172B4D]">{dossier.ptt[0].estimatedSystolicBp}/{dossier.ptt[0].estimatedDiastolicBp}</strong></div>
                  <div>Stiffness: <strong className="text-[#172B4D]">{dossier.ptt[0].arterialStiffnessIndex}</strong></div>
                </div>
              </section>

              {/* Q. Camera PPG */}
              <section className="rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
                <div className="mb-2 flex items-center justify-between">
                  <h3 className="text-sm font-semibold text-[#172B4D]">Camera PPG (30Hz)</h3>
                  <button
                    onClick={() => setPpgZoom5s((z) => !z)}
                    className="text-[#2563EB] hover:underline"
                  >
                    {ppgZoom5s ? 'Full 20s' : '5s Notch Zoom'}
                  </button>
                </div>
                <div className="h-20 w-full">
                  <ResponsiveContainer width="100%" height="100%">
                    <LineChart data={ppgChartData}>
                      <Line type="monotone" dataKey="val" stroke="#DC2626" strokeWidth={1.5} dot={false} />
                    </LineChart>
                  </ResponsiveContainer>
                </div>
                <div className="mt-2 flex items-center justify-between">
                  <span className="text-[#718096]">
                    SQI {(dossier.ppg.signalQualityIndex * 100).toFixed(0)}%
                  </span>
                  <button
                    onClick={() =>
                      promoteCameraPpg(
                        patient.patientId,
                        dossier.ppg.estimatedSystolicBp,
                        dossier.ppg.estimatedDiastolicBp,
                        dossier.ppg.heartRateBpm,
                        dossier.ppg.estimatedSpo2
                      )
                    }
                    className="rounded bg-[#2563EB] px-2.5 py-1 font-medium text-white hover:bg-blue-700"
                  >
                    Promote to Vitals
                  </button>
                </div>
              </section>
            </div>
          </div>
        )}

        {/* TAB 3: FETAL & LABOR (Panels C, O, P) */}
        {activeTab === 'fetal' && (
          <div className="space-y-5">
            <section
              className={`rounded-lg border border-[#E8EDF3] bg-white p-4 ${
                fullscreen3D ? 'fixed inset-4 z-50 overflow-y-auto shadow-xl' : ''
              }`}
            >
              <div className="mb-3 flex items-center justify-between">
                <div>
                  <h3 className="text-sm font-semibold text-[#172B4D]">
                    Fetal Womb Twin (3D + Hadlock EFW)
                  </h3>
                  <p className="text-xs text-[#718096]">{dossier.fetalTwin.clinicalStageNotes}</p>
                </div>
                <button
                  onClick={() => setFullscreen3D((f) => !f)}
                  className="inline-flex items-center gap-1 rounded-md border border-[#E8EDF3] px-2.5 py-1 text-xs text-[#4A5568] hover:bg-[#F7F9FC]"
                >
                  {fullscreen3D ? <Minimize2 className="h-3.5 w-3.5" /> : <Maximize2 className="h-3.5 w-3.5" />}
                  {fullscreen3D ? 'Exit' : 'Fullscreen'}
                </button>
              </div>

              <div className="grid grid-cols-1 gap-5 xl:grid-cols-2">
                <div className="space-y-3">
                  <FetalWomb3DViewport
                    gestationalWeeks={replayWeek}
                    uterineOpacity={uterineOpacity}
                    presentation={presentation}
                    showIntergrowthGhost={showGhost}
                  />
                  <div className="grid grid-cols-2 gap-3 text-xs">
                    <div>
                      <div className="mb-1 flex items-center justify-between text-[#4A5568]">
                        <span>Stage: {replayWeek}w</span>
                        <button onClick={() => setIsPlaying((p) => !p)} className="text-[#2563EB]">
                          {isPlaying ? <Pause className="h-3.5 w-3.5" /> : <Play className="h-3.5 w-3.5" />}
                        </button>
                      </div>
                      <input
                        type="range"
                        min={20}
                        max={40}
                        value={replayWeek}
                        onChange={(e) => setReplayWeek(Number(e.target.value))}
                        className="w-full accent-[#2563EB]"
                      />
                    </div>
                    <div>
                      <div className="mb-1 text-[#4A5568]">
                        X-Ray Opacity: {Math.round(uterineOpacity * 100)}%
                      </div>
                      <input
                        type="range"
                        min={0.1}
                        max={0.8}
                        step={0.05}
                        value={uterineOpacity}
                        onChange={(e) => setUterineOpacity(Number(e.target.value))}
                        className="w-full accent-[#0D9488]"
                      />
                    </div>
                  </div>
                  <div className="flex flex-wrap items-center justify-between gap-2 text-xs">
                    <div className="flex gap-1">
                      {(['Cephalic', 'Breech', 'Transverse'] as FetalPresentation[]).map((pres) => (
                        <button
                          key={pres}
                          onClick={() => setPresentation(pres)}
                          className={`rounded px-2.5 py-1 font-medium ${
                            presentation === pres
                              ? 'bg-[#172B4D] text-white'
                              : 'border border-[#E8EDF3] text-[#4A5568]'
                          }`}
                        >
                          {pres}
                        </button>
                      ))}
                    </div>
                    <label className="flex items-center gap-1.5 text-[#4A5568]">
                      <input
                        type="checkbox"
                        checked={showGhost}
                        onChange={(e) => setShowGhost(e.target.checked)}
                      />
                      INTERGROWTH-21st Ghost
                    </label>
                  </div>
                </div>

                <div className="space-y-3">
                  <div className="h-44 w-full">
                    <ResponsiveContainer width="100%" height="100%">
                      <LineChart data={HADLOCK_EFW_CURVE}>
                        <CartesianGrid strokeDasharray="3 3" stroke="#E8EDF3" />
                        <XAxis dataKey="week" stroke="#718096" fontSize={11} />
                        <YAxis stroke="#718096" fontSize={11} />
                        <Tooltip contentStyle={CHART_TOOLTIP} />
                        <Line type="monotone" dataKey="p90" stroke="#D97706" dot={false} name="90th %ile (g)" />
                        <Line type="monotone" dataKey="p50" stroke="#0D9488" dot={false} name="50th %ile (g)" />
                        <Line type="monotone" dataKey="p10" stroke="#DC2626" dot={false} name="10th %ile (g)" />
                      </LineChart>
                    </ResponsiveContainer>
                  </div>
                  <div className="grid grid-cols-3 gap-2 text-xs text-[#4A5568]">
                    <div>EFW: <strong className="text-[#172B4D]">{dossier.fetalTwin.estimatedFetalWeightGrams} g</strong></div>
                    <div>BPD: <strong className="text-[#172B4D]">{dossier.fetalTwin.biparietalDiameterMm} mm</strong></div>
                    <div>HC: <strong className="text-[#172B4D]">{dossier.fetalTwin.headCircumferenceMm} mm</strong></div>
                    <div>AC: <strong className="text-[#172B4D]">{dossier.fetalTwin.abdominalCircumferenceMm} mm</strong></div>
                    <div>FL: <strong className="text-[#172B4D]">{dossier.fetalTwin.femurLengthMm} mm</strong></div>
                    <div>AFI: <strong className="text-[#172B4D]">{dossier.fetalTwin.amnioticFluidIndexCm} cm</strong></div>
                  </div>
                </div>
              </div>
            </section>

            <div className="grid grid-cols-1 gap-5 md:grid-cols-2">
              <section className="rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
                <div className="mb-2 flex items-center justify-between">
                  <h3 className="text-sm font-semibold text-[#172B4D]">Remote NST</h3>
                  {dossier.nst.isSimulatedSource && (
                    <span className="text-[11px] font-medium text-[#D97706]">Simulated Telemetry</span>
                  )}
                </div>
                <div className="h-28 w-full">
                  <ResponsiveContainer width="100%" height="100%">
                    <LineChart data={nstChartData}>
                      <YAxis domain={[90, 180]} hide />
                      <ReferenceArea y1={CLINICAL_THRESHOLDS.NST_FHR_LOW_BPM} y2={CLINICAL_THRESHOLDS.NST_FHR_HIGH_BPM} fill="#0D9488" fillOpacity={0.1} />
                      <Line type="monotone" dataKey="fhr" stroke="#2563EB" strokeWidth={1.75} dot={false} />
                    </LineChart>
                  </ResponsiveContainer>
                </div>
                <div className="mt-2 flex items-center justify-between">
                  <span className="text-[#4A5568]">
                    Baseline {dossier.nst.baselineFhrBpm} bpm • STV {dossier.nst.shortTermVariabilityMs} ms
                  </span>
                  <button
                    onClick={() => {
                      setNstAcked(true);
                      showToast('NST acknowledged & Emergency Ultrasound ordered.');
                    }}
                    disabled={nstAcked}
                    className="rounded bg-[#2563EB] px-2.5 py-1 font-medium text-white disabled:opacity-50"
                  >
                    {nstAcked ? 'Acked' : 'Acknowledge NST'}
                  </button>
                </div>
              </section>

              <section className="rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
                <h3 className="mb-3 text-sm font-semibold text-[#172B4D]">Kick & Contraction Monitor</h3>
                <div className="grid grid-cols-3 gap-2 text-[#4A5568]">
                  <div>Kicks: <strong className="text-[#172B4D]">{dossier.kickContraction.fetalKickCount}/hr</strong></div>
                  <div>Contractions: <strong className="text-[#172B4D]">{dossier.kickContraction.contractionCount}</strong></div>
                  <div>Stage: <strong className="text-[#172B4D]">{dossier.kickContraction.laborStageInference}</strong></div>
                </div>
                {dossier.kickContraction.reducedMovementAlert && (
                  <div className="mt-2 flex items-center gap-1.5 font-medium text-[#DC2626]">
                    <AlertTriangle className="h-3.5 w-3.5" /> Reduced Fetal Movement Alert
                  </div>
                )}
                <button
                  onClick={() => showToast('PHC Labor Room & Ambulance Alert dispatched.')}
                  className="mt-3 rounded-md bg-[#DC2626] px-3 py-1.5 font-medium text-white hover:bg-red-700"
                >
                  Dispatch Labor Room Alert
                </button>
              </section>
            </div>
          </div>
        )}

        {/* TAB 4: POSTNATAL & PPH (Panels I, K, L, M) */}
        {activeTab === 'postnatal' && (
          <div className="grid grid-cols-1 gap-5 md:grid-cols-2">
            <section className="rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
              <div className="mb-3 flex items-center justify-between">
                <h3 className="text-sm font-semibold text-[#172B4D]">PPH Compensatory Console</h3>
                {isOccultPphPreCrash(dossier.pph) && (
                  <span className="font-semibold text-[#DC2626]">OCCULT PPH</span>
                )}
              </div>
              <div className="grid grid-cols-2 gap-y-2 text-[#4A5568]">
                <div>CRI: <strong className="text-[#172B4D]">{dossier.pph.compensatoryReserveScore}/100</strong></div>
                <div>Shock Index: <strong className="text-[#172B4D]">{dossier.pph.shockIndex.toFixed(2)}</strong></div>
                <div>PPG PI: <strong className="text-[#172B4D]">{dossier.pph.ppgPerfusionIndex}</strong></div>
                <div>Dicrotic Notch: <strong className="text-[#172B4D]">{dossier.pph.dicroticNotchPresent ? 'Present' : 'Absent'}</strong></div>
              </div>
              <button
                onClick={() => showToast('Blood Bank (O-Neg) & Oxytocin Protocol mobilized.')}
                className="mt-3 rounded-md bg-[#DC2626] px-3 py-1.5 font-medium text-white hover:bg-red-700"
              >
                Mobilize Blood Bank & Oxytocin
              </button>
            </section>

            <section className="rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
              <h3 className="mb-2 text-sm font-semibold text-[#172B4D]">
                Blood Loss Audit (WHO 500/1000 mL)
              </h3>
              <div className="h-28 w-full">
                <ResponsiveContainer width="100%" height="100%">
                  <LineChart data={dossier.bloodLoss}>
                    <XAxis dataKey="lochiaStage" hide />
                    <YAxis stroke="#718096" fontSize={10} />
                    <ReferenceLine y={CLINICAL_THRESHOLDS.WHO_BLOOD_LOSS_VAGINAL_ML} stroke="#D97706" />
                    <ReferenceLine y={CLINICAL_THRESHOLDS.WHO_BLOOD_LOSS_CESAREAN_ML} stroke="#DC2626" />
                    <Line type="monotone" dataKey="cumulative24hMl" stroke="#DC2626" strokeWidth={2} />
                  </LineChart>
                </ResponsiveContainer>
              </div>
              <button
                onClick={() => showToast('PPH Bundle initiated.')}
                className="mt-2 rounded-md border border-[#E8EDF3] px-3 py-1.5 font-medium text-[#172B4D] hover:bg-[#F7F9FC]"
              >
                Initiate PPH Bundle
              </button>
            </section>

            <section className="rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
              <div className="mb-2 flex items-center justify-between">
                <h3 className="text-sm font-semibold text-[#172B4D]">EPDS Mental Health Trend</h3>
                {epdsLocked && (
                  <span className="font-semibold text-[#DC2626]">EMERGENCY LOCK (&ge;13)</span>
                )}
              </div>
              <div className="h-36 w-full">
                <ResponsiveContainer width="100%" height="100%">
                  <LineChart data={dossier.epds}>
                    <CartesianGrid strokeDasharray="3 3" stroke="#E8EDF3" />
                    <XAxis dataKey="riskTier" stroke="#718096" fontSize={11} />
                    <YAxis domain={[0, 30]} stroke="#718096" fontSize={11} />
                    <Tooltip contentStyle={CHART_TOOLTIP} />
                    <ReferenceLine y={CLINICAL_THRESHOLDS.EPDS_EMERGENCY_LOCK_SCORE} stroke="#DC2626" strokeDasharray="3 3" />
                    <Line type="monotone" dataKey="totalScore" stroke="#2563EB" strokeWidth={2} name="EPDS Score" />
                  </LineChart>
                </ResponsiveContainer>
              </div>
            </section>

            <section className="space-y-2.5 rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
              <h3 className="text-sm font-semibold text-[#172B4D]">Postnatal Vision Triage</h3>
              {dossier.postnatalVision.map((pv) => (
                <div key={pv.id} className="flex items-center justify-between border-b border-[#E8EDF3] pb-2 last:border-none last:pb-0">
                  {pv.screeningType === 'newborn_jaundice' ? (
                    <>
                      <span>Bilirubin: <strong>{pv.bilirubinMgDl} mg/dL</strong> ({pv.jaundiceZone})</span>
                      <button
                        onClick={() => showToast('NICU Phototherapy Unit reserved.')}
                        className="rounded bg-[#2563EB] px-2.5 py-1 font-medium text-white"
                      >
                        Reserve NICU
                      </button>
                    </>
                  ) : (
                    <>
                      <span>Incision: <strong className="uppercase">{pv.woundStatus?.replace('_', ' ')}</strong></span>
                      <button
                        onClick={() => showToast('Wound culture & antibiotic review prescribed.')}
                        className="rounded border border-[#E8EDF3] px-2.5 py-1 font-medium text-[#172B4D]"
                      >
                        Wound Review
                      </button>
                    </>
                  )}
                </div>
              ))}
            </section>
          </div>
        )}

        {/* TAB 5: LABS, ANEMIA & RX (Panels R, S, T) */}
        {activeTab === 'labs' && (
          <div className="grid grid-cols-1 gap-5 md:grid-cols-2">
            <section className="space-y-3 rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
              <h3 className="text-sm font-semibold text-[#172B4D]">
                Anemia & Metabolic / Glycemic (DIPSI)
              </h3>
              <div className="text-[#4A5568]">
                Hemoglobin: <strong className="text-[#172B4D]">{patientAnemia[0]?.estimatedHbGdl ?? patient.latestHbGdl} g/dL</strong> ({patientAnemia[0]?.anemiaTier ?? 'Screened'})
              </div>
              <div className="grid grid-cols-3 gap-2 border-t border-[#E8EDF3] pt-3 text-[#4A5568]">
                <div>Fasting: <strong className="text-[#172B4D]">{dossier.metabolic[0].fastingGlucoseMgDl}</strong> mg/dL</div>
                <div>2h-PP: <strong className="text-[#172B4D]">{dossier.metabolic[0].postprandial2hMgDl}</strong> mg/dL</div>
                <div>TSH: <strong className="text-[#172B4D]">{dossier.metabolic[0].tshMiuL}</strong> mIU/L</div>
              </div>
              <button
                onClick={() => showToast('DIPSI Medical Nutrition Therapy (MNT) / Metformin-Insulin Review prescribed.')}
                className="rounded-md bg-[#2563EB] px-3 py-1.5 font-medium text-white hover:bg-blue-700"
              >
                Prescribe DIPSI MNT / Metformin-Insulin Review
              </button>
            </section>

            <section className="space-y-3 rounded-lg border border-[#E8EDF3] bg-white p-4 text-xs">
              <h3 className="text-sm font-semibold text-[#172B4D]">Prescription Safety (OCR)</h3>
              {dossier.prescriptions.map((rx) => (
                <div key={rx.id} className="border-b border-[#E8EDF3] pb-2 last:border-none last:pb-0">
                  <div className="flex items-center justify-between font-semibold">
                    <span className="text-[#172B4D]">{rx.medicationName} ({rx.dosage} {rx.frequency})</span>
                    <span className={rx.trimesterSafetyTier === 'SAFE' ? 'text-[#16A34A]' : 'text-[#DC2626]'}>
                      {rx.trimesterSafetyTier}
                    </span>
                  </div>
                  <p className="mt-1 text-[#718096]">{rx.safetyWarning}</p>
                </div>
              ))}
            </section>
          </div>
        )}
      </div>

      {/* RCH Referral Slip Modal */}
      {referralSlipOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/30 p-4">
          <div className="w-full max-w-lg rounded-lg border border-[#E8EDF3] bg-white p-5 text-xs shadow-lg">
            <div className="mb-3 flex items-center justify-between">
              <h3 className="text-sm font-semibold text-[#172B4D]">Official RCH Referral Handover Slip</h3>
              <button onClick={() => setReferralSlipOpen(false)} className="text-[#718096] hover:text-[#172B4D]">
                <X className="h-4 w-4" />
              </button>
            </div>
            <div className="space-y-1.5 rounded-md border border-[#E8EDF3] bg-[#F7F9FC] p-3 text-[#4A5568]">
              <div><strong className="text-[#172B4D]">Patient:</strong> {patient.fullName} ({patient.gestationalWeek}w GA)</div>
              <div><strong className="text-[#172B4D]">Destination:</strong> {referralPlan.targetFacilityName}</div>
              <div><strong className="text-[#172B4D]">Ambulance:</strong> {referralPlan.ambulanceAssigned} (ETA {referralPlan.estimatedEtaMinutes} min)</div>
              <div><strong className="text-[#172B4D]">SBAR:</strong> {sbar.situation} — {sbar.recommendation}</div>
            </div>
            <div className="mt-4 flex justify-end gap-2">
              <button
                onClick={downloadReferralHtml}
                className="inline-flex items-center gap-1.5 rounded-md bg-[#2563EB] px-3 py-1.5 font-medium text-white hover:bg-blue-700"
              >
                <Download className="h-3.5 w-3.5" />
                Download HTML
              </button>
              <button
                onClick={() => {
                  navigator.clipboard?.writeText(
                    `# RCH Referral\nPatient: ${patient.fullName}\nFacility: ${referralPlan.targetFacilityName}\nSBAR: ${sbar.situation}`
                  );
                  showToast('Markdown referral slip copied to clipboard.');
                }}
                className="inline-flex items-center gap-1.5 rounded-md border border-[#E8EDF3] px-3 py-1.5 font-medium text-[#172B4D] hover:bg-[#F7F9FC]"
              >
                <CheckCircle2 className="h-3.5 w-3.5 text-[#16A34A]" />
                Copy Markdown
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
